% =========================================================================
% Project: Channel Capacity & Coding Comparison
% Topics:  Uncoded vs. Block Code (Hamming) vs. Convolutional Code
% =========================================================================

clc;
clear;
close all;

%% 1. System Parameters
N_bits = 1e5;           % Number of bits to simulate
Eb_N0_dB = 0:1:10;      % SNR range (0 to 10 dB)

% --- Hamming(7,4) Parameters ---
n_ham = 7; k_ham = 4;
rate_ham = k_ham / n_ham;

% --- Convolutional Code Parameters (Rate 1/2, K=7) ---
% Standard Generator Polynomials for K=7: [171, 133] in Octal
trellis = poly2trellis(7, [171 133]);
rate_conv = 1/2;
traceback_depth = 32; % Depth for Viterbi Decoder (usually 5*K)

% Prepare arrays for results
BER_uncoded = zeros(size(Eb_N0_dB));
BER_hamming = zeros(size(Eb_N0_dB));
BER_conv    = zeros(size(Eb_N0_dB));

disp('Starting Simulation: Uncoded vs Hamming vs Convolutional...');

%% 2. Main Simulation Loop
for i = 1:length(Eb_N0_dB)
    
    % --- Generate Data ---
    % Make sure N_bits is divisible by k_ham for block coding
    N_bits = ceil(N_bits/k_ham)*k_ham; 
    data = randi([0 1], N_bits, 1);
    
    % =====================================================================
    % 1. UNCODED SYSTEM
    % =====================================================================
    % Modulation (BPSK: 0->-1, 1->+1)
    tx_uncoded = 2*data - 1;
    
    % Noise (Rate = 1)
    snr_lin = 10^(Eb_N0_dB(i)/10);
    noise_sigma = sqrt(1 / (2 * snr_lin));
    rx_uncoded = tx_uncoded + noise_sigma * randn(size(tx_uncoded));
    
    % Detection
    rx_bits_uncoded = rx_uncoded > 0;
    [~, BER_uncoded(i)] = biterr(data, rx_bits_uncoded);
    
    
    % =====================================================================
    % 2. BLOCK CODED SYSTEM (Hamming 7,4)
    % =====================================================================
    % Encoding
    mat_data = reshape(data, k_ham, []).';
    enc_mat_ham = encode(mat_data, n_ham, k_ham, 'hamming/binary');
    tx_bits_ham = enc_mat_ham.'; tx_bits_ham = tx_bits_ham(:);
    
    % Modulation (BPSK)
    tx_sig_ham = 2*tx_bits_ham - 1;
    
    % Noise (Adjusted for Code Rate!)
    % Es = Rate * Eb
    snr_lin_ham = snr_lin * rate_ham; 
    noise_sigma_ham = sqrt(1 / (2 * snr_lin_ham));
    rx_sig_ham = tx_sig_ham + noise_sigma_ham * randn(size(tx_sig_ham));
    
    % Hard Decision Detection
    rx_bits_raw_ham = rx_sig_ham > 0;
    
    % Decoding
    rx_mat_ham = reshape(rx_bits_raw_ham, n_ham, []).';
    dec_mat_ham = decode(rx_mat_ham, n_ham, k_ham, 'hamming/binary');
    rx_bits_ham = dec_mat_ham.'; rx_bits_ham = rx_bits_ham(:);
    
    [~, BER_hamming(i)] = biterr(data, rx_bits_ham);
    
    
    % =====================================================================
    % 3. CONVOLUTIONAL CODED SYSTEM (Viterbi Decoding)
    % =====================================================================
    % Encoding
    tx_bits_conv = convenc(data, trellis);
    
    % Modulation
    tx_sig_conv = 2*tx_bits_conv - 1;
    
    % Noise (Adjusted for Rate 1/2)
    snr_lin_conv = snr_lin * rate_conv;
    noise_sigma_conv = sqrt(1 / (2 * snr_lin_conv));
    rx_sig_conv = tx_sig_conv + noise_sigma_conv * randn(size(tx_sig_conv));
    
    % Viterbi Decoding (Hard Decision for fairness with Hamming)
    % Note: You can use Soft Decision for even better results!
    rx_bits_raw_conv = rx_sig_conv > 0; % Hard slicing
    
    % 'term' mode assumes signal is terminated properly, works well for blocks
    % Alternatively use 'trunc' or 'cont' with delay management.
    % We use 'cont' and handle delay manually for demonstration.
    rx_decoded_conv = vitdec(rx_bits_raw_conv, trellis, traceback_depth, 'cont', 'hard');
    
    % --- Handling Viterbi Delay ---
    % vitdec in 'cont' mode has a delay equal to traceback_depth.
    % We must compare data(1:end-delay) with rx(delay+1:end)
    valid_data = data(1 : end-traceback_depth);
    valid_rx   = rx_decoded_conv(traceback_depth+1 : end);
    
    [~, BER_conv(i)] = biterr(valid_data, valid_rx);
    
    
    fprintf('Eb/N0: %d dB | Uncoded: %.4f | Hamming: %.4f | Conv: %.4f\n', ...
        Eb_N0_dB(i), BER_uncoded(i), BER_hamming(i), BER_conv(i));
end

%% 3. Theoretical & Capacity Visualization
% Theoretical Uncoded BPSK
ber_theo = 0.5 * erfc(sqrt(10.^(Eb_N0_dB/10)));

figure;
semilogy(Eb_N0_dB, ber_theo, 'k-', 'LineWidth', 1.5); hold on;
semilogy(Eb_N0_dB, BER_uncoded, 'ko', 'LineWidth', 1.5); 
semilogy(Eb_N0_dB, BER_hamming, 'b-s', 'LineWidth', 2, 'MarkerSize', 8);
semilogy(Eb_N0_dB, BER_conv, 'r-^', 'LineWidth', 2, 'MarkerSize', 8);

% Add Shannon Limit Line (Vertical) for Rate 1/2
% Shannon Limit for R=1/2 is approx 0.2 dB. We draw a line to show it.
xline(0.2, 'g--', 'Shannon Limit (R=1/2)', 'LineWidth', 2);

grid on;
xlabel('Eb/N0 (dB)');
ylabel('Bit Error Rate (BER)');
title('Comparison: Uncoded vs. Block vs. Convolutional Codes');
legend('Theoretical Uncoded', 'Simulated Uncoded', ...
       'Block Code (Hamming 7,4)', 'Convolutional (K=7, R=1/2)', 'Location', 'SouthWest');
axis([0 10 1e-6 1]);