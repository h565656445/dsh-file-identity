Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Initialize-HermesFileIdentityNative {
    if ('Hermes.FileIdentityNative' -as [type]) { return }
    Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Text;
using Microsoft.Win32.SafeHandles;

namespace Hermes {
    public static class FileIdentityNative {
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        private static extern uint GetFinalPathNameByHandleW(
            SafeFileHandle handle,
            StringBuilder path,
            uint pathLength,
            uint flags
        );

        public static string GetFinalPath(SafeFileHandle handle) {
            StringBuilder path = new StringBuilder(32768);
            uint length = GetFinalPathNameByHandleW(handle, path, (uint)path.Capacity, 0);
            if (length == 0) {
                throw new Win32Exception(Marshal.GetLastWin32Error(), "Could not resolve the final path for an open Hermes file handle.");
            }
            if (length >= path.Capacity) {
                throw new InvalidOperationException("The final Hermes file handle path exceeds the supported length.");
            }
            return path.ToString();
        }
    }
}
'@
}

function ConvertFrom-HermesDevicePath {
    param([Parameter(Mandatory)][string]$Path)
    if ($Path.StartsWith('\\?\UNC\', [StringComparison]::OrdinalIgnoreCase)) {
        return '\\' + $Path.Substring(8)
    }
    if ($Path.StartsWith('\\?\', [StringComparison]::OrdinalIgnoreCase)) {
        return $Path.Substring(4)
    }
    $Path
}

function Assert-HermesFileHandlePath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][Microsoft.Win32.SafeHandles.SafeFileHandle]$Handle,
        [Parameter(Mandatory)][string]$ExpectedPath,
        [string]$Label = 'Hermes file'
    )
    if (-not $IsWindows) { throw "$Label handle verification requires Windows." }
    Initialize-HermesFileIdentityNative
    $actual = [IO.Path]::GetFullPath((ConvertFrom-HermesDevicePath ([Hermes.FileIdentityNative]::GetFinalPath($Handle))))
    $expected = [IO.Path]::GetFullPath($ExpectedPath)
    if (-not $actual.Equals($expected, [StringComparison]::OrdinalIgnoreCase)) {
        throw "$Label open handle escaped its authorized lexical path. Expected: $expected; actual: $actual"
    }
    $actual
}

Export-ModuleMember -Function 'Assert-HermesFileHandlePath'
