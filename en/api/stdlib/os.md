# Operating System Services (`os`/`uos`) API Reference

## Overview

This module provides a subset of the functionality of the CPython operating system module. For detailed information, please refer to the original CPython documentation: [os](https://docs.python.org/3.5/library/os.html#module-os).

The `uos` module provides file system access and mounting, terminal redirection and duplication, as well as system information and random number generation functions such as `uname` and `urandom`.

## API Reference

### Basic Functions

#### uname

**Description**

Returns a tuple containing information about the underlying machine and its operating system. The tuple contains the following five fields, each of which is a string:

- `sysname`  – The name of the underlying operating system.
- `nodename` – The node name (which may be the same as `sysname`).
- `release` – The version number of the operating system.
- `version` – The MicroPython version and build date.
- `machine` – The hardware identifier (such as the motherboard model, CPU type, etc.).

**Syntax**

```python
uos.uname()
```

#### urandom

**Description**

Generates and returns a bytes object containing `n` random bytes. The random bytes are supplied by a hardware random number generator whenever possible.

**Syntax**

```python
uos.urandom(n)
```

#### cpu_usage

**Description**

Returns the CPU usage of the current system, ranging from `0` to `100`.

**Syntax**

```python
uos.cpu_usage()
```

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

Return information about the entries in the specified directory (or the current directory). This function generates a tuple iterator, where each tuple has the form `(name, type, inode [, size])`.

- `name`: Entry name, of string type.
- `type`: Entry type, `0x4000` for a directory and `0x8000` for a regular file.
- `inode`: The inode value of the file system, or `0` for file systems that do not support inodes.
- `size` (optional): File size, or `-1` if it cannot be obtained.

**Syntax**

```python
uos.ilistdir([dir])
```

#### listdir

**Description**

List all entries in the specified directory. If no directory is specified, the current directory is listed.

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

Format the file system at the specified mount point. Currently, only the mounted `/data` is supported.

This operation deletes all directories and files in the file system. Close any files open on `/data` before formatting; rebooting the device is recommended after formatting is complete. This operation only rebuilds the file system metadata and does not guarantee that all data in the partition is overwritten, so it cannot be used for secure erasure.

Returns `None` on success. If the mount point is not mounted, the argument is not `/data`, or the underlying formatting fails, the function raises `OSError` (for example, `EIO`).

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
- `f_blocks` – Total size of the file system, in units of `f_frsize`.
- `f_bfree` – Number of free blocks.
- `f_bavail` – Number of free blocks available to unprivileged users.
- `f_files` – Total number of inodes.
- `f_ffree` – Number of available inodes.
- `f_favail` – Number of inodes available to unprivileged users.
- `f_flag` – Mount flags.
- `f_namemax` – Maximum file name length.

> Currently, only `f_bsize`, `f_blocks`, and `f_bfree` are valid.

**Syntax**

```python
uos.statvfs(path)
```

#### sync

**Description**

Synchronize all file systems, writing pending write operations to the storage device.

**Syntax**

```python
uos.sync()
```

#### dupterm

**Description**

Duplicate or switch the MicroPython terminal (REPL) onto the specified `stream` object. `stream_object` must implement the `readinto()` and `write()` methods. `stream` should operate in non-blocking mode, and `readinto()` should return `None` when there is no readable data.

After this call, all terminal output is duplicated to the stream object, while any input provided on that stream is also passed to the terminal. The `index` argument should be a non-negative integer specifying the duplication slot to set.

If `stream_object` is `None`, terminal duplication for the specified slot is canceled.

Returns the stream object previously in the specified slot.

**Syntax**

```python
uos.dupterm(stream_object, index = 0)
```
