---
title: "Writing an operating system: C++, Rust, or something else?"
parent: Operating systems
nav_order: 1
---

# Writing an operating system: C++, Rust, or something else?

Short answer: for a brand new operating system started today, I'd pick **Rust**, with a small amount of assembly and probably some C at the edges. C++ is a capable choice, but Rust fixes the problem that causes most serious OS bugs. C still runs nearly every OS you use, and you need to know it either way.

---

## What an OS language has to do

An operating system kernel runs with nothing underneath it. No standard library, no garbage collector, no other program to catch its mistakes. So the language must be able to:

1. **Run without a runtime.** No garbage collector pausing at random times, no hidden startup code you can't control.
2. **Touch hardware directly.** Read and write exact memory addresses, lay out structs byte for byte, talk to devices.
3. **Mix with assembly.** The first few instructions at boot, interrupt entry, and switching between tasks need assembly.
4. **Be predictable.** You should be able to tell what machine code a line produces and how much memory it uses.
5. **Not crash the whole machine.** A bug in a normal program kills that program. A bug in a kernel can kill everything, or let an attacker take over.

C, C++ and Rust all pass points 1 to 4. The difference is point 5.

---

## The real problem: memory safety

Microsoft and Google have each reported that about **70% of their serious security bugs** come from memory safety mistakes:

- **Use after free:** using memory after you've given it back.
- **Buffer overflow:** writing past the end of an array.
- **Double free:** giving the same memory back twice.
- **Data races:** two threads changing the same data at once with no lock.
- **Null pointer use:** following a pointer that points at nothing.

In C and C++, the compiler lets all of these through. You avoid them only by being careful, every time, forever. In a kernel with millions of lines, nobody is careful every time.

---

## C++

**Strengths**
- Zero-cost abstractions: classes, templates and RAII (cleanup tied to scope) don't slow the code down.
- Huge, mature toolchains (GCC, Clang), decades of experience, lots of developers.
- Smart pointers (`unique_ptr`, `shared_ptr`) and containers make some mistakes rarer.
- Real OS projects use it: parts of Windows, Haiku, SerenityOS, Google's Fuchsia (Zircon kernel), many embedded systems.

**Weaknesses for a kernel**
- Still allows every memory mistake above. Smart pointers help but can't be enforced; raw pointers are always one step away.
- Several features need runtime support you must strip out or write yourself: exceptions, RTTI (`dynamic_cast`, `typeid`), global constructors, `new`/`delete`. Kernel C++ is usually a careful subset with these turned off.
- Very large language. Different programmers use very different subsets, which makes a shared codebase harder to keep consistent.
- Undefined behavior: many mistakes don't error, they just make the program do anything at all, and the compiler is allowed to assume they never happen.

---

## Rust

**Strengths**
- **Memory safety checked at compile time.** The borrow checker tracks who owns each piece of memory and who is borrowing it. Use after free, double free, and data races become compile errors, not crashes.
- **No garbage collector, no required runtime.** `#![no_std]` drops the standard library entirely and leaves the `core` library, which needs no OS.
- **`unsafe` is marked and small.** Hardware access still needs unsafe code, but it's fenced off in clearly labeled blocks. Reviewers know exactly where to look hardest.
- **Errors are values.** `Result` and `Option` make you handle failure and "nothing here" explicitly. No null pointers in safe code.
- **Good tooling:** one build tool (Cargo), a built-in test runner, clear compiler messages.
- **Real momentum:** Linux has accepted Rust for drivers since version 6.1 (2022). Android, Windows and Chromium all ship Rust in low-level parts. Whole OS projects exist in Rust: Redox, Theseus, Tock (for small devices), Hubris.

**Weaknesses**
- **Harder to learn.** The borrow checker rejects code that would be fine in C, and learning to think in ownership takes time.
- **Some kernel patterns fight the borrow checker,** such as linked lists where many things point at each other, or data shared with interrupt handlers. You solve these with `unsafe` or with special types, which takes skill.
- **Younger ecosystem.** Fewer people, fewer books, some compiler features for bare metal are still marked unstable.
- **Slower compiles** than C.

---

## Side by side

| | C | C++ | Rust |
|---|---|---|---|
| Memory safety | None | Optional, by habit | Enforced, outside `unsafe` |
| Runtime needed | None | Small, if you turn features off | None with `no_std` |
| Learning curve | Small language, hard to use safely | Very large language | Steep at first |
| Kernel track record | Linux, BSD, most of Windows, macOS core | Fuchsia, Haiku, SerenityOS, parts of Windows | Redox, Tock, Linux drivers |
| Compile speed | Fast | Slow with templates | Slow |

---

## Other languages worth knowing about

- **C:** still the language of Linux, the BSDs, and most firmware. Learn it to read real kernels, whatever you write in.
- **Zig:** a modern take on C. Simple, no hidden control flow, great at working with C code. Safer than C in places, but not memory safe the way Rust is.
- **Assembly:** every OS needs some, for boot and context switches.
- **Ada / SPARK:** used in aircraft and rail. SPARK can mathematically prove some code has no runtime errors. Very safe, small community.
- **Garbage-collected languages (Go, C#, Java):** people have built research operating systems in them, but the collector makes timing unpredictable, so they're rare in kernels.

---

## Why Rust, at this time

If I were starting fresh, the deciding fact is that most kernel security bugs are memory bugs, and Rust is the only mainstream language that prevents them at compile time without a garbage collector. The cost is a harder learning curve and some `unsafe` code at the hardware edges. That trade is worth it.

I'd pick C++ instead if the team already knows it well, or you need a C++ library or toolchain Rust can't use yet. I'd pick C if the goal is to learn how existing kernels work, since that's what they're written in.

## A learning path

1. Learn C well enough to read it. Pointers, structs, and manual memory are the core of every kernel.
2. Learn how a computer boots, what interrupts are, and how virtual memory and paging work.
3. Read a small teaching kernel: xv6 (C, from MIT) is the classic.
4. Then try Rust: Philipp Oppermann's "Writing an OS in Rust" (os.phil-opp.com) builds a small kernel step by step.
5. The OSDev wiki (wiki.osdev.org) covers almost every hardware detail you'll hit.
