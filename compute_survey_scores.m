% File names
input_file = 'survey.csv';
output_file = 'processed_inputs.csv';

% Read CSV
T = readtable(input_file, 'PreserveVariableNames', true);
vars = T.Properties.VariableNames;

% Categories and output column names
categories = {'Hiz_', 'Fiyat_', 'Baglanti kopma sorunu_', 'Musteri Hizmetleri_'};
out_names = {'service','price','disconnect','customer_service'};

% Initialize output table
out = table();

% Add id and Ilce columns if present
if any(strcmp(vars,'id'))
    out.id = T.id;
end

ilce_idx = find(contains(vars,'Ilce','IgnoreCase',true),1);
if ~isempty(ilce_idx)
    out.Ilce = T{:, ilce_idx};
end

% Calculate score for each category
for k = 1:numel(categories)
    cat = categories{k};
    
    % Select relevant columns
    idx = find(startsWith(vars, cat, 'IgnoreCase', true));
    varlist = vars(idx);
    
    % Find columns for positive, negative, neutral, and unsure
    mem_col  = varlist(contains(varlist, 'Memnunum', 'IgnoreCase', true) & ...
                       ~contains(varlist, 'Ne', 'IgnoreCase', true));
    neg_col  = varlist(contains(varlist, 'Memnun Degilim', 'IgnoreCase', true) & ...
                       ~contains(varlist, 'Ne', 'IgnoreCase', true));
    neut_col = varlist(contains(varlist, 'Ne Memnunum', 'IgnoreCase', true));
    uns_col  = varlist(contains(varlist, 'Emin Degilim', 'IgnoreCase', true) | ...
                       contains(varlist, 'Fikrim Yok', 'IgnoreCase', true));
    
    % Extract values
    mem_vals  = T.(mem_col{1});
    neg_vals  = T.(neg_col{1});
    neut_vals = T.(neut_col{1});
    uns_vals  = T.(uns_col{1});
    
    % Total responses and score
    total = mem_vals + neg_vals + neut_vals + uns_vals;
    score = (mem_vals - neg_vals) ./ total;
    
    % Normalize to 0-1
    out.(out_names{k}) = (score + 1)/2;
end

% Save processed data as CSV
writetable(out, output_file);
disp(['processed_inputs.csv created: ' output_file]);
