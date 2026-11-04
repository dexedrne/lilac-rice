.pragma library

function validWpaPsk(password) {
    const value = String(password);
    return (value.length >= 8 && value.length <= 63)
        || (value.length === 64 && /^[0-9a-fA-F]{64}$/.test(value));
}

function validSae(password) {
    return String(password).length > 0;
}
