function res = CtoK(val)

    res = (val + 273.15);
    if res<0; warning('Absolute temperature cannot be negative!'); end
    
end