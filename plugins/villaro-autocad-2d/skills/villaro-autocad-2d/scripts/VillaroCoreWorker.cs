// Windows 10+, AutoCAD 2024. The job handle belongs only to this runner.
using System;
using System.ComponentModel;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using Microsoft.Win32.SafeHandles;

namespace Villaro.Autocad {
    public sealed class CoreWorker : IDisposable {
        const uint WaitTimeout = 258;
        IntPtr job, process;
        public uint Id { get; private set; }

        [StructLayout(LayoutKind.Sequential)]
        struct BasicLimits {
            public long processTime, jobTime;
            public uint flags;
            public UIntPtr minWorkingSet, maxWorkingSet;
            public uint active;
            public UIntPtr affinity;
            public uint priority, scheduling;
        }
        [StructLayout(LayoutKind.Sequential)]
        struct Limits {
            public BasicLimits basic;
            public ulong readOps, writeOps, otherOps, readBytes, writeBytes, otherBytes;
            public UIntPtr processMemory, jobMemory, peakProcess, peakJob;
        }
        [StructLayout(LayoutKind.Sequential)]
        struct Security { public int size; public IntPtr descriptor; public int inherit; }
        [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
        struct Startup {
            public int size;
            public IntPtr reserved, desktop, title;
            public uint x,y,width,height,cols,rows,fill,flags;
            public ushort show,reservedSize;
            public IntPtr reservedBytes,stdin,stdout,stderr,attributes;
        }
        [StructLayout(LayoutKind.Sequential)]
        struct ProcInfo { public IntPtr process,thread; public uint pid,tid; }
        [DllImport("kernel32", CharSet=CharSet.Unicode, SetLastError=true)]
        static extern IntPtr CreateJobObject(IntPtr security,string name);
        [DllImport("kernel32", SetLastError=true)]
        static extern bool SetInformationJobObject(IntPtr job,int type,ref Limits limits,int size);
        [DllImport("kernel32", SetLastError=true)]
        static extern bool InitializeProcThreadAttributeList(IntPtr list,int count,int flags,ref IntPtr bytes);
        [DllImport("kernel32", SetLastError=true)]
        static extern bool UpdateProcThreadAttribute(IntPtr list,uint flags,IntPtr attribute,IntPtr value,IntPtr size,IntPtr prev,IntPtr returned);
        [DllImport("kernel32")] static extern void DeleteProcThreadAttributeList(IntPtr list);
        [DllImport("kernel32", CharSet=CharSet.Unicode, SetLastError=true)]
        static extern SafeFileHandle CreateFile(string path,uint access,uint share,ref Security sa,uint create,uint flags,IntPtr template);
        [DllImport("kernel32", CharSet=CharSet.Unicode, SetLastError=true)]
        static extern bool CreateProcess(string exe,StringBuilder args,IntPtr psec,IntPtr tsec,bool inherit,uint flags,IntPtr env,string cwd,ref Startup startup,out ProcInfo info);
        [DllImport("kernel32", SetLastError=true)] static extern uint WaitForSingleObject(IntPtr handle,uint ms);
        [DllImport("kernel32", SetLastError=true)] static extern bool GetExitCodeProcess(IntPtr handle,out uint code);
        [DllImport("kernel32", SetLastError=true)] static extern bool TerminateJobObject(IntPtr handle,uint code);
        [DllImport("kernel32")] static extern bool CloseHandle(IntPtr handle);
        static void Check(bool ok) { if (!ok) throw new Win32Exception(Marshal.GetLastWin32Error()); }

        public CoreWorker(string exe,string drawing,string script,string log,string cwd,bool readOnly) {
            IntPtr list=IntPtr.Zero, values=IntPtr.Zero;
            bool initialized=false;
            try {
                job=CreateJobObject(IntPtr.Zero,null);
                Check(job!=IntPtr.Zero);
                var limits=new Limits();
                // KILL_ON_JOB_CLOSE and SILENT_BREAKAWAY_OK: supervise just Core Console,
                // without claiming any separate Autodesk licensing or desktop processes.
                limits.basic.flags=0x2000|0x1000;
                Check(SetInformationJobObject(job,9,ref limits,Marshal.SizeOf(typeof(Limits))));
                var sa=new Security { size=Marshal.SizeOf(typeof(Security)), inherit=1 };
                using (var input=CreateFile("NUL",0x80000000,3,ref sa,3,0,IntPtr.Zero))
                using (var output=CreateFile(log,0x40000000,1,ref sa,1,0x80,IntPtr.Zero)) {
                    Check(!input.IsInvalid && !output.IsInvalid);
                    IntPtr bytes=IntPtr.Zero;
                    InitializeProcThreadAttributeList(IntPtr.Zero,2,0,ref bytes);
                    Check(bytes.ToInt64()>0);
                    list=Marshal.AllocHGlobal(bytes);
                    Check(InitializeProcThreadAttributeList(list,2,0,ref bytes));
                    initialized=true;
                    values=Marshal.AllocHGlobal(3*IntPtr.Size);
                    Marshal.WriteIntPtr(values,0,job);
                    Marshal.WriteIntPtr(values,IntPtr.Size,input.DangerousGetHandle());
                    Marshal.WriteIntPtr(values,2*IntPtr.Size,output.DangerousGetHandle());
                    // JOB_LIST assigns the worker at creation. HANDLE_LIST prevents inheritance
                    // of unrelated handles (particularly the cleanup job handle).
                    Check(UpdateProcThreadAttribute(list,0,(IntPtr)0x2000D,values,(IntPtr)IntPtr.Size,IntPtr.Zero,IntPtr.Zero));
                    Check(UpdateProcThreadAttribute(list,0,(IntPtr)0x20002,IntPtr.Add(values,IntPtr.Size),(IntPtr)(2*IntPtr.Size),IntPtr.Zero,IntPtr.Zero));
                    var startup=new Startup {size=Marshal.SizeOf(typeof(Startup)),flags=0x100,stdin=input.DangerousGetHandle(),
                        stdout=output.DangerousGetHandle(),stderr=output.DangerousGetHandle(),attributes=list};
                    var args=new StringBuilder("\""+exe+"\" /i \""+drawing+"\""+(readOnly?" /readonly":"")+" /s \""+script+"\" /l en-US");
                    ProcInfo info;
                    Check(CreateProcess(exe,args,IntPtr.Zero,IntPtr.Zero,true,0x08000000|0x00080000,IntPtr.Zero,cwd,ref startup,out info));
                    process=info.process; Id=info.pid; CloseHandle(info.thread);
                }
            } catch { Dispose(); throw; }
            finally {
                if(initialized) DeleteProcThreadAttributeList(list);
                if(list!=IntPtr.Zero) Marshal.FreeHGlobal(list);
                if(values!=IntPtr.Zero) Marshal.FreeHGlobal(values);
            }
        }
        public bool Wait(uint ms) {
            uint result=WaitForSingleObject(process,ms);
            if(result==WaitTimeout) return false;
            Check(result==0); return true;
        }
        public uint ExitCode() { uint code; Check(GetExitCodeProcess(process,out code)); return code; }
        public void Dispose() {
            try {
                if(process!=IntPtr.Zero && !Wait(0)) {
                    Check(TerminateJobObject(job,124));
                    if(!Wait(10000)) throw new IOException("Worker termination was requested but exit was not confirmed.");
                }
            } finally {
                if(job!=IntPtr.Zero) { CloseHandle(job); job=IntPtr.Zero; }
                if(process!=IntPtr.Zero) { CloseHandle(process); process=IntPtr.Zero; }
            }
        }
    }
}
