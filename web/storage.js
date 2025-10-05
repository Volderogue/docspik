// Gestion du localStorage pour le web
window.flutterStorage = {
        get: function(key) {
            try {
                return localStorage.getItem(key);
            } catch (e) {
                console.error('Erreur lors de la récupération du localStorage:', e);
                return null;
            }
        },

        set: function(key, value) {
            try {
                localStorage.setItem(key, value);
            } catch (e) {
                console.error('Erreur lors de la sauvegarde dans localStorage:', e);
            }
        },

        remove: function(key) {
            try {
                localStorage.removeItem(key);
            } catch (e) {
                console.error('Erreur lors de la suppression du localStorage:', e);
            }
        }