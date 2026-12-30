// Texts of the launcher that Plasma has no translation for.
// tr(text, locale name): the text in the user's language, or in English.
.pragma library

const words = {
    "All apps": { fr: "Toutes les applis", es: "Todas", de: "Alle Apps", it: "Tutte le app", pt: "Todos os apps" },
    "Productivity": { fr: "Productivité", es: "Productividad", de: "Produktivität", it: "Produttività", pt: "Produtividade" },
    "Developing": { fr: "Développement", es: "Desarrollo", de: "Entwicklung", it: "Sviluppo", pt: "Desenvolvimento" },
    "Multimedia": { fr: "Multimédia", it: "Multimedia", pt: "Multimídia" },
    "Games": { fr: "Jeux", es: "Juegos", de: "Spiele", it: "Giochi", pt: "Jogos" },
    "Social": { fr: "Social", de: "Soziales" },
    "Internet": {},
    "Education": { fr: "Éducation", es: "Educación", de: "Bildung", it: "Istruzione", pt: "Educação" },
    "System": { fr: "Système", es: "Sistema", it: "Sistema", pt: "Sistema" },
    "Other": { fr: "Autres", es: "Otras", de: "Sonstige", it: "Altro", pt: "Outros" },
    "Favorites": { fr: "Favoris", es: "Favoritos", de: "Favoriten", it: "Preferiti", pt: "Favoritos" },
    "Recent": { fr: "Récents", es: "Recientes", de: "Zuletzt verwendet", it: "Recenti", pt: "Recentes" },
    "Search anything": { fr: "Rechercher", es: "Buscar", de: "Suchen", it: "Cerca", pt: "Pesquisar" },
    "No results": { fr: "Aucun résultat", es: "Sin resultados", de: "Keine Ergebnisse", it: "Nessun risultato", pt: "Nenhum resultado" },
    "Add to favorites": { fr: "Ajouter aux favoris", es: "Añadir a favoritos", de: "Zu Favoriten hinzufügen", it: "Aggiungi ai preferiti", pt: "Adicionar aos favoritos" },
    "Remove from favorites": { fr: "Retirer des favoris", es: "Quitar de favoritos", de: "Aus Favoriten entfernen", it: "Rimuovi dai preferiti", pt: "Remover dos favoritos" },
    "Clear": { fr: "Effacer", es: "Borrar", de: "Leeren", it: "Cancella", pt: "Limpar" },
    "Power": { fr: "Alimentation", es: "Energía", de: "Energie", it: "Alimentazione", pt: "Energia" },
    "Sleep": { fr: "Mettre en veille", es: "Suspender", de: "Standby", it: "Sospendi", pt: "Suspender" },
    "Log out": { fr: "Se déconnecter", es: "Cerrar sesión", de: "Abmelden", it: "Termina sessione", pt: "Encerrar sessão" },
    "Shut down": { fr: "Éteindre", es: "Apagar", de: "Herunterfahren", it: "Arresta", pt: "Desligar" },
    "Files": { fr: "Fichiers", es: "Archivos", de: "Dateien", it: "File", pt: "Arquivos" },
    "Show as grid": { fr: "Afficher en grille", es: "Ver como cuadrícula", de: "Als Raster anzeigen", it: "Mostra come griglia", pt: "Mostrar em grade" },
    "Show as list": { fr: "Afficher en liste", es: "Ver como lista", de: "Als Liste anzeigen", it: "Mostra come elenco", pt: "Mostrar em lista" },
    "General": { fr: "Général", de: "Allgemein", it: "Generale", pt: "Geral" },
    "Show favorites": { fr: "Afficher les favoris", es: "Mostrar favoritos", de: "Favoriten anzeigen", it: "Mostra i preferiti", pt: "Mostrar favoritos" },
    "Show recently used apps": { fr: "Afficher les applis récentes", es: "Mostrar apps recientes", de: "Zuletzt verwendete Apps anzeigen", it: "Mostra le app recenti", pt: "Mostrar apps recentes" },
    "Hidden apps": { fr: "Applis masquées", es: "Apps ocultas", de: "Ausgeblendete Apps", it: "App nascoste", pt: "Apps ocultos" },
    "Show them again": { fr: "Les réafficher", es: "Volver a mostrarlas", de: "Wieder anzeigen", it: "Mostrale di nuovo", pt: "Mostrar novamente" }
};

function tr(text, locale) {
    const word = words[text];
    return (word && word[String(locale).slice(0, 2)]) || text;
}
