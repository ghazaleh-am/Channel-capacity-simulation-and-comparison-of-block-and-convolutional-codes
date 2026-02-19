# Channel-capacity-simulation-and-comparison-of-block-and-convolutional-codes
Objective: To investigate the Shannon limit and how close coding brings us to this limit.
# Implementation details:
1- Calculate the theoretical capacity of the AWGN channel for different bandwidths (Shannon's formula).
2- Implement two types of coding: block code (such as Hamming or Cyclic) and convolutional code (with Viterbi decoder).
3- Compare which coding gives less error at a fixed SNR and what is the coding gain.
# When you look at the graph, you will notice three levels of performance:
1. No coding (black line): Base performance. You need about 9.6 dB of energy to achieve an error of 1e-5.
2. Hamming code (blue line):
o There is a slight improvement (about 1 dB at low errors).
o Note: At very low SNRs (left side of the graph), the blue line is higher than the black line. This is because in high noise, the Hamming decoder makes mistakes and produces even more errors.
3. Convolutional code (red line):
o Absolute winner. It has a very steep slope.
o To achieve the same error of 1e−5, you only need about 5.5 dB of energy.
o Coding Gain: The distance between the black and red lines at a constant error. Here we have about 4 dB of coding gain, which is a very large number in telecommunications (i.e. we can reduce the transmitter power to less than half but have the same quality).
<img width="1227" height="653" alt="BER plot" src="https://github.com/user-attachments/assets/11c7780b-88c0-4de2-8c89-695c4fc7a2d4" />
