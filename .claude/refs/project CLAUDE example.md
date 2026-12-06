# Project Instructions

## Coding Guidelines

- Prefer `Bytes` over `std::string` for string data — it is the project's primary string type with a richer API. Use `std::string` only when interfacing with external APIs that require it.
- Prefer `alist<T>` over `std::vector<T>` — it is a drop-in replacement with a richer API. Use `std::vector` only when interfacing with external APIs that require it.

---

## File Layout

```
amirf_cpp/
    README.md                        - Human-readable overview and quick-reference of all library components
    CLAUDE.md                        - This file: project instructions for Claude
    architecture.md                  - Technical overview + component diagram (start here)
    build_test.sh                    - Build script: compiles tests/<name>.cpp → bin/<name>
    pch.h                            - Precompiled header (common includes)
    containers/
        alist.h                      - Python-style dynamic array (std::vector wrapper)
        Bytes.h                      - Binary-safe string type (owns data)
        BytesBase.h                  - Internal base for Bytes/BytesView
        Bytes.md                     - Full API reference for Bytes/BytesView
        DynamicBitset.h              - Compact bit array
        Variant.hpp                  - Variant utilities

    threading/
        TreadSleeper.h               - Thread sleep utilities (ThreadSleeper, MultiThreadSleeper, LoopThread)
        TreadSleeper.md              - Documentation for TreadSleeper.h
        parallel.h                   - Parallel execution: run_parallel, parallel_find, parallel_map
        parallel.md                  - Documentation for parallel.h

    utils/
        general.h                    - Miscellaneous utilities
        algo.h                       - Algorithm utilities
        files.h                      - File I/O utilities
        inputch.hpp                  - Single-character input
        Singleton.h                  - LazySingleton<T>
        Timer.h                      - Lightweight stopwatch

    scalar/
        ScalarBase.hpp               - Type-safe scalar base template
        Time.h                       - Type-safe time types (Seconds, Milliseconds, etc.)
        Scalar.md                    - Documentation for ScalarBase and Time

    FastHashTable/
        FastHashTable.md             - Index doc for this module
        HashMap.h                    - Hash map implementation
        FastHashStr.h                - Fast string hash (generated)
        FastHashStr_types.h          - Hash type definitions
        FastHashStr_generator.py     - Generates FastHashStr.h
        PerfectHashTable/            - Perfect hash table subfolder
        analysis/                    - Hash quality analysis tools
        keysets/                     - Test key sets (txt files)

    crypto/
        RNG.h                        - LCG and PCG32 pseudo-random number generators
        simpleHash.h                 - Stateless integer hash functions (simpleHash64/simpleHash32 namespaces)

    tests/                           - Test source files (compile with build_test.sh)
    bin/                             - Compiled test binaries
    indexed_container_conventions.md - Conventions for index/size types and slice/sub API for indexed containers
    plans/                           - Active idea plan files (timestamped)
    done/
        done-plans/                  - Implemented plan files moved here on completion
```

---

## Documentation Files

### [architecture.md](architecture.md)

One-page technical orientation: component diagram plus prose on the main technical pieces and how they connect.
**Read when:** Getting oriented on the project, or wanting a one-page map before diving into a specific module doc below.

### [README.md](README.md)

Technical overview with code examples for all main components in this library.
**Read when:** Getting a quick overview of any component before reading its dedicated doc, or when working with smaller components only documented here (`general.h`, `algo.h`, `files.h`, `Variant.hpp`, `TreadSleeper.h`, `inputch.hpp`, `crypto/RNG.h`, `crypto/simpleHash.h`).

### [indexed_container_conventions.md](indexed_container_conventions.md)

Conventions for index/size types (`long` for positions, `size_t` for sizes), negative indexing, `slice()` vs `sub()`, and what to avoid — for all indexed container classes (`Bytes`, `alist`, etc.).
**Read when:** Implementing or modifying any indexed container, slice API, or index-returning method.

### [containers/Bytes.md](containers/Bytes.md)

Full API reference for `Bytes`, `BytesView`, and `BytesBase` (internal base).
**Requires:** [indexed_container_conventions.md](indexed_container_conventions.md)
**Read when:** Working with `Bytes.h` or any code that uses the Bytes API; modifying `BytesBase.h` (internal base).

### [scalar/Scalar.md](scalar/Scalar.md)

Documents `ScalarBase.hpp` and `Time.h` — type-safe scalar types and time variables.
**Read when:** Working with time types or adding new scalar families.

### [FastHashTable/FastHashTable.md](FastHashTable/FastHashTable.md)

Index documentation for the FastHashTable module.
**Read when:** Working on hash tables, hash functions, `HashMap.h`, or `FastHashStr.h`.

### [threading/TreadSleeper.md](threading/TreadSleeper.md)

Documents `TreadSleeper.h` — `ThreadSleeper`, `MultiThreadSleeper`, `LoopThread`.
**Read when:** Working with background threads, timed sleeps, or the loop thread pattern.

### [threading/parallel.md](threading/parallel.md)

Documents `parallel.h` — `run_parallel`, `parallel_find`, `parallel_map`, `WorkerBase`, config structs, and usage examples.
**Read when:** Working with or modifying any parallel execution utility.

---

## Known Tasks

### Compile a Test

1. Run the build script from the project root:

   ```bash
   /home/amirfrolov/prog/modules/amirf_cpp/build_test.sh <name>
   ```

   This compiles `tests/<name>.cpp` → `bin/<name>` and prints the output path.

2. Run the binary **from** `/home/amirfrolov/prog/modules` (data files use relative paths):

   ```bash
   cd /home/amirfrolov/prog/modules && amirf_cpp/bin/<name>
   ```

   **Example:**

   ```bash
   /home/amirfrolov/prog/modules/amirf_cpp/build_test.sh FHT
   cd /home/amirfrolov/prog/modules && amirf_cpp/bin/FHT
   ```
