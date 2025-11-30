% Load the FIS model
fis = readfis('model.fis');

% Read processed input data
T = readtable('processed_inputs.csv');

% Extract required input columns
X = [T.service, T.price, T.disconnect, T.customer_service];

% Evaluate the FIS for all rows
general_satisfaction = evalfis(fis, X);

% Add the result as a new column
T.general_satisfaction = general_satisfaction;

% Save the results to CSV
writetable(T, 'processed_outputs.csv');
disp('processed_outputs.csv created!');