clc;clear;close all
DOA = [-0.4 -0.1 0.1 0.3 0.4] * pi;
P = length(DOA); % number of source
power = [10 10 20 50 20];
noise_power = 1;
M = 30;
a = steering_vectors(DOA,M);

num_MC = 1000;
num_realization = 10;
theta_axis = (-0.5:0.001:0.5) * pi;
spectrum_mean = zeros(size(theta_axis));
for jj = 1:num_MC
    R = zeros(M);
    for ii = 1:num_realization
        data = a * sqrt(power.') + randn(M,1) * sqrt(noise_power);
        R = R +  data * data' / num_realization;
    end
    spectrum = MUSIC(R,P,M,theta_axis);
    spectrum_mean = spectrum_mean + spectrum / num_MC;
end

spectrum_dB = 10*log10(spectrum_mean);
plot(theta_axis, spectrum_dB,"LineWidth",2);
xline(DOA, "LineWidth", 2, "Color", "red");
xlabel("$\theta$","Interpreter","latex")
ylabel("Amplitude(dB)","Interpreter","latex")
title("MUSIC spectrum","Interpreter","latex")
grid on 
set(gca,"FontSize",18)

function spectrum = MUSIC(R, P, M, theta_axis)
    % EVD
    [U_noise, ~] = eigs(R, size(R, 1) - P, 'smallestreal');

    % frequency matrix
    V_matrix = steering_vectors(theta_axis, M);

    % calculate
    spectrum = 1 ./ sum(abs(V_matrix' * U_noise).^2, 2);

    spectrum = spectrum.';
end

function output = steering_vectors(theta,M)
    % f is a scalar or a row vector
    % the output can be a column vector or scalar
    output = (exp(1i*pi*( ((0:M-1).') * sin(theta))));
end