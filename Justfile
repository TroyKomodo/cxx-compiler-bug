build: configure
    cmake --build build

configure:
    cmake -B build -GNinja -Wno-dev

clean:
    rm -rf build