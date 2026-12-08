# Matrice des droits des événements

T01 de la feuille de route technique : caractériser les accès existants avant le durcissement r3. Référence initiale : commit `4b8ba35fb2f8cbec5b3e85698eb4dfc85fc6e317`.

La politique est dans `shared/src/commonMain/kotlin/com/guyghost/wakeve/access/EventAccessPolicy.kt`. Les tests sont dans le même package sous `shared/src/commonTest/kotlin`. Les décisions sont pures et ne dépendent ni du réseau ni du stockage ; ces tests couvrent donc aussi leur utilisation hors ligne, sans prouver la protection des mutations ou de la synchronisation.

## Invariants attendus et caractérisés

Les lignes ci-dessous utilisent des identités cohérentes. « Métadonnées » signifie titre et identifiant de l’événement, sans détails d’organisation. L’autorisation de voter ci-dessous est celle de `canSubmitPollBallot`, pas la validation de l’état du sondage ou de son échéance.

| Acteur pour l’événement cible | Aperçu invitation | Soumission du bulletin | Sections d’organisation |
|---|---|---|---|
| Organisateur exact, absent de la liste des participants | Métadonnées, sans action rejoindre | Autorisée | Autorisées |
| Membre listé, RSVP accepté et date retenue validée | Métadonnées | Autorisée | Autorisées |
| Membre listé, RSVP accepté sans date validée | Métadonnées | Autorisée | Refus `RETAINED_DATE_NOT_VALIDATED` |
| Membre listé, RSVP accepté et date `NOT_APPLICABLE` ou `UNAVAILABLE` | Métadonnées | Autorisée | Refus `RETAINED_DATE_NOT_VALIDATED` |
| Membre listé, RSVP en attente | Métadonnées, action rejoindre | Refus `ATTENDANCE_NOT_CONFIRMED` | Refus `ATTENDANCE_NOT_CONFIRMED` |
| Membre listé, RSVP décliné | Métadonnées | Refus `PARTICIPATION_DECLINED` | Refus `PARTICIPATION_DECLINED` |
| Membre listé, RSVP `NOT_APPLICABLE` ou `UNAVAILABLE` | Métadonnées | Refus `ATTENDANCE_NOT_CONFIRMED` | Refus `ATTENDANCE_NOT_CONFIRMED` |
| Non membre, absent de la liste | Identifiant seul, titre absent, pas d’action rejoindre | Refus `NOT_EVENT_MEMBER` | Refus `NOT_EVENT_MEMBER` |
| Rôle membre mais absent de la liste, même avec RSVP accepté et date validée | Identifiant seul | Refus `NOT_EVENT_MEMBER` | Refus `NOT_EVENT_MEMBER` |

Les sections protégées sont `TRANSPORT`, `LODGING`, `BUDGET`, `PAYMENT` et `MEETING`. Les tests ajoutés vérifient leurs refus et l’accès de l’organisateur sur toutes les valeurs. L’aperçu ne révèle jamais les détails d’organisation. La matrice décrit aussi des combinaisons déduites de la lecture du code ; les tests de T01 ne prétendent pas épuiser le produit cartésien des états.

## Divergences observées à traiter dans T02

Ces constats proviennent de la lecture des branches de la politique, pas de tests exécutés de reproduction. Aucun test n’impose de conserver un accès indu.

| Entrée incohérente | Comportement actuel lu dans le code | Invariant r3 à établir |
|---|---|---|
| Rôle `ORGANIZER` avec un autre `userId` que `event.organizerId` | `invitationPreviewFor` considère le rôle seul comme connu et expose le titre | Lier le rôle organisateur à l’identité de l’organisateur de l’événement cible |
| Même rôle organisateur incohérent, mais identité présente dans `event.participants`, RSVP accepté et date validée | `canAccessOrganizationSection` poursuit vers le contrôle RSVP et peut autoriser | Refuser une identité et un rôle contradictoires avant les branches favorables |
| `event.organizerId` et `viewer.userId` vides, rôle `ORGANIZER` | La comparaison d’égalité de `canSubmitPollBallot` et `canAccessOrganizationSection` peut autoriser | Refuser les identifiants absents avant comparaison |
| Enregistrement de participation provenant d’un autre événement | `ParticipantAccessMapper` ne conserve pas `eventId` dans `ParticipantAccessState` | Vérifier la provenance de l’enregistrement à la frontière qui construit l’état ; inventorier les appelants avant de choisir le contrat |

Le bulletin possède déjà une vérification du rôle organisateur **et** de l’identité. La centralisation de T02 doit préserver cette protection, les droits légitimes ci-dessus et le refus avant effet de bord. T01 ne modifie aucun code de production et n’affirme pas qu’une entrée incohérente est exploitable depuis un appelant réel.

## Validation

Depuis la racine du dépôt, lancer le contrôle JVM des autorisations :

```bash
./gradlew :shared:jvmTest --no-configuration-cache \
  --tests 'com.guyghost.wakeve.access.EventAccessPolicyTest' \
  --tests 'com.guyghost.wakeve.access.ParticipantAccessMapperTest' \
  --tests 'com.guyghost.wakeve.presentation.statemachine.EventManagementStateMachineParticipantAccessTest' \
  --tests 'com.guyghost.wakeve.repository.DatabaseEventRepositoryAtomicBallotBlockerTest'
```

Le job **Shared JVM Tests** exécute ce contrôle sur les PR vers `main` et après chaque push sur `main`. Il publie les rapports HTML et XML dans l’artifact `event-authorization-test-results` avant de lancer la suite JVM complète. Un échec du contrôle fait échouer le job et la suite complète s’exécute quand même.

La [CI de la PR 53](https://github.com/guyghost/wakeve/actions/runs/43595421484) a validé la matrice T01 sur JVM. La [CI sur `main` après la PR 56](https://github.com/guyghost/wakeve/actions/runs/46934716324) a validé la suite JVM avec les tests T02 et T03.
