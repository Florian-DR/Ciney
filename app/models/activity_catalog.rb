class ActivityCatalog
  # CONTENU À PERSONNALISER :
  # Mettre à jour les distances, les dénivelés et les noms de fichiers ici,
  # ainsi que les titres dans les traductions de la page Activités.
  GPX_TRACE_GROUPS = [
    {
      key: :cycling,
      icon: "fa-bicycle",
      traces: [
        { key: :frandeux, distance: "32 km", elevation: "574", file: "Ciney-Frandeux-32km.gpx" },
        { key: :chevetogne, distance: "42 km", elevation: "672", file: "Ciney-Chevetogne-42km.gpx" },
        { key: :croisette, distance: "70 km", elevation: "785", file: "Ciney-Croisette_Promenade-70km.gpx" },
      ],
    },
    {
      key: :running,
      icon: "fa-person-running",
      traces: [
        { key: :short_loop, distance: "5 km", elevation: "108", file: "Ciney-5km.gpx" },
        { key: :medium_loop, distance: "10 km", elevation: "245", file: "Ciney-10km.gpx" },
        { key: :long_loop, distance: "15 km", elevation: "338", file: "Ciney-15km.gpx" },
      ],
    },
  ].freeze
end
