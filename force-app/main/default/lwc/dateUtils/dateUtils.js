/**
 * @description Utilities for handling dates in YYYY-MM-DD format, avoiding timezone issues.
 */

/**
 * Parses a 'YYYY-MM-DD' string into a Date object in UTC.
 * This is safer than new Date('YYYY-MM-DD') which can have implementation-dependent behavior.
 * @param {string} dateString - The date string in YYYY-MM-DD format.
 * @returns {Date} A Date object representing the given date in UTC.
 */
const parseYYYYMMDD = (dateString) => {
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

/**
 * Formats a Date object into a 'YYYY-MM-DD' string.
 * Uses UTC methods to prevent timezone shifts.
 * @param {Date} date - The date object to format.
 * @returns {string} A date string in YYYY-MM-DD format.
 */
const formatToYYYYMMDD = (date) => {
    const year = date.getUTCFullYear();
    const month = (date.getUTCMonth() + 1).toString().padStart(2, '0');
    const day = date.getUTCDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
};

/**
 * Gets today's date in the runtime's timezone, but returns it as a 'YYYY-MM-DD' string.
 * @returns {string} Today's date in YYYY-MM-DD format.
 */
const getToday = () => {
    // We use new Date() to get today in the user's local timezone
    const today = new Date();
    // But we manually construct the string to avoid timezone conversions and formatting issues.
    const year = today.getFullYear();
    const month = (today.getMonth() + 1).toString().padStart(2, '0');
    const day = today.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
};

/**
 * Alias for getToday()
 * @returns {string} Today's date in YYYY-MM-DD format.
 */
const hojeYYYYMMDD = () => {
    return getToday();
}

/**
 * Adds a specified number of days to a date given in 'YYYY-MM-DD' format.
 * @param {string} dateString - The start date in YYYY-MM-DD format.
 * @param {number} days - The number of days to add (can be negative).
 * @returns {string} The new date in YYYY-MM-DD format.
 */
const addDays = (dateString, days) => {
    const date = parseYYYYMMDD(dateString);
    if (!date) return null;
    date.setUTCDate(date.getUTCDate() + days);
    return formatToYYYYMMDD(date);
};

/**
 * Gets tomorrow's date as a 'YYYY-MM-DD' string.
 * @returns {string} Tomorrow's date in YYYY-MM-DD format.
 */
const amanhaYYYYMMDD = () => {
    return addDays(getToday(), 1);
}

/**
 * Converts a date string from 'DD/MM/YYYY' to 'YYYY-MM-DD'.
 * @param {string} ddmmyyyy - The date string in DD/MM/YYYY format.
 * @returns {string} The date string in YYYY-MM-DD format or null if invalid.
 */
const fromDDMMYYYY = (ddmmyyyy) => {
    if (!ddmmyyyy) return null;
    const parts = ddmmyyyy.split('/');
    if (parts.length === 3) {
        const day = parts[0].padStart(2, '0');
        const month = parts[1].padStart(2, '0');
        const year = parts[2];
        return `${year}-${month}-${day}`;
    }
    return null;
}

/**
 * Converts a date string from 'YYYY-MM-DD' to 'DD/MM/YYYY'.
 * @param {string} yyyymmdd - The date string in YYYY-MM-DD format.
 * @returns {string} The date string in DD/MM/YYYY format or null if invalid.
 */
const toDDMMYYYY = (yyyymmdd) => {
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
    parseYYYYMMDD,
    formatToYYYYMMDD,
    getToday,
    addDays,
    fromDDMMYYYY,
    toDDMMYYYY,
    hojeYYYYMMDD,
    amanhaYYYYMMDD
};
