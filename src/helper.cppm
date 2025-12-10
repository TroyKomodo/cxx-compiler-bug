module;

#include <utility>

export module helper;

import pollcoro;

export namespace helper {

template <typename T> auto async(T value) {
  auto [awaitable, setter] = pollcoro::single_event<T>();

  setter.set(std::move(value));

  return std::move(awaitable);
}

} // namespace helper
