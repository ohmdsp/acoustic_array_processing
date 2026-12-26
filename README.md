# Acoustic Array Processing

MATLAB code for circular arrays of microphones. It finds the direction of a sound, follows vehicles, and looks at the signals in time and frequency.

Full explanation: [Acoustic Array Signal Processing](https://ohmdsp.github.io/acoustic-array-signal-processing/).

![Bearing against time for two simulated vehicles](btr.png)

## Two ways to use it

**The toolbox** asks questions and makes plots:

1. Run `Make_Example_Data` to simulate two vehicles. It saves `example.mat`.
2. Run `Acoustic_Array_Toolbox`, pick `example.mat`, and enter `data` as the name and `2000` as the sample rate.
3. Choose the plots you want. The example uses a radius of 1.2 m and 20 °C.

**The functions** in `beamforming` have no prompts, so you can use them in your own scripts. Start with `array_demo.m`. `array_test.m` checks every method against known directions.

`gps_bearing.m` compares results with a GPS track, and `locate.m` finds a position from two or more arrays.

No extra MATLAB toolboxes are needed. The functions in `beamforming` also run in Octave.

## What is in the toolbox

| File | Purpose |
| --- | --- |
| `Array_Energy.m` | Energy against time |
| `Array_Correlation.m`, `Array_Correlogram.m` | Correlation between microphones |
| `Array_TFA.m` | Time-frequency plot |
| `Array_Cepstrum.m` | Harmonic period |
| `Array_BeamPatterns.m` | Beam patterns |
| `Array_BTR.m` | Bearing against time, delay and sum |
| `Array_CBF.m` | Bearing against frequency, conventional |
| `Array_MVDR.m` | Bearing against frequency, MVDR |
| `Array_MUSIC_coh.m` | Bearing against time, MUSIC with the strongest frequencies in the recording |
| `Array_MUSIC_Incoherent.m` | Bearing against time, MUSIC with the strongest peaks in each block |
| `FiltnDec.m` | Filters a recording and lowers its sample rate |

## Using your own recordings

Use one column for each microphone. The center microphone is first, then the ring in order. Bearings are measured from the first ring microphone, in the direction the ring is numbered. If that microphone points north and the numbers go clockwise, they are compass bearings.

No recordings are included.

![Beam pattern](beampattern_final.gif)
