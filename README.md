# FTemps

CPU, RAM and GPU load and temperatures in the [Omarchy](https://omarchy.org/)
bar.

```
󰻠 12% 61°   󰍛 17%   󰢮 9% 53°
```

- **CPU**: usage and package temperature.
- **RAM**: how much is in use.
- **GPU**: NVIDIA usage and temperature, or `off` while the card is asleep.

Each reading turns amber when it runs warm and red (and bold) when it runs
hot. Hover over one for the details: clock speed, load average, fan speeds,
swap, VRAM, power draw and the Intel iGPU clock. Click to open `btop`.

| Reading | Warm | Hot |
| --- | --- | --- |
| CPU and GPU usage | 75% | 90% |
| CPU and GPU temperature | 70°C | 85°C |
| RAM | 80% | 90% |

## Light on the battery

The readings come from `/proc` and `/sys`, so polling costs almost nothing.
`nvidia-smi` is only asked when the NVIDIA card is already awake, so the
widget never wakes a sleeping GPU on a hybrid-graphics laptop.

## Install

```sh
omarchy plugin add https://github.com/F-J3fr/FTemps --enable
```

It lands on the left of the bar. Move it with, for example:

```sh
omarchy bar move ftemps.stats --section right
```

## Settings

Set them with `omarchy bar set`, or in the widget's entry in
`~/.config/omarchy/shell.json`:

| Key | Default | What it does |
| --- | --- | --- |
| `interval` | `3` | Seconds between readings |
| `onClick` | `omarchy-launch-or-focus-tui btop` | Command run on click |

```sh
omarchy bar set ftemps.stats interval 5
```

## Update and remove

```sh
omarchy plugin update ftemps.stats
omarchy plugin remove ftemps.stats
```

## Works with

- CPU temperature from `coretemp` (Intel) or `k10temp` (AMD), falling back
  to `acpitz`.
- NVIDIA GPUs through `nvidia-smi`. Without one, the GPU reading shows that
  there is no discrete GPU.

## License

MIT
