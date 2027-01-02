local APJA, APJ, OPJ = 0, 2, 4
local function grade(min) return { police = min, gendarmerie = min } end

Config.Cadres = {
    { key = 'flagrance', label = 'Enquête de flagrance', text = 'Agissant en enquête de flagrance', art = '53 et suivants' },
    { key = 'preliminaire', label = 'Enquête préliminaire', text = 'Agissant en enquête préliminaire', art = '75 et suivants' },
    { key = 'commission', label = 'Commission rogatoire', text = "Agissant en exécution de la commission rogatoire délivrée par ..., juge d'instruction au tribunal judiciaire de ...", art = '151 et suivants' },
    { key = 'mort', label = 'Recherche des causes de la mort', text = 'Agissant en recherche des causes de la mort', art = '74' },
    { key = 'disparition', label = 'Disparition inquiétante', text = "Agissant en recherche des causes d'une disparition inquiétante", art = '74-1' },
    { key = 'administratif', label = 'Police administrative', text = 'Agissant en matière de police administrative', art = '78-2' },
}

Config.Snippets = {
    bloc_identite = [[
SUR SON IDENTITÉ :
Je me nomme {NOM} {prenom}, je suis né{e} le {naissance} à {lieu_naissance}. Je suis de nationalité {nationalite}.
Je demeure {adresse}. Je suis joignable au {telephone}.
J'exerce la profession de {profession}.
SUR SA SITUATION PERSONNELLE :
Je suis célibataire / marié{e} / pacsé{e} / divorcé{e}. J'ai ... enfant(s) à charge.
Mes revenus mensuels sont d'environ ... euros.
Je suis / ne suis pas titulaire du permis de conduire.
Je n'ai jamais été condamné{e} / J'ai déjà été condamné{e} pour : ...]],

    bloc_identite_courte = [[
SUR SON IDENTITÉ :
Je me nomme {NOM} {prenom}, je suis né{e} le {naissance} à {lieu_naissance}. Je suis de nationalité {nationalite}.
Je demeure {adresse}. Je suis joignable au {telephone}.
J'exerce la profession de {profession}.]],

    bloc_droits_libre = [[
SUR LA NOTIFICATION DES DROITS :
Préalablement à son audition, informons {civilite} {NOM}, en application de l'article 61-1 du code de procédure pénale :
- de la qualification, de la date et du lieu présumés de l'infraction de {infraction} qu'{il} est soupçonné{e} d'avoir commise ou tenté de commettre ;
- de son droit de quitter à tout moment les locaux où {il} est entendu{e} ;
- de son droit d'être assisté{e} par un interprète ;
- de son droit de faire des déclarations, de répondre aux questions qui lui sont posées ou de se taire ;
- de son droit d'être assisté{e} au cours de son audition par un avocat, choisi ou commis d'office, les frais étant à sa charge sauf si {il} remplit les conditions de l'aide juridictionnelle ;
- de la possibilité de bénéficier gratuitement de conseils juridiques dans une structure d'accès au droit.
QUESTION : Avez-vous compris vos droits ?
RÉPONSE :
QUESTION : Souhaitez-vous être assisté{e} d'un avocat ?
RÉPONSE :
QUESTION : Souhaitez-vous l'assistance d'un interprète ?
RÉPONSE : ]],

    bloc_droits_gav = [[
Informons {civilite} {NOM}, en application des articles 63-1 et suivants du code de procédure pénale :
- de son placement en garde à vue ainsi que de la durée de la mesure, soit vingt-quatre heures, et de la ou des prolongations dont elle peut faire l'objet ;
- de la qualification, de la date et du lieu présumés de l'infraction de {infraction} qu'{il} est soupçonné{e} d'avoir commise ou tenté de commettre ;
- des motifs justifiant la mesure, prévus à l'article 62-2 : ... ;
- de son droit de faire prévenir un proche et son employeur ainsi que, s'{il} est de nationalité étrangère, les autorités consulaires de son pays ;
- de son droit de communiquer avec un tiers ;
- de son droit d'être examiné{e} par un médecin ;
- de son droit d'être assisté{e} par un avocat ;
- de son droit d'être assisté{e} par un interprète ;
- de son droit de consulter les documents mentionnés à l'article 63-4-1 ;
- de son droit de présenter des observations au magistrat qui se prononcera sur une éventuelle prolongation ;
- de son droit, lors des auditions, de faire des déclarations, de répondre aux questions qui lui sont posées ou de se taire.
Lui remettons le document énonçant ses droits, rédigé dans une langue qu'{il} comprend.
SUR L'EXERCICE DES DROITS :
QUESTION : Avez-vous compris la mesure dont vous faites l'objet et vos droits ?
RÉPONSE :
QUESTION : Souhaitez-vous faire prévenir un proche ? Si oui, lequel ?
RÉPONSE :
QUESTION : Souhaitez-vous faire prévenir votre employeur ?
RÉPONSE :
QUESTION : Souhaitez-vous communiquer avec un tiers ?
RÉPONSE :
QUESTION : Souhaitez-vous être examiné{e} par un médecin ?
RÉPONSE :
QUESTION : Souhaitez-vous être assisté{e} d'un avocat ? Si oui, lequel ?
RÉPONSE :
QUESTION : Souhaitez-vous l'assistance d'un interprète ?
RÉPONSE : ]],

    bloc_droits_victime = [[
SUR LES DROITS DE LA VICTIME :
Informons {civilite} {NOM}, en application de l'article 10-2 du code de procédure pénale, de son droit :
- d'obtenir la réparation de son préjudice ;
- de se constituer partie civile ;
- d'être assisté{e} d'un avocat ;
- d'être aidé{e} par un service d'aide aux victimes ;
- de saisir, le cas échéant, la commission d'indemnisation des victimes d'infractions ;
- d'être informé{e} sur les mesures de protection dont {il} peut bénéficier ;
- d'être accompagné{e} par la personne majeure de son choix ;
- de déclarer comme domicile l'adresse d'un tiers ou celle de {service}.]],

    bloc_fin = [[
QUESTION : Avez-vous autre chose à ajouter ?
RÉPONSE : ]],
}

Config.Types = {

    {
        key = 'audition_temoin', category = 'Auditions',
        label = 'Audition de témoin', title = 'Audition de témoin',
        objet = 'Audition de {civilite} {NOM} (témoin)',
        access = grade(APJ), cadre = 'preliminaire',
        visas = 'les articles {cadre_art} du code de procédure pénale',
        closing = 'persiste',
        body = [[
Constatons que se présente {dans_locaux} {civilite} {NOM} {prenom}, convoqué{e} en qualité de témoin, que {nous} entendons.
{bloc_identite_courte}
SUR SES LIENS AVEC LES PARTIES :
Je connais / ne connais pas {affaire}. Je ne suis ni parent{e}, ni allié{e}, ni au service des parties.
SUR LES FAITS :
QUESTION : Où vous trouviez-vous le {date_faits} ?
RÉPONSE :
QUESTION : Pouvez-vous nous relater précisément les faits dont vous avez été témoin à {lieu_faits} ?
RÉPONSE :
QUESTION : Combien de personnes étaient impliquées ? Pouvez-vous les décrire (sexe, âge, taille, corpulence, tenue, signes particuliers) ?
RÉPONSE :
QUESTION : Avez-vous remarqué un véhicule ? Si oui, lequel ?
RÉPONSE :
QUESTION : Seriez-vous en mesure de reconnaître le ou les auteurs ?
RÉPONSE :
QUESTION : D'autres personnes ont-elles assisté à la scène ?
RÉPONSE :
{bloc_fin}]],
    },
    {
        key = 'audition_victime', category = 'Auditions',
        label = 'Audition de victime', title = 'Audition de victime',
        objet = 'Audition de {civilite} {NOM} (victime)',
        access = grade(APJ), cadre = 'flagrance',
        visas = 'les articles {cadre_art} du code de procédure pénale',
        closing = 'persiste',
        body = [[
Constatons que se présente {dans_locaux} {civilite} {NOM} {prenom}, victime de faits de {infraction}, que {nous} entendons.
{bloc_droits_victime}
{bloc_identite_courte}
SUR LES FAITS :
QUESTION : Pouvez-vous nous relater les faits survenus le {date_faits} à {lieu_faits} ?
RÉPONSE :
QUESTION : Connaissez-vous le ou les auteurs ?
RÉPONSE :
QUESTION : Pouvez-vous décrire le ou les auteurs ?
RÉPONSE :
QUESTION : Avez-vous été blessé{e} ? Avez-vous consulté un médecin ? Une ITT a-t-elle été fixée ?
RÉPONSE :
QUESTION : Des objets vous ont-ils été dérobés ou dégradés ? Pouvez-vous en estimer la valeur ?
RÉPONSE :
QUESTION : Y a-t-il eu des témoins ?
RÉPONSE :
QUESTION : Craignez-vous pour votre sécurité ?
RÉPONSE :
QUESTION : Souhaitez-vous déposer plainte ?
RÉPONSE :
{bloc_fin}]],
    },
    {
        key = 'plainte', category = 'Auditions',
        label = 'Dépôt de plainte', title = 'Plainte',
        objet = 'Plainte de {civilite} {NOM} contre {affaire}',
        access = grade(APJA), cadre = 'flagrance',
        visas = 'les articles 15-3, 17 et {cadre_art} du code de procédure pénale',
        closing = 'persiste',
        body = [[
Se présente {dans_locaux} {civilite} {NOM} {prenom}, qui désire déposer plainte contre {affaire} pour des faits de {infraction}.
{bloc_droits_victime}
{bloc_identite_courte}
SUR LA PLAINTE :
Je dépose plainte contre {affaire} pour les faits suivants, survenus le {date_faits} à {lieu_faits} :
QUESTION : Pouvez-vous nous décrire précisément le déroulement des faits ?
RÉPONSE :
QUESTION : Pouvez-vous décrire le ou les auteurs ?
RÉPONSE :
QUESTION : Quel est votre préjudice (corporel, matériel, financier, moral) ?
RÉPONSE :
QUESTION : Disposez-vous de preuves (photos, messages, factures, certificat médical) ?
RÉPONSE :
QUESTION : Y a-t-il des témoins ? Si oui, pouvez-vous nous communiquer leurs coordonnées ?
RÉPONSE :
QUESTION : Existe-t-il une vidéoprotection à proximité ?
RÉPONSE :
QUESTION : Souhaitez-vous vous constituer partie civile ?
RÉPONSE :
{bloc_fin}
SUR LE RÉCÉPISSÉ :
Remettons à {civilite} {NOM} un récépissé de dépôt de plainte et une copie du présent procès-verbal.]],
    },
    {
        key = 'audition_libre', category = 'Auditions',
        label = 'Audition libre (suspect)', title = 'Audition de suspect libre',
        objet = 'Audition libre de {civilite} {NOM}',
        access = grade(APJ), cadre = 'preliminaire',
        visas = 'les articles 61-1 et {cadre_art} du code de procédure pénale',
        closing = 'persiste',
        body = [[
Constatons que se présente {dans_locaux} {civilite} {NOM} {prenom}, que {nous} entendons librement en qualité de suspect, {il} n'est pas placé{e} sous contrainte.
{bloc_droits_libre}
{bloc_identite}
SUR LES FAITS :
QUESTION : Le {date_faits}, à {lieu_faits}, il vous est reproché des faits de {infraction}. Que pouvez-vous nous dire ?
RÉPONSE :
QUESTION : Où vous trouviez-vous à ce moment-là ? Quelqu'un peut-il le confirmer ?
RÉPONSE :
QUESTION : Connaissez-vous la victime ?
RÉPONSE :
QUESTION : Reconnaissez-vous les faits ?
RÉPONSE :
QUESTION : Comment expliquez-vous votre comportement ?
RÉPONSE :
QUESTION : Regrettez-vous les faits ? Êtes-vous prêt{e} à indemniser la victime ?
RÉPONSE :
{bloc_fin}]],
    },
    {
        key = 'audition_mineur', category = 'Auditions',
        label = 'Audition de mineur', title = 'Audition de mineur',
        objet = 'Audition du mineur {NOM} {prenom}',
        access = grade(APJ), cadre = 'flagrance',
        visas = 'les articles {cadre_art}, 706-52 et 706-53 du code de procédure pénale',
        closing = 'persiste',
        body = [[
Constatons la présence {dans_locaux} du mineur {NOM} {prenom}, né{e} le {naissance}, accompagné{e} de ..., en qualité de représentant légal / tiers désigné.
Mentionnons que l'audition fait l'objet d'un enregistrement audiovisuel conformément à l'article 706-52 du code de procédure pénale. Le support est placé sous scellé n° ...
Informons le mineur, avec des mots adaptés à son âge, de l'objet de son audition et de son droit d'être accompagné{e}.
SUR SON IDENTITÉ :
Je m'appelle {NOM} {prenom}, j'ai ... ans. J'habite {adresse} avec ...
Je suis scolarisé{e} en classe de ... à ...
SUR LES FAITS :
QUESTION : Sais-tu pourquoi tu es ici aujourd'hui ?
RÉPONSE :
QUESTION : Peux-tu me raconter ce qui s'est passé le {date_faits} ?
RÉPONSE :
QUESTION : Qui était présent ?
RÉPONSE :
QUESTION : En as-tu parlé à quelqu'un ?
RÉPONSE :
QUESTION : Veux-tu ajouter quelque chose ?
RÉPONSE :
Mentionnons que l'audition a débuté à ... et s'est terminée à ...]],
    },
    {
        key = 'confrontation', category = 'Auditions',
        label = 'Confrontation', title = 'Confrontation',
        objet = 'Confrontation {NOM} / ...',
        access = grade(OPJ), cadre = 'preliminaire',
        visas = 'les articles {cadre_art} du code de procédure pénale',
        closing = 'persiste',
        body = [[
Faisons comparaître simultanément devant {nous} :
- {civilite} {NOM} {prenom}, né{e} le {naissance} ;
- ..., né(e) le ...
Rappelons à chacun les déclarations précédemment faites et les points de divergence, puis procédons à leur confrontation.
SUR LES DIVERGENCES :
QUESTION à {civilite} {NOM} : Maintenez-vous vos déclarations selon lesquelles ... ?
RÉPONSE :
QUESTION à ... : Qu'avez-vous à répondre ?
RÉPONSE :
QUESTION à {civilite} {NOM} :
RÉPONSE :
QUESTION à ... :
RÉPONSE :
SUR LA CLÔTURE DE LA CONFRONTATION :
Chacune des parties maintient / modifie ses déclarations.
Mentionnons que la confrontation s'est déroulée de ... à ...
Après lecture faite par chacun, les personnes confrontées persistent et signent avec {nous}.]],
    },
    {
        key = 'reconnaissance', category = 'Auditions',
        label = 'Reconnaissance (planche photo / tapissage)', title = 'Présentation aux fins de reconnaissance',
        objet = 'Reconnaissance par {civilite} {NOM}',
        access = grade(APJ), cadre = 'flagrance',
        visas = 'les articles {cadre_art} du code de procédure pénale',
        closing = 'persiste',
        body = [[
En présence de {civilite} {NOM} {prenom}, victime / témoin des faits de {infraction} du {date_faits}.
Lui présentons une planche photographique comportant ... clichés de personnes présentant des caractéristiques physiques similaires / un tapissage de ... personnes placées derrière une glace sans tain.
Précisons que l'auteur des faits peut ne pas figurer parmi les personnes présentées.
SUR LA RECONNAISSANCE :
QUESTION : Reconnaissez-vous une des personnes présentées ?
RÉPONSE :
QUESTION : Laquelle ? Sous quel numéro ?
RÉPONSE :
QUESTION : Quel est votre degré de certitude ?
RÉPONSE :
QUESTION : À quel titre la reconnaissez-vous ?
RÉPONSE :
Mentionnons que la personne figurant sous le numéro ... est ...
La planche photographique est annexée au présent procès-verbal.]],
    },

    {
        key = 'gav_notification', category = 'Garde à vue',
        label = 'Placement en GAV et notification des droits', title = 'Notification du placement en garde à vue et des droits',
        objet = 'Notification de GAV - {civilite} {NOM}',
        access = grade(OPJ), cadre = 'flagrance',
        visas = 'les articles 62-2, 63, 63-1 et suivants du code de procédure pénale',
        closing = 'persiste',
        body = [[
SUR LE PLACEMENT :
Décidons, à {heure}, du placement en garde à vue de {civilite} {NOM} {prenom}, né{e} le {naissance} à {lieu_naissance}, à compter de ..., heure de son interpellation / de sa présentation.
Mentionnons que cette mesure constitue l'unique moyen de parvenir à l'un des objectifs suivants (article 62-2) : permettre l'exécution des investigations / garantir sa présentation devant le procureur / empêcher la modification des preuves / empêcher les pressions sur les témoins ou victimes / empêcher la concertation / garantir la cessation de l'infraction.
SUR LA NOTIFICATION DES DROITS :
{bloc_droits_gav}
SUR L'AVIS MAGISTRAT :
Avisons ... , magistrat du parquet de permanence, du placement en garde à vue à ... (article 63).
SUR LES MESURES DE SÉCURITÉ :
Procédons / faisons procéder à une fouille de sécurité (article 63-6), laquelle permet la découverte de : ...
Les objets retirés sont inventoriés et déposés au coffre du service.]],
    },
    {
        key = 'gav_notification_differee', category = 'Garde à vue',
        label = 'Notification différée des droits (ivresse)', title = 'Notification différée des droits',
        objet = 'Notification différée des droits - {civilite} {NOM}',
        access = grade(OPJ), cadre = 'flagrance',
        visas = 'les articles 63 et 63-1 du code de procédure pénale',
        closing = 'persiste',
        body = [[
SUR LE CONSTAT D'ÉTAT :
Mentionnons que {civilite} {NOM} {prenom}, placé{e} en garde à vue à compter de ..., n'a pu se voir notifier immédiatement ses droits en raison de son état d'imprégnation alcoolique / de son état de santé ne lui permettant pas d'en comprendre la portée.
Constatons : haleine sentant fortement l'alcool, élocution pâteuse, yeux injectés, équilibre instable, propos incohérents.
Un médecin a été requis à ... afin de se prononcer sur la compatibilité de son état avec la mesure.
Avisons le magistrat du parquet à ... de la mesure et du report de la notification.
SUR LA NOTIFICATION :
À {heure}, constatons que {civilite} {NOM} a recouvré ses esprits et est en mesure de comprendre ses droits.
{bloc_droits_gav}]],
    },
    {
        key = 'gav_avis_proche', category = 'Garde à vue',
        label = 'Avis à proche / employeur / consulat', title = 'Avis à famille',
        objet = 'Avis à proche - GAV de {civilite} {NOM}',
        access = grade(APJ), cadre = 'flagrance', personSign = false,
        visas = "l'article 63-2 du code de procédure pénale",
        closing = 'dont',
        body = [[
Agissant à la demande de {civilite} {NOM} {prenom}, placé{e} en garde à vue depuis ...
SUR L'AVIS :
À ..., contactons par téléphone ..., en qualité de ..., au numéro ...
L'informons de la mesure de garde à vue dont fait l'objet {civilite} {NOM}, sans lui donner d'indication sur les faits.
Notre interlocuteur déclare : ...
SUR L'EMPLOYEUR :
À ..., contactons l'employeur ... au numéro ... / Mentionnons que {civilite} {NOM} n'a pas souhaité faire prévenir son employeur.
SUR LES AUTORITÉS CONSULAIRES :
Sans objet / À ..., avisons le consulat de ... par ...
Mentionnons que l'avis a été effectué dans le délai de trois heures à compter de la demande.
OU : Mentionnons que, sur instruction du magistrat, l'avis est différé pour le motif suivant : ...]],
    },
    {
        key = 'gav_medecin', category = 'Garde à vue',
        label = 'Examen médical en GAV', title = 'Réquisition et examen médical',
        objet = 'Examen médical - GAV de {civilite} {NOM}',
        access = grade(APJ), cadre = 'flagrance', personSign = false,
        visas = "l'article 63-3 du code de procédure pénale",
        closing = 'dont',
        body = [[
Agissant à la demande de {civilite} {NOM} {prenom}, placé{e} en garde à vue depuis ... / à l'initiative de l'officier de police judiciaire / à la demande d'un membre de sa famille.
SUR LA RÉQUISITION :
À ..., requérons le docteur ..., médecin de ..., aux fins d'examiner {civilite} {NOM}, de se prononcer sur l'aptitude au maintien en garde à vue et de procéder à toutes constatations utiles.
SUR L'EXAMEN :
À ..., le docteur ... procède à l'examen de {civilite} {NOM} hors de notre présence.
À l'issue, le médecin nous remet un certificat médical concluant à la compatibilité / l'incompatibilité de l'état de santé de l'intéressé{e} avec la mesure de garde à vue.
Traitement prescrit : ...
Le certificat médical est annexé à la procédure.]],
    },
    {
        key = 'gav_avocat', category = 'Garde à vue',
        label = 'Avis à avocat et entretien', title = 'Avis à avocat',
        objet = 'Avis avocat - GAV de {civilite} {NOM}',
        access = grade(APJ), cadre = 'flagrance', personSign = false,
        visas = 'les articles 63-3-1, 63-4 et 63-4-2 du code de procédure pénale',
        closing = 'dont',
        body = [[
Agissant à la demande de {civilite} {NOM} {prenom}, placé{e} en garde à vue depuis ..., qui a sollicité l'assistance de Maître ... / d'un avocat commis d'office.
SUR L'AVIS :
À ..., contactons Maître ..., avocat au barreau de ... / la permanence du barreau de ... au numéro ...
L'informons de la nature et de la date présumée de l'infraction de {infraction}.
SUR L'ENTRETIEN :
À ..., Maître ... se présente {dans_locaux}.
Lui permettons de consulter le procès-verbal de notification du placement en garde à vue, le certificat médical et les procès-verbaux d'audition de son client.
De ... à ..., Maître ... s'entretient avec {civilite} {NOM} dans des conditions garantissant la confidentialité, pour une durée de trente minutes.
SUR LE DÉLAI DE CARENCE :
Mentionnons que la première audition ne débute pas avant l'expiration d'un délai de deux heures suivant l'avis à l'avocat, sauf renonciation / autorisation du magistrat.]],
    },
    {
        key = 'gav_audition', category = 'Garde à vue',
        label = 'Audition en garde à vue', title = 'Audition de personne gardée à vue',
        objet = 'Audition de {civilite} {NOM} (GAV)',
        access = grade(APJ), cadre = 'flagrance',
        visas = 'les articles {cadre_art}, 63 et suivants du code de procédure pénale',
        closing = 'persiste',
        body = [[
Faisons extraire de la chambre de sûreté et comparaître devant {nous} {civilite} {NOM} {prenom}, placé{e} en garde à vue depuis ... pour des faits de {infraction}.
Lui rappelons son droit de faire des déclarations, de répondre aux questions qui lui sont posées ou de se taire.
Mentionnons la présence de Maître ..., avocat / que {civilite} {NOM} n'a pas souhaité être assisté{e} d'un avocat.
Audition n° ... débutant à {heure}.
{bloc_identite}
SUR LES FAITS :
QUESTION : Le {date_faits}, à {lieu_faits}, vous êtes soupçonné{e} d'avoir commis des faits de {infraction}. Qu'avez-vous à déclarer ?
RÉPONSE :
QUESTION : Que faisiez-vous à cet endroit ?
RÉPONSE :
QUESTION : Étiez-vous seul{e} ? Qui vous accompagnait ?
RÉPONSE :
QUESTION : Les éléments de l'enquête (témoignages, vidéoprotection, constatations) vous désignent. Qu'avez-vous à répondre ?
RÉPONSE :
QUESTION : Reconnaissez-vous les faits ?
RÉPONSE :
QUESTION : Consommez-vous de l'alcool ou des produits stupéfiants ?
RÉPONSE :
QUESTION : Acceptez-vous un prélèvement biologique aux fins d'inscription au FNAEG ?
RÉPONSE :
QUESTION : Maître, avez-vous des questions ou des observations ?
RÉPONSE :
{bloc_fin}
Mentionnons que l'audition s'est achevée à ...]],
    },
    {
        key = 'gav_prolongation', category = 'Garde à vue',
        label = 'Prolongation de garde à vue', title = 'Notification de prolongation de garde à vue',
        objet = 'Prolongation de GAV - {civilite} {NOM}',
        access = grade(OPJ), cadre = 'flagrance',
        visas = 'les articles 63 II et 63-1 du code de procédure pénale',
        closing = 'persiste',
        body = [[
SUR LA PRÉSENTATION :
Mentionnons que {civilite} {NOM} {prenom}, placé{e} en garde à vue depuis ..., a été présenté{e} à ..., magistrat du parquet, à ... / par visioconférence, et a pu présenter ses observations.
SUR L'AUTORISATION :
Vu l'autorisation écrite et motivée de prolongation délivrée à ... par ..., procureur de la République / substitut, pour une durée de vingt-quatre heures.
Motifs retenus : l'infraction est un crime ou un délit puni d'au moins un an d'emprisonnement et la prolongation est l'unique moyen de ...
SUR LA NOTIFICATION :
Notifions à {heure} à {civilite} {NOM} la prolongation de sa garde à vue jusqu'au ... à ...
Lui rappelons qu'{il} peut à nouveau demander à être examiné{e} par un médecin et à s'entretenir avec un avocat.
QUESTION : Souhaitez-vous être examiné{e} par un médecin ?
RÉPONSE :
QUESTION : Souhaitez-vous vous entretenir à nouveau avec un avocat ?
RÉPONSE : ]],
    },
    {
        key = 'gav_fin', category = 'Garde à vue',
        label = 'Fin de garde à vue', title = 'Fin de garde à vue',
        objet = 'Fin de GAV - {civilite} {NOM}',
        access = grade(OPJ), cadre = 'flagrance',
        visas = 'les articles 63-7, 63-8, 64 et 65 du code de procédure pénale',
        closing = 'persiste',
        body = [[
SUR LE DÉROULEMENT DE LA MESURE :
Mentionnons que {civilite} {NOM} {prenom} a été placé{e} en garde à vue du ... à ... jusqu'au ... à ..., soit une durée de ...
Auditions : n° 1 de ... à ... ; n° 2 de ... à ...
Repos : de ... à ... / Repas : à ... et à ... (proposés / acceptés / refusés).
Examen médical : à ... par le docteur ... / non sollicité.
Entretien avec l'avocat : à ... / non sollicité.
Avis à proche : à ... / non sollicité.
Fouille intégrale : non réalisée / réalisée à ... sur décision de l'OPJ (article 63-7).
SUR L'ISSUE DE LA MESURE :
Sur instruction de ..., magistrat du parquet, donnée à ..., il est mis fin à la garde à vue à {heure}.
{civilite} {NOM} est remis{e} en liberté / fait l'objet d'une convocation en justice / est conduit{e} devant le magistrat (déferrement).
SUR LA RESTITUTION DES OBJETS :
Restituons à {civilite} {NOM} les objets déposés lors de son placement, à l'exception de ceux placés sous scellés.
QUESTION : Récupérez-vous l'intégralité de vos effets personnels ?
RÉPONSE :
QUESTION : Avez-vous des observations sur le déroulement de votre garde à vue ?
RÉPONSE : ]],
    },

    {
        key = 'interpellation', category = 'Interpellation & flagrance',
        label = 'Interpellation', title = "Interpellation",
        objet = 'Interpellation de {civilite} {NOM}',
        access = grade(APJA), cadre = 'flagrance', personSign = false,
        visas = 'les articles {cadre_art} et 73 du code de procédure pénale',
        closing = 'dont',
        body = [[
SUR LA SAISINE :
{patrouille} sommes requis à ... par ... pour des faits de {infraction} en cours à {lieu_faits}.
Nous transportons sans délai sur les lieux, où nous arrivons à ...
SUR LES CONSTATATIONS :
Sur place, constatons : ...
Sommes abordés par ..., victime / témoin, qui nous désigne l'auteur présumé.
SUR L'INTERPELLATION :
À ..., procédons à l'interpellation de l'individu, qui tente de prendre la fuite / n'oppose aucune résistance / oppose une vive résistance.
Faisons usage de la force strictement nécessaire : ...
Vu l'article 803 du code de procédure pénale, le menottage est rendu nécessaire au regard du risque de fuite / de la dangerosité de l'individu.
SUR LA PALPATION :
Procédons à une palpation de sécurité, laquelle permet la découverte de : ...
SUR L'IDENTITÉ :
L'individu est identifié comme étant {civilite} {NOM} {prenom}, né{e} le {naissance} à {lieu_naissance}, demeurant {adresse}, sur présentation de ... / sur déclaration.
SUR LA CONDUITE :
Conduisons {civilite} {NOM} {dans_locaux}, où nous arrivons à ..., aux fins de présentation à l'officier de police judiciaire ..., qui décide de son placement en garde à vue à ...
État de santé apparent : ... / Blessures constatées : ...]],
    },
    {
        key = 'interpellation_audition', category = 'Interpellation & flagrance',
        label = 'Interpellation, GAV et audition (complet)', title = 'Interpellation, notification et audition',
        objet = 'Interpellation et audition de {civilite} {NOM}',
        access = grade(OPJ), cadre = 'flagrance',
        visas = 'les articles {cadre_art}, 62-2, 63, 63-1 et 73 du code de procédure pénale',
        closing = 'persiste',
        body = [[
SUR LA SAISINE :
{patrouille} sommes requis à ... par ... pour des faits de {infraction} à {lieu_faits}.
Nous transportons sans délai sur place. Constatons : ...
SUR L'INTERPELLATION :
À ..., procédons à l'interpellation de {civilite} {NOM} {prenom}, né{e} le {naissance} à {lieu_naissance}.
Procédons à une palpation de sécurité, laquelle se révèle : ...
Vu l'article 803 du code de procédure pénale, le menottage est rendu nécessaire en raison de : ...
Conduisons {civilite} {NOM} {dans_locaux}, où nous arrivons à ...
SUR LE PLACEMENT EN GARDE À VUE :
Plaçons {civilite} {NOM} en garde à vue à compter de ..., heure de son interpellation.
{bloc_droits_gav}
Avisons le magistrat du parquet de la mesure à ...
{bloc_identite}
SUR LES FAITS :
QUESTION : Vous avez été interpellé{e} le {date_faits} à {lieu_faits} pour des faits de {infraction}. Que s'est-il passé ?
RÉPONSE :
QUESTION : Reconnaissez-vous les faits qui vous sont reprochés ?
RÉPONSE :
QUESTION : Pourquoi avez-vous agi ainsi ?
RÉPONSE :
QUESTION : Étiez-vous sous l'emprise de l'alcool ou de produits stupéfiants ?
RÉPONSE :
QUESTION : Avez-vous été blessé{e} lors de votre interpellation ?
RÉPONSE :
{bloc_fin}
Mentionnons que l'audition a débuté à ... et s'est achevée à ...]],
    },
    {
        key = 'constatations', category = 'Interpellation & flagrance',
        label = 'Transport et constatations', title = 'Transport et constatations',
        objet = 'Constatations - {infraction}',
        access = grade(APJA), cadre = 'flagrance', personSign = false,
        visas = 'les articles {cadre_art} du code de procédure pénale',
        closing = 'dont',
        body = [[
SUR LA SAISINE :
Sommes avisés à ... par ... de faits de {infraction} commis à {lieu_faits}.
Nous transportons immédiatement sur les lieux, où nous arrivons à ..., accompagnés de ...
SUR LES LIEUX :
Il s'agit de ... (description des lieux : type, accès, éclairage, météo).
Constatons : ...
Mentionnons la mise en place d'un périmètre de sécurité et la préservation des traces et indices.
SUR LES VICTIMES :
Nom, état apparent, prise en charge par les secours (...) : ...
SUR LES TÉMOINS :
Relevons l'identité des témoins suivants : ...
SUR LES TRACES ET INDICES :
Découvrons : ... ; faisons procéder à leur relevé par {pts}.
SUR LA VIDÉOPROTECTION :
Constatons la présence de caméras à ... ; sollicitons l'extraction des enregistrements.
SUR LES CLICHÉS :
Réalisons ... clichés photographiques, joints en annexe au présent procès-verbal.
Avisons le magistrat du parquet à ...]],
    },
    {
        key = 'outrage_rebellion', category = 'Interpellation & flagrance',
        label = 'Outrage / rébellion', title = "Constatation d'outrage et de rébellion",
        objet = 'Outrage / rébellion - {civilite} {NOM}',
        access = grade(APJA), cadre = 'flagrance', personSign = false,
        visas = 'les articles {cadre_art} et 73 du code de procédure pénale, 433-5 et 433-6 du code pénal',
        closing = 'dont',
        body = [[
SUR LE CONTEXTE :
{patrouille} procédons le {date_faits} à {lieu_faits} à ... (contrôle, intervention).
SUR L'OUTRAGE :
{civilite} {NOM} {prenom} nous adresse, alors que nous sommes clairement identifiables comme dépositaires de l'autorité publique, les propos suivants : « ... »
Ces propos sont également entendus par : ...
SUR LA RÉBELLION :
Alors que nous procédons à son interpellation, {civilite} {NOM} oppose une résistance violente : ... (coups, se débat, refuse de se laisser menotter).
Faisons usage de la force strictement nécessaire et proportionnée : ...
SUR LES BLESSURES :
Le {blesse} ... est blessé : ... ; il est examiné par ... ; une ITT de ... jours est fixée.
{civilite} {NOM} présente : ...
SUR LA SUITE :
Conduisons {civilite} {NOM} {dans_locaux} et le / la présentons à l'officier de police judiciaire à ...
Les fonctionnaires / militaires victimes déclarent déposer plainte.]],
    },
    {
        key = 'refus_obtemperer', category = 'Interpellation & flagrance',
        label = "Refus d'obtempérer", title = "Refus d'obtempérer",
        objet = "Refus d'obtempérer - {vehicule}",
        access = grade(APJA), cadre = 'flagrance', personSign = false,
        visas = "les articles {cadre_art} du code de procédure pénale et L233-1 du code de la route",
        closing = 'dont',
        body = [[
SUR LES FAITS :
{patrouille} le {date_faits} à ..., à {lieu_faits}, remarquons le véhicule {vehicule} qui ... (infraction constatée).
Décidons de procéder à son contrôle. Faisons usage des avertisseurs sonores et lumineux et intimons au conducteur l'ordre de s'arrêter par ... (geste, haut-parleur).
Le conducteur refuse d'obtempérer et accélère en direction de ...
SUR LA MISE EN DANGER :
Mentionnons que le conducteur : franchit ... feux rouges, circule à contresens, à une vitesse estimée de ... km/h, expose les usagers et les fonctionnaires / militaires à un risque de mort ou de blessures (L233-1-1).
SUR L'ISSUE :
Le véhicule est perdu de vue à ... / s'immobilise à ... ; le conducteur est interpellé : {civilite} {NOM} {prenom}, né{e} le {naissance}.
Diffusons le signalement du véhicule sur les ondes à ...
Consultation du SIV : le véhicule est immatriculé au nom de ... ; il est / n'est pas signalé volé.]],
    },
    {
        key = 'usage_arme', category = 'Interpellation & flagrance',
        label = "Compte rendu d'usage de l'arme / de la force", title = "Compte rendu d'usage de l'arme",
        objet = "Usage de l'arme - {lieu_faits}",
        access = grade(APJA), cadre = 'flagrance', personSign = false,
        visas = "l'article L435-1 du code de la sécurité intérieure et l'article 122-5 du code pénal",
        closing = 'dont',
        body = [[
SUR LE CONTEXTE :
Le {date_faits} à ..., à {lieu_faits}, lors de ..., sommes confrontés à la situation suivante : ...
SUR LA MENACE :
Décrivons la menace réelle, actuelle et imminente : ... (individu armé, véhicule fonçant sur les agents, etc.).
Sommations effectuées : « ... » / impossibles en raison de l'urgence.
SUR L'USAGE DE L'ARME :
Arme utilisée : ... (arme de service, LBD, pistolet à impulsion électrique), numéro ...
Nombre de tirs / de cartouches : ... ; distance approximative : ... ; direction : ...
Motif (L435-1 1° à 5°) : ...
SUR LES CONSÉQUENCES :
Personne(s) atteinte(s) : ... ; secours appelés à ... ; prise en charge par ...
Dégâts matériels : ...
SUR LES MESURES PRISES :
Préservation des lieux, recherche des étuis, avis à la hiérarchie à ..., avis à l'inspection générale (IGPN / IGGN) à ..., avis au magistrat du parquet à ...
L'arme est remise à ... pour examen.]],
    },

    {
        key = 'perquisition', category = "Actes d'enquête",
        label = 'Perquisition', title = 'Perquisition',
        objet = 'Perquisition au domicile de {civilite} {NOM}',
        access = grade(OPJ), cadre = 'flagrance',
        visas = 'les articles 56, 57, 59 et {cadre_art} du code de procédure pénale',
        closing = 'persiste',
        body = [[
SUR LE CADRE :
Enquête de flagrance : perquisition réalisée sans l'assentiment de l'intéressé{e}.
OU Enquête préliminaire : {civilite} {NOM} donne son assentiment exprès par la déclaration manuscrite suivante : « ... » / Vu l'autorisation du juge des libertés et de la détention en date du ...
SUR LE TRANSPORT :
Nous transportons, accompagnés de ..., au domicile de {civilite} {NOM} {prenom}, sis {adresse}, où nous arrivons à ... (entre 6 heures et 21 heures).
SUR LA PERQUISITION :
En présence constante de {civilite} {NOM} / de son représentant ... / de deux témoins requis, ... et ..., n'étant pas sous notre autorité, procédons à la perquisition des lieux.
Description des lieux : ...
Pièce par pièce, constatons et découvrons :
- dans ... : ...
- dans ... : ...
SUR LES SAISIES :
Saisissons les objets suivants, utiles à la manifestation de la vérité, que plaçons sous scellés :
Scellé n° 1 : ...
Scellé n° 2 : ...
Scellé n° 3 : ...
Représentons les objets saisis à {civilite} {NOM} aux fins de reconnaissance ; {il} déclare : ...
SUR LA FIN DES OPÉRATIONS :
Mettons fin à nos opérations à ... Aucun dégât n'est occasionné / Constatons les dégâts suivants : ...
Les lieux sont laissés sous la garde de ...]],
    },
    {
        key = 'saisie_scelles', category = "Actes d'enquête",
        label = 'Saisie et placement sous scellés', title = 'Saisie et placement sous scellés',
        objet = 'Saisie - {affaire}',
        access = grade(APJ), cadre = 'flagrance',
        visas = 'les articles 54, 56 et {cadre_art} du code de procédure pénale',
        closing = 'persiste',
        body = [[
En présence de {civilite} {NOM} {prenom}, détenteur / propriétaire des objets.
SUR LA SAISIE :
Saisissons les objets suivants, susceptibles de servir à la manifestation de la vérité :
Scellé n° 1 : ... (description, marque, numéro de série, quantité, poids)
Scellé n° 2 : ...
Scellé n° 3 : ...
SUR LES SCELLÉS :
Plaçons chaque objet sous scellé, fermé au moyen d'une étiquette portant nos signatures et celle de {civilite} {NOM}.
Les scellés sont déposés au service / au greffe du tribunal judiciaire de ...
SUR LES STUPÉFIANTS (le cas échéant) :
Procédons à la pesée et au test de dépistage (narcotest) du produit : résultat positif au ..., poids brut ... grammes.
SUR LES NUMÉRAIRES (le cas échéant) :
Comptons la somme de ... euros, composée de ... billets de ... euros.
QUESTION : Reconnaissez-vous ces objets ? D'où proviennent-ils ?
RÉPONSE : ]],
    },
    {
        key = 'fouille_vehicule', category = "Actes d'enquête",
        label = 'Visite de véhicule', title = 'Visite de véhicule',
        objet = 'Visite du véhicule {vehicule}',
        access = grade(APJ), cadre = 'flagrance',
        visas = 'les articles 78-2-2, 78-2-3 et 78-2-4 du code de procédure pénale',
        closing = 'persiste',
        body = [[
SUR LE FONDEMENT :
Agissant sur réquisitions écrites du procureur de la République en date du ... (article 78-2-2) / en raison de raisons plausibles de soupçonner la commission d'une infraction (article 78-2-3) / pour prévenir une atteinte grave à la sécurité des personnes et des biens (article 78-2-4).
SUR LE VÉHICULE :
Le {date_faits} à ..., à {lieu_faits}, procédons à l'immobilisation du véhicule {vehicule}, conduit par {civilite} {NOM} {prenom}, né{e} le {naissance}.
SUR LA VISITE :
En présence du conducteur / d'un témoin requis, ..., procédons à la visite du véhicule (habitacle, coffre, boîte à gants, compartiments).
Mentionnons que la visite dure ... minutes et que l'immobilisation n'excède pas le temps strictement nécessaire.
Découvrons : ... / La visite se révèle négative.
SUR LA SUITE :
Saisissons : ... / Laissons le conducteur reprendre sa route à ...
QUESTION : Avez-vous des observations ?
RÉPONSE : ]],
    },
    {
        key = 'controle_identite', category = "Actes d'enquête",
        label = "Contrôle d'identité", title = "Contrôle d'identité",
        objet = "Contrôle d'identité - {civilite} {NOM}",
        access = grade(APJA), cadre = 'administratif', personSign = false,
        visas = "l'article 78-2 du code de procédure pénale",
        cadreLine = false,
        closing = 'dont',
        body = [[
SUR LE FONDEMENT :
{patrouille} le {date_faits} à ..., à {lieu_faits}, procédons au contrôle de l'identité de la personne ci-après désignée, au motif :
- qu'il existe une ou plusieurs raisons plausibles de soupçonner qu'elle a commis ou tenté de commettre une infraction / se prépare à commettre un crime ou un délit / est susceptible de fournir des renseignements (alinéa 1) ;
- OU sur réquisitions écrites du procureur de la République (alinéa 7) ;
- OU pour prévenir une atteinte à l'ordre public (alinéa 8).
Précisions : ...
SUR L'IDENTITÉ :
La personne justifie de son identité par la présentation de ... n° ..., délivré(e) le ... par ...
Il s'agit de {civilite} {NOM} {prenom}, né{e} le {naissance} à {lieu_naissance}, demeurant {adresse}.
SUR LES VÉRIFICATIONS :
Consultation du FPR / TAJ / SIV à ... : néant / signalé{e} pour ...
SUR LA SUITE :
Laissons {civilite} {NOM} libre de poursuivre son chemin à ... / Conduisons {civilite} {NOM} {dans_locaux} aux fins de vérification d'identité.]],
    },
    {
        key = 'verification_identite', category = "Actes d'enquête",
        label = "Vérification d'identité (4 h)", title = "Vérification d'identité",
        objet = "Vérification d'identité - {civilite} {NOM}",
        access = grade(OPJ), cadre = 'administratif',
        visas = "l'article 78-3 du code de procédure pénale",
        cadreLine = false,
        closing = 'persiste',
        body = [[
SUR LE MOTIF :
Le {date_faits} à ..., à {lieu_faits}, la personne contrôlée refuse / se trouve dans l'impossibilité de justifier de son identité.
Est conduite {dans_locaux} où elle est présentée à {nous}, officier de police judiciaire, à ...
SUR LES DROITS :
L'informons qu'elle peut être retenue le temps strictement nécessaire à l'établissement de son identité, sans pouvoir excéder quatre heures à compter du contrôle, et de son droit de faire aviser le procureur de la République et de prévenir à tout moment sa famille ou toute personne de son choix.
QUESTION : Souhaitez-vous faire aviser le procureur de la République ?
RÉPONSE :
QUESTION : Souhaitez-vous faire prévenir un proche ?
RÉPONSE :
SUR LES VÉRIFICATIONS :
Diligences effectuées : ... (consultation des fichiers, contact avec un proche, présentation d'un document par un tiers).
Relevé d'empreintes / photographie : non réalisé / réalisé sur autorisation du procureur ou du juge d'instruction.
SUR L'IDENTITÉ ÉTABLIE :
L'identité est établie à ... : {civilite} {NOM} {prenom}, né{e} le {naissance} à {lieu_naissance}, demeurant {adresse}.
SUR LA FIN DE LA RÉTENTION :
Il est mis fin à la rétention à ..., soit une durée de ... depuis le contrôle.
{civilite} {NOM} est laissé{e} libre / placé{e} en garde à vue pour ...]],
    },
    {
        key = 'requisition', category = "Actes d'enquête",
        label = 'Réquisition judiciaire', title = 'Réquisition judiciaire',
        objet = 'Réquisition à ...',
        access = grade(OPJ), cadre = 'flagrance', personSign = false,
        visas = 'les articles 60, 60-1, 77-1 et 77-1-1 du code de procédure pénale',
        closing = 'dont',
        body = [[
SUR L'AUTORISATION (enquête préliminaire) :
Vu l'autorisation du procureur de la République délivrée le ... à ... / Sans objet (flagrance).
SUR LA RÉQUISITION :
À ..., requérons :
- ..., société / organisme ..., demeurant ...
aux fins de :
- nous remettre les informations suivantes : ... (factures détaillées, identification d'un abonné, relevés bancaires, enregistrements de vidéoprotection du {date_faits} entre ... et ... à {lieu_faits}) ;
- OU procéder aux constatations ou examens techniques ou scientifiques suivants : ... (personne qualifiée, expert, médecin, serrurier, interprète).
La personne requise est avisée qu'elle doit prêter serment par écrit d'apporter son concours à la justice en son honneur et en sa conscience (hors experts inscrits).
Réponse attendue sous ... jours, par ... (courriel, plateforme PNIJ, remise en main propre).
SUR LA RÉPONSE :
Le ..., réceptionnons la réponse de ..., que joignons à la procédure : ...]],
    },
    {
        key = 'recherches_fichiers', category = "Actes d'enquête",
        label = 'Consultation des fichiers', title = 'Recherches et consultation des fichiers',
        objet = 'Recherches - {civilite} {NOM}',
        access = grade(APJ), cadre = 'flagrance', personSign = false,
        visas = 'les articles {cadre_art} et 230-6 et suivants du code de procédure pénale',
        closing = 'dont',
        body = [[
Aux fins d'identifier et de vérifier la situation de {civilite} {NOM} {prenom}, né{e} le {naissance} à {lieu_naissance}, procédons à la consultation des fichiers suivants :
SUR LE FICHIER DES PERSONNES RECHERCHÉES :
FPR : néant / fiche ... inscrite par ... le ... pour ...
SUR LE TRAITEMENT D'ANTÉCÉDENTS JUDICIAIRES :
TAJ : néant / connu{e} pour : ...
SUR LE SYSTÈME D'IMMATRICULATION DES VÉHICULES :
SIV ({vehicule}) : titulaire ... ; assurance ... ; contrôle technique ... ; signalement : néant / volé.
SUR LE SYSTÈME NATIONAL DES PERMIS DE CONDUIRE :
SNPC : permis n° ... catégories ... ; solde de points : ... ; validité : valide / suspendu / annulé / invalidé.
SUR LES AUTRES FICHIERS :
FOVeS (objets et véhicules signalés) : ...
FIJAIS : ...
AGRIPPA (armes) : ...
Fichier des personnes détentrices d'armes / fichier des étrangers (AGDREF) : ...
Les résultats des consultations sont annexés au présent procès-verbal.]],
    },
    {
        key = 'avis_magistrat', category = "Actes d'enquête",
        label = 'Compte rendu au magistrat', title = 'Compte rendu au magistrat',
        objet = 'Compte rendu au magistrat - {affaire}',
        access = grade(OPJ), cadre = 'flagrance', personSign = false,
        visas = 'les articles 19, 54 et {cadre_art} du code de procédure pénale',
        closing = 'dont',
        body = [[
SUR LE COMPTE RENDU :
À ..., rendons compte par téléphone à ..., substitut / procureur de la République près le tribunal judiciaire de ..., des faits suivants : ...
Personne(s) mise(s) en cause : {civilite} {NOM} {prenom}, né{e} le {naissance}, placé{e} en garde à vue depuis ...
Victime(s) : ...
Éléments recueillis : ...
SUR LES INSTRUCTIONS :
Le magistrat nous donne les instructions suivantes :
- poursuivre l'enquête et procéder à : ...
- mettre fin à la garde à vue et remettre l'intéressé{e} en liberté ;
- délivrer une convocation par officier de police judiciaire devant le tribunal correctionnel le ... à ... ;
- conduire l'intéressé{e} devant lui / elle (déferrement) le ... à ... ;
- classement sans suite / avertissement pénal probatoire / composition pénale / amende forfaitaire délictuelle.
Référence parquet : ...]],
    },
    {
        key = 'restitution', category = "Actes d'enquête",
        label = "Restitution d'objets", title = "Restitution d'objets",
        objet = "Restitution d'objets à {civilite} {NOM}",
        access = grade(APJ), cadre = 'flagrance',
        visas = 'les articles 41-4, 56 et 99 du code de procédure pénale',
        closing = 'persiste',
        body = [[
Vu les instructions de ..., magistrat du parquet, en date du ... autorisant la restitution.
SUR LA RESTITUTION :
En présence de {civilite} {NOM} {prenom}, né{e} le {naissance}, demeurant {adresse}, justifiant de sa qualité de propriétaire par ...
Procédons à la restitution des objets suivants :
- ... (scellé n° ...)
- ...
SUR L'ÉTAT DES OBJETS :
{civilite} {NOM} reconnaît ses biens et déclare les récupérer en l'état / formule les réserves suivantes : ...
QUESTION : Reconnaissez-vous ces objets comme étant les vôtres ?
RÉPONSE :
QUESTION : Maintenez-vous votre plainte ?
RÉPONSE : ]],
    },
    {
        key = 'mention', category = "Actes d'enquête",
        label = 'Mention / renseignement', title = 'Procès-verbal de renseignement',
        objet = 'Mention - {affaire}',
        access = grade(APJA), cadre = 'preliminaire', personSign = false,
        visas = false,
        closing = 'dont',
        body = [[
Mentionnons que : ...
SUR LES RENSEIGNEMENTS RECUEILLIS :
Source : ... (appel téléphonique, déclaration spontanée, recoupement).
Teneur : ...
SUR LES SUITES :
...]],
    },

    {
        key = 'alcool_route', category = 'Circulation routière',
        label = 'Conduite sous alcool (dépistage + éthylomètre)', title = "Conduite sous l'empire d'un état alcoolique",
        objet = 'Alcool au volant - {civilite} {NOM}',
        access = grade(APJA), cadre = 'flagrance',
        visas = 'les articles L234-1 à L234-9 et L224-1 du code de la route et {cadre_art} du code de procédure pénale',
        closing = 'persiste',
        body = [[
SUR LE CONTRÔLE :
{patrouille} le {date_faits} à ..., à {lieu_faits}, procédons au contrôle du véhicule {vehicule}, conduit par {civilite} {NOM} {prenom}, né{e} le {naissance}, titulaire du permis de conduire n° ...
Motif du contrôle : infraction constatée (...) / accident / contrôle préventif sur réquisitions du procureur.
SUR LES SIGNES D'IMPRÉGNATION :
Constatons : haleine sentant l'alcool, yeux brillants, élocution pâteuse, démarche hésitante, comportement ...
{civilite} {NOM} déclare avoir consommé : ...
SUR LE DÉPISTAGE :
À ..., soumettons {civilite} {NOM} à un dépistage de l'imprégnation alcoolique par l'air expiré au moyen d'un éthylotest électronique / chimique, lequel se révèle positif.
OU : {civilite} {NOM} refuse de se soumettre au dépistage (L234-8).
SUR LA VÉRIFICATION PAR ÉTHYLOMÈTRE :
À ..., procédons à la vérification au moyen de l'éthylomètre de marque ..., n° de série ..., vérifié le ... (vérification périodique en cours de validité).
Premier souffle à ... : ... mg/L d'air expiré.
Informons {civilite} {NOM} de son droit de solliciter un second contrôle : {il} le demande / n'en fait pas la demande.
Second souffle à ... : ... mg/L d'air expiré.
Retenons le taux le plus faible, soit ... mg/L d'air expiré (seuil délictuel : 0,40 mg/L ; contraventionnel : 0,25 mg/L, 0,10 mg/L en permis probatoire).
Les tickets de l'éthylomètre sont annexés au présent procès-verbal.
SUR LES MESURES ADMINISTRATIVES :
Procédons à la rétention du permis de conduire à titre conservatoire à ... (L224-1) et remettons un avis de rétention.
Le véhicule est immobilisé / confié à ..., conducteur apte / placé en fourrière.
Avisons la préfecture aux fins de suspension administrative.
SUR LES DÉCLARATIONS :
QUESTION : Reconnaissez-vous avoir conduit après avoir consommé de l'alcool ?
RÉPONSE :
QUESTION : Quelle quantité avez-vous bu, où et quand ?
RÉPONSE : ]],
    },
    {
        key = 'stupefiants_route', category = 'Circulation routière',
        label = 'Conduite après usage de stupéfiants', title = 'Conduite après usage de stupéfiants',
        objet = 'Stupéfiants au volant - {civilite} {NOM}',
        access = grade(APJA), cadre = 'flagrance',
        visas = 'les articles L235-1 à L235-5 et L224-1 du code de la route et {cadre_art} du code de procédure pénale',
        closing = 'persiste',
        body = [[
SUR LE CONTRÔLE :
{patrouille} le {date_faits} à ..., à {lieu_faits}, procédons au contrôle du véhicule {vehicule}, conduit par {civilite} {NOM} {prenom}, né{e} le {naissance}.
Motif : ...
SUR LE DÉPISTAGE :
À ..., procédons à un dépistage salivaire au moyen du kit de marque ..., lot n° ..., date de péremption ...
Résultat : positif au(x) : cannabis (THC) / cocaïne / opiacés / amphétamines / métamphétamines-MDMA.
OU : {civilite} {NOM} refuse de se soumettre aux épreuves de dépistage (L235-3).
SUR LA VÉRIFICATION :
À ..., procédons à un prélèvement salivaire de confirmation, placé sous scellé n° ... et adressé au laboratoire ...
Informons {civilite} {NOM} de son droit de demander un prélèvement sanguin aux fins d'expertise de contrôle : {il} le demande / y renonce.
OU : Requérons le docteur ... aux fins de prélèvement sanguin à ... (scellé n° ...).
SUR LES MESURES ADMINISTRATIVES :
Rétention du permis de conduire à ... ; véhicule : ...
SUR LES DÉCLARATIONS :
QUESTION : Avez-vous consommé des produits stupéfiants ? Lesquels, quand ?
RÉPONSE :
QUESTION : Avez-vous des produits sur vous ou dans le véhicule ?
RÉPONSE : ]],
    },
    {
        key = 'grand_exces_vitesse', category = 'Circulation routière',
        label = 'Grand excès de vitesse / rétention du permis', title = 'Excès de vitesse et rétention du permis',
        objet = 'Excès de vitesse - {vehicule}',
        access = grade(APJA), cadre = 'flagrance',
        visas = 'les articles L224-1, L413-1, R413-14 et R413-14-1 du code de la route',
        cadreLine = false,
        closing = 'persiste',
        body = [[
SUR LA CONSTATATION :
{patrouille} le {date_faits} à ..., à {lieu_faits}, voie limitée à ... km/h, contrôlons au moyen du cinémomètre de marque ..., n° ..., vérifié le ..., le véhicule {vehicule} circulant à la vitesse de ... km/h.
Vitesse retenue après déduction de la marge technique : ... km/h, soit un dépassement de ... km/h.
SUR L'INTERCEPTION :
Interceptons le véhicule à ... Le conducteur est identifié : {civilite} {NOM} {prenom}, né{e} le {naissance}, permis n° ...
SUR LA QUALIFICATION :
Excès de vitesse égal ou supérieur à 40 km/h : rétention du permis / 50 km/h : contravention de 5e classe / récidive de 50 km/h : délit (L413-1).
SUR LES MESURES :
Procédons à la rétention du permis de conduire à ... et remettons l'avis de rétention.
Le véhicule est confié à ... / immobilisé / placé en fourrière (grand excès, L325-1-2).
Dressons avis de contravention n° ...
QUESTION : Reconnaissez-vous l'infraction ?
RÉPONSE :
QUESTION : Pourquoi rouliez-vous à cette vitesse ?
RÉPONSE : ]],
    },
    {
        key = 'defaut_permis_assurance', category = 'Circulation routière',
        label = "Défaut de permis / d'assurance", title = "Conduite sans permis ou sans assurance",
        objet = 'Défaut de permis / assurance - {civilite} {NOM}',
        access = grade(APJA), cadre = 'flagrance',
        visas = 'les articles L221-2, L324-2 et L325-1-2 du code de la route et 495-17 du code de procédure pénale',
        closing = 'persiste',
        body = [[
SUR LE CONTRÔLE :
{patrouille} le {date_faits} à ..., à {lieu_faits}, contrôlons le véhicule {vehicule}, conduit par {civilite} {NOM} {prenom}, né{e} le {naissance}.
SUR LE PERMIS DE CONDUIRE :
{civilite} {NOM} ne peut présenter de permis de conduire. La consultation du SNPC révèle : jamais titulaire / permis suspendu depuis le ... / annulé / invalidé pour solde de points nul.
SUR L'ASSURANCE :
Aucune attestation d'assurance n'est présentée. La consultation du fichier des véhicules assurés révèle : véhicule non assuré depuis le ...
SUR LA SUITE :
Les conditions de l'amende forfaitaire délictuelle étant réunies, dressons AFD n° ... pour ... (montant : ... euros).
OU : Rendons compte au magistrat, qui ordonne : ...
Le véhicule est immobilisé et placé en fourrière à ... (L325-1-2).
QUESTION : Reconnaissez-vous les faits ?
RÉPONSE :
QUESTION : Pourquoi conduisiez-vous sans permis / sans assurance ?
RÉPONSE :
QUESTION : À qui appartient le véhicule ?
RÉPONSE : ]],
    },
    {
        key = 'accident', category = 'Circulation routière',
        label = 'Accident de la circulation', title = 'Constatations d’accident de la circulation',
        objet = 'Accident de la circulation - {lieu_faits}',
        access = grade(APJA), cadre = 'flagrance', personSign = false,
        visas = 'les articles {cadre_art} du code de procédure pénale',
        closing = 'dont',
        body = [[
SUR LA SAISINE :
Sommes avisés à ... par ... d'un accident de la circulation survenu à {lieu_faits} le {date_faits}.
Nous transportons sur les lieux, où nous arrivons à ... Les secours (SAMU / pompiers) sont présents / sont requis.
SUR LES LIEUX :
Type de voie : ... ; limitation : ... km/h ; revêtement : sec / mouillé ; éclairage : ... ; météo : ... ; signalisation : ...
SUR LES VÉHICULES :
Véhicule A : {vehicule}, conduit par {civilite} {NOM} {prenom}, né{e} le {naissance} ; dégâts : ... ; position : ...
Véhicule B : ..., conduit par ... ; dégâts : ... ; position : ...
SUR LES VICTIMES :
Blessé(s) : ... ; transporté(s) à ... par ... ; gravité : léger / hospitalisé plus de 24 h / décédé.
SUR LES DÉPISTAGES :
Conducteur A : alcool ... / stupéfiants ... ; conducteur B : alcool ... / stupéfiants ...
SUR LES TÉMOINS :
...
SUR LES CONSTATATIONS :
Traces de freinage : ... mètres ; point de choc : ... ; débris : ...
Réalisons un croquis et ... clichés photographiques, annexés.
SUR LES PREMIERS ÉLÉMENTS :
Il ressort des premières constatations que : ...
Délit de fuite : non / oui, véhicule en fuite : ...]],
    },
    {
        key = 'fourriere', category = 'Circulation routière',
        label = 'Immobilisation / mise en fourrière', title = 'Immobilisation et mise en fourrière',
        objet = 'Mise en fourrière - {vehicule}',
        access = grade(APJA), cadre = 'administratif',
        visas = 'les articles L325-1 à L325-3 et R325-1 et suivants du code de la route',
        cadreLine = false,
        closing = 'persiste',
        body = [[
SUR LE VÉHICULE :
Le {date_faits} à ..., à {lieu_faits}, constatons la présence du véhicule {vehicule}.
Titulaire du certificat d'immatriculation (SIV) : ...
SUR LE MOTIF :
Stationnement gênant / dangereux / abusif (plus de 7 jours) / défaut d'assurance / défaut de permis / grand excès de vitesse / alcoolémie délictuelle / véhicule volé retrouvé / immobilisation pour ...
SUR L'ÉTAT DU VÉHICULE :
Dégâts apparents : ... ; objets visibles : ... ; kilométrage : ... ; clés : remises / absentes.
SUR LA MISE EN FOURRIÈRE :
Prescrivons la mise en fourrière du véhicule à ... ; enlèvement par la société ... à ...
Fourrière de destination : ... ; catégorie : ...
Remettons au conducteur / adressons au titulaire la notification de mise en fourrière.
En présence de {civilite} {NOM} {prenom}, conducteur :
QUESTION : Avez-vous des observations sur l'état du véhicule ?
RÉPONSE : ]],
    },

    {
        key = 'ipm', category = 'Personnes',
        label = 'Ivresse publique manifeste', title = 'Ivresse publique et manifeste',
        objet = 'IPM - {civilite} {NOM}',
        access = grade(APJA), cadre = 'administratif', personSign = false,
        visas = "les articles L3341-1 et R3353-1 du code de la santé publique",
        cadreLine = false,
        closing = 'dont',
        body = [[
SUR LA CONSTATATION :
{patrouille} le {date_faits} à ..., à {lieu_faits}, constatons la présence d'un individu en état d'ivresse manifeste sur la voie publique : titube, tient des propos incohérents, haleine sentant fortement l'alcool, ...
L'individu est identifié comme étant {civilite} {NOM} {prenom}, né{e} le {naissance}.
SUR LA PRISE EN CHARGE :
Conduisons {civilite} {NOM} au centre hospitalier de ... où le docteur ... l'examine à ... et délivre un certificat de non-admission / constate la nécessité d'une hospitalisation.
SUR LA CHAMBRE DE SÛRETÉ :
Plaçons {civilite} {NOM} en chambre de sûreté à ..., jusqu'à ce qu'{il} ait recouvré la raison.
Surveillance effectuée à ... / ... / ...
À ..., constatons qu'{il} a recouvré la raison ; {il} est remis{e} en liberté / remis{e} à ...
Durée de rétention : ...
SUR LA CONTRAVENTION :
Dressons avis de contravention n° ... pour ivresse publique et manifeste (contravention de 2e classe).]],
    },
    {
        key = 'stupefiants_afd', category = 'Personnes',
        label = 'Usage de stupéfiants (AFD)', title = 'Usage de stupéfiants - amende forfaitaire délictuelle',
        objet = 'Usage de stupéfiants - {civilite} {NOM}',
        access = grade(APJA), cadre = 'flagrance',
        visas = "les articles L3421-1 du code de la santé publique et 495-17 à 495-25 du code de procédure pénale",
        closing = 'persiste',
        body = [[
SUR LA CONSTATATION :
{patrouille} le {date_faits} à ..., à {lieu_faits}, constatons que {civilite} {NOM} {prenom}, né{e} le {naissance}, est en possession de / fait usage de ...
Palpation de sécurité : découverte de ...
SUR LE PRODUIT :
Nature : résine de cannabis / herbe de cannabis / cocaïne ; poids brut : ... grammes ; narcotest positif.
Saisissons le produit, placé sous scellé n° ... pour destruction.
SUR LES CONDITIONS DE L'AFD :
Mentionnons que {civilite} {NOM} est majeur{e}, reconnaît les faits, que la quantité est compatible avec un usage personnel, et qu'aucune autre infraction n'est constatée.
SUR L'AMENDE :
Dressons l'amende forfaitaire délictuelle n° ... d'un montant de 200 euros (150 euros minorée, 450 euros majorée).
Remettons à {civilite} {NOM} l'avis d'infraction ainsi que les coordonnées des structures de prévention et de soins.
QUESTION : Reconnaissez-vous l'usage de produits stupéfiants ?
RÉPONSE :
QUESTION : Où vous êtes-vous procuré ce produit et à quel prix ?
RÉPONSE :
QUESTION : Depuis quand consommez-vous ?
RÉPONSE : ]],
    },
    {
        key = 'deces', category = 'Personnes',
        label = 'Découverte de cadavre', title = 'Découverte de cadavre',
        objet = 'Découverte de cadavre - {lieu_faits}',
        access = grade(OPJ), cadre = 'mort', personSign = false,
        visas = "l'article 74 du code de procédure pénale",
        closing = 'dont',
        body = [[
SUR LA SAISINE :
Sommes avisés à ... par ... de la découverte d'un corps à {lieu_faits}.
Nous transportons sur les lieux, où nous arrivons à ...
Avisons ..., magistrat du parquet, à ..., qui se transporte / ne se transporte pas et ordonne : ...
SUR LES LIEUX :
Description : ... ; accès : ... ; porte fermée à clé / ouverte ; traces d'effraction : ...
Mise en place d'un périmètre de sécurité et du registre des entrées.
SUR LE CORPS :
Position : ... ; vêtements : ... ; lividités : ... ; rigidité : ... ; blessures apparentes : ... ; objets à proximité : ...
Le docteur ... constate le décès à ... et délivre un certificat de décès avec obstacle / sans obstacle médico-légal.
SUR L'IDENTIFICATION :
Le défunt est identifié comme étant {civilite} {NOM} {prenom}, né{e} le {naissance}, par ... (document, reconnaissance par un proche).
SUR LA POLICE TECHNIQUE ET SCIENTIFIQUE :
Requérons le service ... qui procède aux relevés et clichés.
SUR LES SUITES :
Le corps est transporté à l'institut médico-légal de ... par la société ... à ... aux fins d'autopsie / est remis à la famille.
Avis à la famille effectué à ... auprès de ...]],
    },
    {
        key = 'disparition', category = 'Personnes',
        label = 'Disparition inquiétante', title = 'Déclaration de disparition inquiétante',
        objet = 'Disparition de {civilite} {NOM}',
        access = grade(APJ), cadre = 'disparition',
        visas = "l'article 74-1 du code de procédure pénale",
        closing = 'persiste',
        body = [[
Se présente {dans_locaux} ..., qui déclare la disparition de {civilite} {NOM} {prenom}, né{e} le {naissance} à {lieu_naissance}, demeurant {adresse}.
SUR LE DÉCLARANT :
Je me nomme ..., né(e) le ..., demeurant ..., joignable au ... Je suis ... de la personne disparue.
SUR LA DISPARITION :
QUESTION : Quand et où avez-vous vu {civilite} {NOM} pour la dernière fois ?
RÉPONSE : Le {date_faits} à {lieu_faits}.
QUESTION : Comment était-{il} habillé{e} ?
RÉPONSE :
QUESTION : Pouvez-vous le / la décrire (taille, corpulence, cheveux, yeux, signes particuliers) ?
RÉPONSE :
QUESTION : Dispose-t-{il} d'un téléphone, d'un véhicule, de moyens de paiement ?
RÉPONSE : Téléphone : {telephone} ; véhicule : {vehicule} ; ...
QUESTION : Suit-{il} un traitement médical ? A-t-{il} déjà fugué ou exprimé des idées suicidaires ?
RÉPONSE :
QUESTION : A-t-{il} des problèmes (familiaux, professionnels, financiers) ?
RÉPONSE :
QUESTION : Où pourrait-{il} se trouver ?
RÉPONSE :
SUR LES MESURES PRISES :
Le déclarant nous remet une photographie récente de la personne disparue.
Inscrivons {civilite} {NOM} au fichier des personnes recherchées à ...
Avisons le magistrat du parquet à ... qui ordonne : ...
Diffusons le signalement aux unités voisines.]],
    },
    {
        key = 'remise_mineur', category = 'Personnes',
        label = 'Remise de mineur à sa famille', title = "Remise d'un mineur",
        objet = 'Remise du mineur {NOM} {prenom}',
        access = grade(APJ), cadre = 'administratif',
        visas = false, cadreLine = false,
        closing = 'persiste',
        body = [[
SUR LA DÉCOUVERTE :
Le {date_faits} à ..., à {lieu_faits}, le mineur {NOM} {prenom}, né{e} le {naissance}, est découvert{e} / se présente seul{e} / est signalé{e} en fugue depuis le ...
État apparent : ... ; santé : ...
SUR L'AUDITION DU MINEUR :
QUESTION : Pourquoi es-tu parti{e} ?
RÉPONSE :
QUESTION : Où as-tu passé ces derniers jours ? Avec qui ?
RÉPONSE :
QUESTION : T'est-il arrivé quelque chose ?
RÉPONSE :
SUR LA REMISE :
À ..., remettons le mineur à ..., né(e) le ..., demeurant ..., en qualité de père / mère / tuteur / éducateur de l'ASE, qui justifie de sa qualité par ...
Radiation de l'inscription au fichier des personnes recherchées effectuée à ...
Avis au magistrat du parquet des mineurs à ...
Le représentant légal déclare prendre en charge le mineur et signe avec {nous}.]],
    },

    {
        key = 'convocation', category = 'Clôture & suites',
        label = 'Convocation par OPJ (COPJ)', title = 'Convocation en justice par officier de police judiciaire',
        objet = 'COPJ - {civilite} {NOM}',
        access = grade(OPJ), cadre = 'flagrance',
        visas = 'les articles 390-1 et 390-2 du code de procédure pénale',
        closing = 'persiste',
        body = [[
Sur instruction de ..., procureur de la République près le tribunal judiciaire de ..., donnée le ... à ...
SUR LA CONVOCATION :
Notifions à {civilite} {NOM} {prenom}, né{e} le {naissance} à {lieu_naissance}, demeurant {adresse}, qu'{il} est convoqué{e} devant le tribunal correctionnel de ..., le ... à ..., salle ..., pour y répondre des faits suivants :
... (qualification exacte, date et lieu : {infraction}, le {date_faits} à {lieu_faits}), faits prévus et réprimés par les articles ...
SUR LES DROITS :
L'informons qu'{il} peut se faire assister d'un avocat de son choix ou commis d'office, qu'{il} peut bénéficier de l'aide juridictionnelle, et que la présente convocation vaut citation à personne.
L'informons qu'en cas de non-comparution sans excuse valable, {il} pourra être jugé{e} en son absence.
Lui remettons une copie de la présente convocation.
QUESTION : Avez-vous bien compris la date, l'heure et le lieu de votre convocation ?
RÉPONSE : ]],
    },
    {
        key = 'deferrement', category = 'Clôture & suites',
        label = 'Déferrement / conduite devant magistrat', title = 'Conduite devant le magistrat',
        objet = 'Déferrement de {civilite} {NOM}',
        access = grade(OPJ), cadre = 'flagrance', personSign = false,
        visas = 'les articles 393, 803-2 et 803-3 du code de procédure pénale',
        closing = 'dont',
        body = [[
Sur instruction de ..., magistrat du parquet, donnée le ... à ..., à l'issue de la garde à vue de {civilite} {NOM} {prenom}, né{e} le {naissance}, levée à ...
SUR LA CONDUITE :
À ..., conduisons {civilite} {NOM} sous escorte au tribunal judiciaire de ..., où nous arrivons à ...
Menottage : oui / non, motif : ...
SUR LA PRÉSENTATION :
Remettons {civilite} {NOM} ainsi que la procédure et les scellés à ..., au dépôt / à la geôle du tribunal, à ...
{civilite} {NOM} est présenté{e} au procureur de la République en vue de : comparution immédiate / ouverture d'information / comparution sur reconnaissance préalable de culpabilité / convocation par procès-verbal.
SUR LA SITUATION :
Mentionnons que la présentation intervient dans le délai de vingt heures suivant la levée de la garde à vue (article 803-3).]],
    },
    {
        key = 'synthese', category = 'Clôture & suites',
        label = 'Procès-verbal de synthèse', title = 'Procès-verbal de synthèse',
        objet = 'Synthèse - {affaire}',
        access = grade(OPJ), cadre = 'preliminaire', personSign = false,
        visas = 'les articles 19 et {cadre_art} du code de procédure pénale',
        closing = 'dont',
        body = [[
SUR LA SAISINE :
Le {date_faits}, {nous} étions saisi{e}s de faits de {infraction} commis à {lieu_faits}, au préjudice de ...
SUR LES FAITS :
Résumé : ...
SUR LES INVESTIGATIONS :
- Constatations et police technique : ...
- Auditions de témoins : ...
- Exploitation de la vidéoprotection : ...
- Réquisitions et téléphonie : ...
- Perquisitions et saisies : ...
SUR LES MIS EN CAUSE :
{civilite} {NOM} {prenom}, né{e} le {naissance}, demeurant {adresse}.
Antécédents : ...
Position : reconnaît / conteste les faits.
Mesure : garde à vue du ... au ... / audition libre.
SUR LES VICTIMES :
... ; préjudice : ... ; plainte : oui / non.
SUR LES SCELLÉS :
Scellés n° ... à ... déposés à ...
SUR LA CONCLUSION :
Au vu des éléments recueillis, il apparaît que : ...
La présente procédure, comprenant ... pièces, est transmise à ..., procureur de la République près le tribunal judiciaire de ..., pour suite à donner.]],
    },
}

local PM_ACCESS = { constatations = 0, controle_identite = 0, fourriere = 0, ipm = 0, mention = 0, accident = 0 }
for _, t in ipairs(Config.Types) do
    if PM_ACCESS[t.key] ~= nil then t.access.municipale = PM_ACCESS[t.key] end
end

local PM = { municipale = 0 }

Config.Types[#Config.Types + 1] = {
    key = 'pm_contravention', category = 'Police municipale',
    label = "Constat d'infraction / contravention", title = "Procès-verbal de constat d'infraction",
    objet = 'Constat - {infraction}',
    access = PM, cadre = 'administratif', personSign = false,
    visas = "les articles 21 et 21-2 du code de procédure pénale et L511-1 du code de la sécurité intérieure",
    closing = 'dont',
    body = [[
SUR LES CONSTATATIONS :
Le {date_faits}, à {lieu_faits}, constatons l'infraction de {infraction}.
SUR LE CONTREVENANT :
{civilite} {NOM} {prenom}, né{e} le {naissance}, demeurant {adresse}.
SUR LE VÉHICULE (le cas échéant) :
{vehicule}
SUR LES CIRCONSTANCES :
...
SUR LES SUITES :
Contravention de ... classe dressée (montant : ... €). Avis remis / adressé au contrevenant.]],
}

Config.Types[#Config.Types + 1] = {
    key = 'pm_presentation_opj', category = 'Police municipale',
    label = "Présentation à un OPJ (art. 73 CPP)", title = "Procès-verbal de présentation à un officier de police judiciaire",
    objet = 'Présentation à OPJ - {civilite} {NOM}',
    access = PM, cadre = 'flagrance', personSign = false,
    visas = "les articles 21, 73 du code de procédure pénale",
    closing = 'dont',
    body = [[
SUR LA SAISINE :
Le {date_faits}, à {lieu_faits}, sommes témoins de faits de {infraction}, passibles d'une peine d'emprisonnement.
SUR L'APPRÉHENSION :
Appréhendons {civilite} {NOM} {prenom}, né{e} le {naissance}, demeurant {adresse}, que {nous} conduisons sans délai devant l'officier de police judiciaire le plus proche.
Mentionnons que la personne n'a fait l'objet d'aucune mesure de contrainte autre que celle strictement nécessaire à l'appréhension.
SUR LA PRÉSENTATION :
À ... heures, présentons {civilite} {NOM} à ..., officier de police judiciaire {opj_de} ..., qui prend la suite de la procédure.
SUR LES OBJETS REMIS :
...]],
}

Config.Types[#Config.Types + 1] = {
    key = 'pm_rapport_maire', category = 'Police municipale',
    label = 'Rapport au maire', title = 'Rapport au maire',
    objet = 'Rapport au maire - {affaire}',
    access = PM, cadre = 'administratif', personSign = false,
    visas = false,
    closing = 'dont',
    body = [[
OBJET : ...
SUR LES FAITS CONSTATÉS :
Le {date_faits}, à {lieu_faits} : ...
SUR LES MESURES PRISES :
...
SUR LES PROPOSITIONS :
...]],
}

do
    local R = Config.TypeGrades or {}
    local enq = {}
    for _, c in ipairs(R.enqueteCategories or {}) do enq[c] = true end
    for _, t in ipairs(Config.Types or {}) do
        if t.access then
            local min = enq[t.category or ''] and (tonumber(R.enquete) or 4) or tonumber(R.default)
            if min ~= nil then
                for org in pairs(t.access) do t.access[org] = min end
            end
        end
    end
end
