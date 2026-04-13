% 1. Access the actual network inside the struct
% According to your screenshot, it is under the field 'Network'
myNet = trainedSoCModel.Network;

% 2. Use the network to predict SoC
% We call the network object directly with our inputs
predictedSoC = myNet(ANN_Inputs);

% 3. Plot the results to prove it works
figure;
plot(ANN_Targets, 'b', 'LineWidth', 1.5); hold on;
plot(predictedSoC, 'r--', 'LineWidth', 1);
legend('True SoC', 'ANN Estimated SoC');
title('FYP Result: Neural Network SoC Estimation Accuracy');
xlabel('Time Samples');
ylabel('State of Charge (0 to 1)');
grid on;