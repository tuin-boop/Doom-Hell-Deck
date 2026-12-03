"""Apply the project ICO to a copy of the Windows template before PCK export."""
import ctypes
from ctypes import wintypes
from pathlib import Path
import shutil
import struct

root = Path(__file__).resolve().parents[1]
source = root / '.tools/windows_release_x86_64.exe'
target = root / '.tools/windows_ogre_and_odds_release_x86_64.exe'
icon = (root / 'assets/presentation/ogre-and-odds-icon.ico').read_bytes()
reserved, kind, count = struct.unpack_from('<HHH', icon)
assert (reserved, kind) == (0, 1) and count > 0
kernel = ctypes.WinDLL('kernel32', use_last_error=True)
kernel.LoadLibraryExW.argtypes = [wintypes.LPCWSTR, wintypes.HANDLE, wintypes.DWORD]
kernel.LoadLibraryExW.restype = wintypes.HMODULE
callback_type = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HMODULE, ctypes.c_void_p, ctypes.c_void_p, ctypes.c_ssize_t)
kernel.EnumResourceNamesW.argtypes = [wintypes.HMODULE, ctypes.c_void_p, callback_type, ctypes.c_ssize_t]
kernel.BeginUpdateResourceW.argtypes = [wintypes.LPCWSTR, wintypes.BOOL]
kernel.BeginUpdateResourceW.restype = wintypes.HANDLE
kernel.UpdateResourceW.argtypes = [wintypes.HANDLE, ctypes.c_void_p, ctypes.c_void_p, wintypes.WORD, ctypes.c_void_p, wintypes.DWORD]
kernel.EndUpdateResourceW.argtypes = [wintypes.HANDLE, wintypes.BOOL]
kernel.FreeLibrary.argtypes = [wintypes.HMODULE]
names = []
@callback_type
def collect(module, kind, name, parameter):
    names.append(name if name <= 65535 else ctypes.wstring_at(name))
    return True
module = kernel.LoadLibraryExW(str(source), None, 2)
assert module, ctypes.WinError(ctypes.get_last_error())
kernel.EnumResourceNamesW(module, 14, collect, 0)
kernel.FreeLibrary(module)
assert names, 'Template has no icon group to replace'
shutil.copy2(source, target)
handle = kernel.BeginUpdateResourceW(str(target), False)
assert handle, ctypes.WinError(ctypes.get_last_error())
group = bytearray(struct.pack('<HHH', 0, 1, count))
buffers = []
try:
    for index in range(count):
        entry = struct.unpack_from('<BBBBHHII', icon, 6 + index * 16)
        width, height, colors, reserved, planes, bits, size, offset = entry
        resource_id = 101 + index
        payload = ctypes.create_string_buffer(icon[offset:offset + size])
        buffers.append(payload)
        assert kernel.UpdateResourceW(handle, 3, resource_id, 1033, payload, size), ctypes.WinError(ctypes.get_last_error())
        group.extend(struct.pack('<BBBBHHIH', width, height, colors, reserved, planes, bits, size, resource_id))
    payload = ctypes.create_string_buffer(bytes(group))
    for name in names:
        resource_name = ctypes.c_void_p(name) if isinstance(name, int) else ctypes.cast(ctypes.c_wchar_p(name), ctypes.c_void_p)
        assert kernel.UpdateResourceW(handle, 14, resource_name, 1033, payload, len(group)), ctypes.WinError(ctypes.get_last_error())
except BaseException:
    kernel.EndUpdateResourceW(handle, True)
    raise
assert kernel.EndUpdateResourceW(handle, False), ctypes.WinError(ctypes.get_last_error())
print(f'Applied {count} icon sizes to template: {target}')
