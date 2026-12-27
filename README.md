# Acoustic Array Processing

MATLAB code for circular arrays of microphones. It finds the direction of a sound, follows vehicles, and looks at the signals in time and frequency.

Full explanation: [Acoustic Array Signal Processing](https://ohmdsp.github.io/acoustic-array-signal-processing/).

![Beam patterns at 50, 100 and 200 Hz, steered around 360 degrees](beampatterns.gif)

The beam of a seven microphone array with a 1.2 m radius, steered all the way around. At 50 Hz the beam is very wide. At 200 Hz the microphones are too far apart, and false beams show up.

![Bearing against time for two simulated vehicles](btr.png)

Two simulated vehicles going by.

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
| `Array_MUSIC_noncoh.m` | Bearing against time, non-coherent MUSIC with the strongest frequencies in the recording |
| `Array_MUSIC_Incoherent.m` | Bearing against time, non-coherent MUSIC with the strongest peaks in each block |
| `Array_STMV.m` | Bearing against time, steered minimum variance |
| `Array_SRP_PHAT.m` | Bearing against time, SRP-PHAT |
| `FiltnDec.m` | Filters a recording and lowers its sample rate |

## Using your own recordings

Use one column for each microphone. The center microphone is first, then the ring in order. Bearings are measured from the first ring microphone, in the direction the ring is numbered. If that microphone points north and the numbers go clockwise, they are compass bearings.

No recordings are included.

## The algorithms

**Conventional (CBF), delay and sum.** Takes out the delays for one direction and adds the microphones. Simple and robust, with a wide beam. `Array_BTR.m` does this in the time domain, so it is wideband. `Array_CBF.m` does it for each frequency. [1]

**MVDR (Capon).** Lets as little power through as possible, but keeps the look direction unchanged. Narrow beam. Narrowband, so it is done for each frequency. It needs enough snapshots, and diagonal loading keeps it stable. [2, 3]

**MUSIC.** Splits the covariance matrix into signal and noise, and looks for directions with nothing in the noise part. Very sharp, but you need to know the number of sources, and the output isn't power. Both versions here are non-coherent: each frequency has its own covariance matrix, and the results are added. [4, 5]

**STMV (steered minimum variance).** Lines up all the frequencies for each look direction and adds them into one covariance matrix. Wideband. Every frequency counts as a snapshot, so a short window is enough for a moving source. [6]

**SRP-PHAT.** Delay and sum on every pair of microphones, using only the phase. Wideband. Every frequency counts the same, so one loud tone can't take over. The beam is wide, but there is little clutter. [7, 8]

### References

1. H. L. Van Trees, *Optimum Array Processing*, Wiley, 2002.
2. J. Capon, "High-resolution frequency-wavenumber spectrum analysis," *Proc. IEEE*, vol. 57, no. 8, pp. 1408–1418, 1969.
3. B. D. Carlson, "Covariance matrix estimation errors and diagonal loading in adaptive arrays," *IEEE Trans. Aerospace and Electronic Systems*, vol. 24, no. 4, pp. 397–401, 1988.
4. R. O. Schmidt, "Multiple emitter location and signal parameter estimation," *IEEE Trans. Antennas and Propagation*, vol. 34, no. 3, pp. 276–280, 1986.
5. M. Wax, T.-J. Shan, and T. Kailath, "Spatio-temporal spectral analysis by eigenstructure methods," *IEEE Trans. ASSP*, vol. 32, no. 4, pp. 817–827, 1984.
6. J. Krolik and D. Swingler, "Multiple broad-band source location using steered covariance matrices," *IEEE Trans. ASSP*, vol. 37, no. 10, pp. 1481–1494, 1989.
7. C. H. Knapp and G. C. Carter, "The generalized correlation method for estimation of time delay," *IEEE Trans. ASSP*, vol. 24, no. 4, pp. 320–327, 1976.
8. J. H. DiBiase, *A High-Accuracy, Low-Latency Technique for Talker Localization in Reverberant Environments Using Microphone Arrays*, Ph.D. thesis, Brown University, 2000.
