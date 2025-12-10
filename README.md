# Compiler Bug

Clang compiler has a bug that causes the following error:

```
error: definition with same mangled name '_ZL18__gthread_active_pv' as another definition
  313 | __gthread_active_p (void)
      | ^
```

When compiling this project.

The error comes because this project uses c++20 modules and also has templates.

in [`helper.cppm`](src/helper.cppm):

```cpp
template <typename T> auto async(T value) {
  auto [awaitable, setter] = pollcoro::single_event<T>();

  setter.set(std::move(value));

  return std::move(awaitable);
}
```

If this function were defined like such:

```cpp
pollcoro::single_event_awaitable<int> async(int value) {
  auto [awaitable, setter] = pollcoro::single_event<int>();

  setter.set(std::move(value));

  return std::move(awaitable);
}
```

The error would not occur.

But since its a template, the function is instantiated at the usage site and thus in [`main.cpp`](src/main.cpp):

```cpp
pollcoro::block_on(helper::async(0));
```

The function is instantiated and the error occurs.

in [`main.cpp`](src/main.cpp) we do the following:

```cpp
import pollcoro;
import helper;

int main() {
    pollcoro::block_on(helper::async(0));
}
```

If we include the `<thread>` header, the error will not occur.

```cpp
#include <thread>

import pollcoro;
import helper;

int main() {
    pollcoro::block_on(helper::async(0));
}
```

This is a weird bug and I suspect this is a compiler bug as the error only occurs when using templates and when using modules.

However, its better than gcc/g++ as the gnu compiler has such poor support for modules we actually hit an ICE.

```
FAILED: _deps/pollcoro-build/CMakeFiles/pollcoro.dir/src/pollcoro.cppm.o _deps/pollcoro-build/CMakeFiles/pollcoro.dir/pollcoro.gcm 
/nix/store/a0d7m3zn9p2dfa1h7ag9h2wzzr2w25sn-gcc-wrapper-14.2.1.20250322/bin/g++   -std=c++20 -MD -MT _deps/pollcoro-build/CMakeFiles/pollcoro.dir/src/pollcoro.cppm.o -MF _deps/pollcoro-build/CMakeFiles/pollcoro.dir/src/pollcoro.cppm.o.d -fmodules-ts -fmodule-mapper=_deps/pollcoro-build/CMakeFiles/pollcoro.dir/src/pollcoro.cppm.o.modmap -MD -fdeps-format=p1689r5 -x c++ -o _deps/pollcoro-build/CMakeFiles/pollcoro.dir/src/pollcoro.cppm.o -c /home/troy/github/paravision/tmp/build/_deps/pollcoro-src/src/pollcoro.cppm
In module imported at /home/troy/github/paravision/tmp/build/_deps/pollcoro-src/src/pollcoro.cppm:45:8:
pollcoro:sleep: note: unable to represent further imported source locations
/home/troy/github/paravision/tmp/build/_deps/pollcoro-src/src/pollcoro.cppm:27:8: internal compiler error: in write_location, at cp/module.cc:16297
   27 | export module pollcoro;
      |        ^~~~~~
0x20e2a74 diagnostic_impl(rich_location*, diagnostic_metadata const*, int, char const*, __va_list_tag (*) [1], diagnostic_t)
        ???:0
0x20e32a9 internal_error(char const*, ...)
        ???:0
0x771474 fancy_abort(char const*, int, char const*)
        ???:0
0x72bbbf module_state::write_location((anonymous namespace)::bytes_out&, unsigned int) [clone .cold]
        ???:0
0x8824bb (anonymous namespace)::trees_out::tree_node_vals(tree_node*)
        ???:0
0x884f82 (anonymous namespace)::trees_out::decl_value(tree_node*, depset*)
        ???:0
0x880eda (anonymous namespace)::trees_out::tree_node(tree_node*)
        ???:0
0x887158 module_state::write_cluster(elf_out*, depset**, unsigned int, depset::hash&, unsigned int*, unsigned int*)
        ???:0
0x887be6 module_state::write_begin(elf_out*, cpp_reader*, module_state_config&, unsigned int&)
        ???:0
0x888b04 finish_module_processing(cpp_reader*)
        ???:0
0x82846f c_parse_final_cleanups()
        ???:0
0xa12680 c_common_parse_file()
        ???:0
Please submit a full bug report, with preprocessed source (by using -freport-bug).
Please include the complete backtrace with any bug report.
See <https://gcc.gnu.org/bugs/> for instructions.
ninja: build stopped: subcommand failed.
error: Recipe `build` failed on line 2 with exit code 1
```