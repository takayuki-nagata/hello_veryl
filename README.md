# hello_veryl

A sample project for Sipeed Tang Nano 9K with OSS Toolchain

## Prerequisites

- [Veryl](https://github.com/veryl-lang/veryl)
- [Yosys](https://github.com/YosysHQ/yosys)
- [Nextpnr](https://github.com/YosysHQ/nextpnr) (himbaechel)
    - [Apicula](https://github.com/YosysHQ/apicula)
- [openFPGALoader](https://github.com/trabucayre/openFPGALoader)
- [Cocotb](https://github.com/cocotb/cocotb)
    - [Icarus Verilog](https://github.com/steveicarus/iverilog)
    - [GTKWave](https://github.com/gtkwave/gtkwave)

## Usage

### Build
Generate bitstream (`.fs` file).
```sh
make
```

### Program
Write bitstream to Tang Nano 9K (SRAM).
```sh
make prog
```

### Test
Run Cocotb simulation.
```sh
make test
```

### Waveform
View simulation waveform with GTKWave.
```sh
make wave
```