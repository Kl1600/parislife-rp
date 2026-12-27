Config = {
  TriggerLoad = 'esx:playerLoaded',
  PropsDetecteur = "bostra_detector",
  NotifOX = false, -- Changer à false pour utiliser les notifications bulletin
  VolumeBipBip = 0.05,
  NomItemDDM = 'ddm',
  PrixDDM = 2500, -- Remplace par le prix réel du détecteur
  DetectionRadius = 50.0, -- Le rayon dans lequel l'objet peut être détecté
  DurerRecup = 5000,
  LabelCircle = 'Récupération de l\'objet',
  TempsCooldownVente = 5, -- Cooldown en secondes,
  PositionCircle  = 'bottom',
  HotDistance = 5.0, -- Distance pour afficher la notification "Chaud"
  WarmDistance = 15.0, -- Distance pour afficher la notification "Tiède"
  TailleX = 0.5,
  TailleY = 0.5,
  PlacementX = 0.7,
  PlacementY = 0.95,
  PlacementObjectFoundX = 0.7,
  PlacementObjectFoundY = 0.90,
  SearchZones = {
    {
        coords = {x = -1838.2445068359, y = -760.07354736328, z = 8.4277830123901},
        radius = 50.0,
        blip = {
            sprite = 487,
            color = 5,
            scale = 0.6,
            label = "Détecteur de Métaux | Zone de recherche"
        }
    },
    -- Ajoutez autant de zones que nécessaire
},
SellBlips = {-- Blips vente objets
  active = true,
  coords = vector3(451.5763, -1977.844, 23.18627),
  sprite = 487,
  color = 3,
  scale = 0.6,
  name = "Acheteur de Métaux (Métaux)"
},
Ped = { -- Ped vente objets
  enabled = true,
  model = "a_f_y_beach_02",
  coords = vector3(451.5763, -1977.844, 23.18627-1),
  heading = -30.3240203857422,
  minZ = 27.0,
  maxZ = 30.0,
},
VenteObjets = vector3(451.5763, -1977.844, 23.18627),
DistanceActions = 1.5,
FoundItems = {
    {item = 'coin_silver', label = 'Pièce en argent', minAmount = 1, maxAmount = 1, price = 25},
    {item = 'old_ring', label = 'Vieille bague', minAmount = 1, maxAmount = 1, price = 24},
    {item = 'ancient_key', label = 'Clé ancienne', minAmount = 1, maxAmount = 1, price = 35},
    {item = 'gold_watch', label = 'Montre en or', minAmount = 1, maxAmount = 1, price = 100},
    {item = 'silver_ring', label = 'Bague en argent', minAmount = 1, maxAmount = 1, price = 35},
    {item = 'necklace', label = 'Collier', minAmount = 1, maxAmount = 1, price = 40},
    {item = 'coin', label = 'Vieille pièce de monnaie', minAmount = 1, maxAmount = 10, price = 15},
    {item = 'bracelet', label = 'Bracelet', minAmount = 1, maxAmount = 1, price = 25},
    {item = 'key', label = 'Clé', minAmount = 1, maxAmount = 1, price = 10},
    {item = 'earring', label = 'Boucle d\'oreille', minAmount = 1, maxAmount = 4, price = 20},
    {item = 'medal', label = 'Médaille', minAmount = 1, maxAmount = 1, price = 45},
    {item = 'pocket_watch', label = 'Montre de poche', minAmount = 1, maxAmount = 1, price = 30},
    {item = 'compass', label = 'Boussole', minAmount = 1, maxAmount = 1, price = 35},
    {item = 'cufflinks', label = 'Boutons de manchette', minAmount = 1, maxAmount = 4, price = 25},
    {item = 'toy_car', label = 'Voiture jouet', minAmount = 1, maxAmount = 1, price = 15},
    {item = 'camera', label = 'Appareil photo', minAmount = 1, maxAmount = 1, price = 14},
    {item = 'sunglasses', label = 'Lunettes de soleil', minAmount = 1, maxAmount = 1, price = 24},
    {item = 'ring', label = 'Anneau', minAmount = 1, maxAmount = 1, price = 30},
    {item = 'canette', label = 'Canette', minAmount = 1, maxAmount = 1, price = 5},
    {item = 'spoon', label = 'Cuillère', minAmount = 1, maxAmount = 1, price = 10},
},
Logs = {
  DescriptionLogs = "Journal des ventes",
  IconLogs = "", -- Remplacez par l'URL de l'icône
  CouleurLogs = 16711680, -- Couleur en format décimal
  NameLogs = "Vente d'objets",
  GainObjets = "https://discord.com/api/webhooks/1430601398554198157/kPPcV1vAVpDL6N_nnW3GHJPVWmNKS0X-v_gBKuBTRD8eQMZ1WGNvehP7n0gXH1uqn375" -- Remplacez par l'URL de votre webhook
},
Notifications = {
  NotInZone = {
      ox = {
          title = "Information",
          position = 'top-center',
          description = "Vous ne pouvez utiliser le détecteur de métaux que dans les zones désignées.",
          type = "info"
      },
      bulletin = {
          message = "Vous ne pouvez utiliser le détecteur de métaux que dans les zones désignées.",
          title = "Information",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  PutAwayDetector = {
      ox = {
          title = "Information",
          position = 'top-center',
          description = "Vous avez rangé votre détecteur de métaux.",
          type = "info"
      },
      bulletin = {
          message = "Vous avez rangé votre détecteur de métaux.",
          title = "Information",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  EquipDetector = {
      ox = {
          title = "Information",
          position = 'top-center',
          description = "Vous avez équipé un détecteur de métaux.",
          type = "info"
      },
      bulletin = {
          message = "Vous avez équipé un détecteur de métaux.",
          title = "Information",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  FoundObject = {
    ox = {
        title = "Objet trouvé",
        position = 'top-center',
        description = "Vous avez trouvé %d %s !", 
        type = "success"
    },
    bulletin = {
        message = "Vous avez trouvé %d %s !",
        title = "Objet trouvé",
        subtitle = "",
        icon = 'CHAR_LESTER_DEATHWISH'
    }
},
  MoveCloser = {
      ox = {
          title = "Information",
          position = 'top-center',
          description = "Approchez-vous de la zone de recherche marquée.",
          type = "info"
      },
      bulletin = {
          message = "Approchez-vous de la zone de recherche marquée.",
          title = "Information",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  SuccessSell = {
      ox = {
          title = "Succès",
          position = 'top-center',
          description = "Vous avez vendu vos objets trouvés.",
          type = "success"
      },
      bulletin = {
          message = "Vous avez vendu vos objets trouvés.",
          title = "Succès",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  ErrorSell = {
      ox = {
          title = "Erreur",
          position = 'top-center',
          description = "Vous n'avez pas d'objets à vendre.",
          type = "error"
      },
      bulletin = {
          message = "Vous n'avez pas d'objets à vendre.",
          title = "Erreur",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  OutOfZoneWarning = {
      ox = {
          title = "Attention",
          position = 'top-center',
          description = "Vous avez quitté la zone de recherche. Retournez-y dans les 10 secondes, sinon la recherche sera annulée.",
          type = "warning"
      },
      bulletin = {
          message = "Vous avez quitté la zone de recherche. Retournez-y dans les 10 secondes, sinon la recherche sera annulée.",
          title = "Attention",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  OutOfZoneCancel = {
      ox = {
          title = "Recherche annulée",
          position = 'top-center',
          description = "Vous avez quitté la zone de recherche trop longtemps.",
          type = "error"
      },
      bulletin = {
          message = "Vous avez quitté la zone de recherche trop longtemps.",
          title = "Recherche annulée",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  DeathCancel = {
      ox = {
          title = "Recherche annulée",
          position = 'top-center',
          description = "Vous êtes mort.",
          type = "error"
      },
      bulletin = {
          message = "Vous êtes mort.",
          title = "Recherche annulée",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  VehicleProhibited = {
      ox = {
          title = "Véhicule interdit",
          position = 'top-center',
          description = "Les véhicules ne sont pas autorisés dans la zone de recherche.",
          type = "error"
      },
      bulletin = {
          message = "Les véhicules ne sont pas autorisés dans la zone de recherche.",
          title = "Véhicule interdit",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  Cooldown = {
      ox = {
          title = "Cooldown",
          position = 'top-center',
          description = "Vous devez attendre avant de pouvoir vendre à nouveau.",
          type = "error"
      },
      bulletin = {
          message = "Vous devez attendre avant de pouvoir vendre à nouveau.",
          title = "Cooldown",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  ItemCooldown = {
      ox = {
          title = "Cooldown",
          position = 'top-center',
          description = "Vous devez attendre %s secondes avant d'utiliser cet objet à nouveau.",
          type = "error"
      },
      bulletin = {
          message = "Vous devez attendre %s secondes avant d'utiliser cet objet à nouveau.",
          title = "Cooldown",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  RecupererItem = {
      ox = {
          title = "Objet récupéré",
          position = 'top-center',
          description = "Vous avez récupéré %d %s.",
          type = "success"
      },
      bulletin = {
          message = "Vous avez récupéré %d %s.",
          title = "Objet récupéré",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  },
  NotEnoughMoney = {
      ox = {
          title = "Fonds insuffisants",
          position = 'top-center',
          description = "Vous n'avez pas assez d'argent pour acheter le détecteur.",
          type = "error"
      },
      bulletin = {
          message = "Vous n'avez pas assez d'argent pour acheter le détecteur.",
          title = "Fonds insuffisants",
          subtitle = "",
          icon = 'CHAR_LESTER_DEATHWISH'
      }
  }
}
}
