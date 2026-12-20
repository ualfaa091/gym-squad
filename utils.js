(function (root, factory) {
    const utilities = factory();

    if (typeof module !== 'undefined' && module.exports) {
        module.exports = utilities;
    }

    root.GymSquadUtils = utilities;
}(typeof globalThis !== 'undefined' ? globalThis : this, function () {
    function rangoDelDia(fecha) {
        const inicio = new Date(fecha);
        inicio.setHours(0, 0, 0, 0);

        const fin = new Date(fecha);
        fin.setHours(23, 59, 59, 999);

        return {
            inicio: inicio.toISOString(),
            fin: fin.toISOString()
        };
    }

    function obtenerRutaFoto(referencia, supabaseUrl) {
        if (!referencia) return null;

        const prefijo = `${supabaseUrl}/storage/v1/object/public/fotos-gym/`;
        if (referencia.startsWith(prefijo)) {
            return referencia.slice(prefijo.length);
        }

        return referencia;
    }

    return { rangoDelDia, obtenerRutaFoto };
}));
