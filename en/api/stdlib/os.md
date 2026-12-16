# Operating System Services (os/uos) API Reference

## Overview

This module provides a subset of the functionality of the CPython operating system module. For details, see the original CPython documentation: [os](https://docs.python.org/3.5/library/os.html#module-os).

The `uos` module provides access to and mounting of file systems, terminal redirection and duplication, as well as system information and random number generation functions such as `uname` and `urandom`.

## API Reference

### Basic Functions

#### errno

`uos.errno()` returns the current error number. `uos.errno(value)` sets the error number and returns `None`.

#### log

`uos.log(message)` outputs a string to the console with the `[py]:` prefix and returns `None`.

#### sep

**Description**

The string used to separate elements in a path. It is `/` in this ported version.

**Syntax**

```python
uos.sep
```

#### tid

**Description**

Returns the integer ID of the current thread.

**Syntax**

```python
uos.tid()
```

#### uname

**Description**

Returns a tuple containing information about the underlying machine and its operating system. The tuple contains the following five fields, each of which is a string:

- `sysname`  – The name of the underlying operating system.
- `nodename`  – The node name (which may be the same as `sysname`).
- `release`  – The version number of the operating system.
- `version`  – The MicroPython version and build date.
- `machine`  – The hardware identifier (such as the motherboard model, CPU type, etc.).

**Syntax**

```python
uos.uname()
```

#### urandom

**Description**

Generates and returns a bytes object containing `n` random bytes. The random bytes are provided by a hardware random number generator where possible.

**Syntax**

```python
uos.urandom(n)
```

#### cpu_usage

**Description**

Returns the current system CPU usage, ranging from `0` to `100`.

**Syntax**

```python
uos.cpu_usage()
```

#### exitpoint

`uos.exitpoint()` and `uos.exitpoint(mode)` exist only for compatibility with legacy scripts. The optional argument `mode` is an integer. Calls always return `0` and do not change thread termination or interruption behavior.

The values of `EXITPOINT_DISABLE`, `EXITPOINT_ENABLE`, and `EXITPOINT_ENABLE_SLEEP` are all `0`.

### File System Operations

#### chdir

**Description**

Change the current working directory.

**Syntax**

```python
uos.chdir(path)
```

#### getcwd

**Description**

Get the path of the current working directory.

**Syntax**

```python
uos.getcwd()
```

#### ilistdir

**Description**

Return information about the entries in the specified directory (or the current directory). This function generates an iterator of tuples, with each tuple taking the form `(name, type, inode [, size])`.

- `name`: Entry name, of string type.
- `type`: Entry type; `0x4000` for directories and `0x8000` for regular files.
- `inode`: The inode value of the file system, or `0` for file systems that do not support inodes.
- `size` (optional): File size, or `-1` if it cannot be obtained.

**Syntax**

```python
uos.ilistdir([dir])
```

#### listdir

**Description**

List all entries in the specified directory. If no directory is specified, list the current directory.

**Syntax**

```python
uos.listdir([dir])
```

#### mkdir

**Description**

Create a new directory at the specified path.

**Syntax**

```python
uos.mkdir(path)
```

#### mkfs

**Description**

Format the file system at the specified mount point. Currently, only the already mounted `/data` is supported.

This operation deletes all directories and files in the file system. Close any files open on `/data` before formatting; after formatting is complete, restarting the device is recommended. This operation only rebuilds the file system metadata and does not guarantee that all data on the partition is overwritten, so it cannot be used for secure erasure.

Returns `None` on success. If the mount point is not mounted, the argument is not `/data`, or the underlying formatting operation fails, the function raises `OSError` (for example, `EIO`).

```python
try:
    uos.mkfs("/data")
except OSError as e:
    print("Formatting failed:", e)
```

**Syntax**

```python
uos.mkfs(mount_path)
```

#### remove

**Description**

Delete the file at the specified path.

**Syntax**

```python
uos.remove(path)
```

#### unlink

**Description**

Delete the file at the specified path. This is an alias for `remove`.

**Syntax**

```python
uos.unlink(path)
```

#### mount

**Description**

Mount a file system at the specified mount point.

**Syntax**

```python
uos.mount(device, mount_point)
```

#### umount

**Description**

Unmount the file system at the specified mount point.

**Syntax**

```python
uos.umount(mount_point)
```

#### rmdir

**Description**

Delete the directory at the specified path.

**Syntax**

```python
uos.rmdir(path)
```

#### rename

**Description**

Rename the file or directory at the specified path.

**Syntax**

```python
uos.rename(old_path, new_path)
```

#### stat

**Description**

Return status information for the file or directory at the specified path.

**Syntax**

```python
uos.stat(path)
```

#### statvfs

**Description**

Get the status of the file system at the specified path and return a tuple containing the following fields:

- `f_bsize` – File system block size.
- `f_frsize` – Fragment size.
- `f_blocks` – Total file system size, in units of `f_frsize`.
- `f_bfree` – Number of free blocks.
- `f_bavail` – Number of free blocks available to unprivileged users.
- `f_files` – Total number of inodes.
- `f_ffree` – Number of available inodes.
- `f_favail` – Number of inodes available to unprivileged users.
- `f_flag` – Mount flags.
- `f_namemax` – Maximum file name length.

> Currently, only `f_bsize`, `f_blocks`, and `f_bfree` are valid

**Syntax**

```python
uos.statvfs(path)
```

#### dupterm

**Description**

Duplicate or switch the MicroPython terminal (REPL) to the specified `stream` object. `stream_object` must implement the `readinto()` and `write()` methods. `stream` should operate in non-blocking mode, and `readinto()` should return `None` when there is no readable data.

After this call, all terminal output is duplicated to that stream object, and any input provided on that stream is also passed to the terminal. The `index` argument should be a non-negative integer specifying the duplication slot to set.

If `stream_object` is `None`, terminal duplication for the specified slot is canceled.

Returns the stream object previously in the specified slot.

**Syntax**

```python
uos.dupterm(stream_object, index = 0)
```

## Disabled Functions

The following functions are disabled in this port and must not be used:

- `getenv` – Retrieves the value of an environment variable
- `putenv` – Sets the value of an environment variable
- `unsetenv` – Removes an environment variable
- `system` – Executes a system command
- `sync` – Synchronizes the file system
