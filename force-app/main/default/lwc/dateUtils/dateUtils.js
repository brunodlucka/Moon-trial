const converterYYYYMMDDParaDataUTC = (dateString) => {
    if (!dateString) return null;
    const parts = dateString.split('-');
    if (parts.length === 3) {
        const year = parseInt(parts[0], 10);
        const month = parseInt(parts[1], 10) - 1; // Month is 0-indexed
        const day = parseInt(parts[2], 10);
        return new Date(Date.UTC(year, month, day));
    }
    return null;
};

const formatarDataUTCParaYYYYMMDD = (date) => {
    const year = date.getUTCFullYear();
    const month = (date.getUTCMonth() + 1).toString().padStart(2, '0');
    const day = date.getUTCDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
};

const obterDataHojeYYYYMMDD = () => {
    const today = new Date();
    const year = today.getFullYear();
    const month = (today.getMonth() + 1).toString().padStart(2, '0');
    const day = today.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
};

const obterDataHojeYYYYMMDDAlias = () => {
    return obterDataHojeYYYYMMDD();
}

const somarDiasNaDataYYYYMMDD = (dateString, days) => {
    const date = converterYYYYMMDDParaDataUTC(dateString);
    if (!date) return null;
    date.setUTCDate(date.getUTCDate() + days);
    return formatarDataUTCParaYYYYMMDD(date);
};

const obterDataAmanhaYYYYMMDD = () => {
    return somarDiasNaDataYYYYMMDD(obterDataHojeYYYYMMDD(), 1);
}

const converterYYYYMMDDParaDDMMYYYY = (yyyymmdd) => {
    if (!yyyymmdd) return null;
    const parts = yyyymmdd.split('-');
    if (parts.length === 3) {
        const year = parts[0];
        const month = parts[1];
        const day = parts[2];
        return `${day}/${month}/${year}`;
    }
    return null;
}


export {
    converterYYYYMMDDParaDataUTC,
    formatarDataUTCParaYYYYMMDD,
    obterDataHojeYYYYMMDD,
    somarDiasNaDataYYYYMMDD,
    converterYYYYMMDDParaDDMMYYYY,
    obterDataHojeYYYYMMDDAlias,
    obterDataAmanhaYYYYMMDD
};
