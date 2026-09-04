function res = FtoK(val)

    res = (val + 459.67) / 1.8;
    if res<0; warning('Absolute temperature cannot be negative!'); end
    
end