# ESIEE_SEI_5201A

## Table des matières

- [Préambule](#préambule)
  - [Évaluation](#évaluation)
  - [Environnement logiciel](#environnement-logiciel)
  - [Environnement matériel](#environnement-matériel)
  - [Documentation](#documentation)
  - [Sources](#sources)
- [labo01 : Prise en main de l'outil Impulse](#labo01--prise-en-main-de-loutil-impulse)
- [labo02 : Safety Package](#labo02--safety-package)
- [labo03 : Étude du SoC (USER + Superviseur) et gestion des erreurs](#labo03--étude-du-soc-user--superviseur-et-gestion-des-erreurs)
- [labo04 : CPU – Registres protégés (parité, TMR)](#labo04--cpu--registres-protégés-parité-tmr)
- [labo05 : CPU – Banc de registres ECC et Scrubbing](#labo05--cpu--banc-de-registres-ecc-et-scrubbing)
- [labo06 : SoC USER – Lock-Step](#labo06--soc-user--lock-step)
- [labo07 : SoC USER – TMR](#labo07--soc-user--tmr)

---

## Préambule

Dans ces séances de TP, nous allons rendre tolérant aux fautes un System-on-Chip (SoC) académique, pour une application spatiale.

Ce SoC, **PicoSoC**, est construit autour du processeur RISC-V **WardRV** (jeu d'instructions RV32I) et de plusieurs périphériques (GPIO, UART, SPI, I2C, PWM, Timer, ...). Il comprend deux parties :

- le **SoC USER** (applicatif), qui exécute l'application ;
- le **SoC superviseur**, qui surveille le SoC USER et le réinitialise en cas d'erreur.

Les TPs comptent 7 labos, répartis sur 4 séances de 4 h :

| Étape | Labo | Ce que vous modifiez |
|---|---|---|
| Prise en main de l'environnement logiciel et matériel | *labo01* | un circuit simple, sous Impulse |
| Techniques de sûreté dans une bibliothèque dédiée | *labo02* | votre bibliothèque `safety_pkg` (parité, TMR, ECC) |
| Étude du SoC et du superviseur | *labo03* | rien : analyse du SoC et résultats de référence |
| Sûreté au cœur du processeur | *labo04*, *labo05* | les sources du CPU WardRV : registres protégés par parité puis TMR, puis banc de registres ECC avec *scrubbing* |
| Sûreté au niveau du SoC | *labo06*, *labo07* | le module `cpu_safety` du SoC : duplication (Lock-Step), puis triplication (TMR) du CPU |

> [!IMPORTANT]
> Les premiers labos sont dirigistes ; la difficulté et l'autonomie requise sont croissantes.

---

### Évaluation

#### Livraison

Une archive contenant votre rapport au format PDF ainsi que l'ensemble de vos codes sources modifiés.

#### Rapport

Un rapport d’une dizaine de pages doit être fourni pour évaluer les acquis de cette unité.

> [!IMPORTANT]
> Vous pouvez utiliser l'IA pour générer votre rapport, cependant il faudra le préciser explicitement dans l'introduction.

Ce rapport possède les sections suivantes :

- **Introduction**
  - Explication des enjeux d’un circuit numérique pour une application spatiale (effets des radiations, SEE, SEU, SEL).
- **Outils et environnement** (labo01)
  - Prise en main des outils (Impulse, flot NanoXplore), complexité et problèmes rencontrés.
  - Réponses aux questions du labo01 (ressources du circuit, bancs 1.8V / 3.3V).
- **Safety Package** (labo02)
  - Présentation de la bibliothèque de protection de données.
  - Avantages et inconvénients de la parité paire par rapport à la parité impaire.
  - Tableau comparatif des 4 approches (None, Parité, TMR, ECC 32b) : bits de redondance, nombre d'erreurs détectées et corrigées « à coup sûr ».
  - Ressources (LUT, DFF) et $F_{\max}$ des 5 cibles de synthèse.
- **Étude du SoC & Superviseur** (labo03)
  - Inventaire des éléments mémorisants du CPU (hors debug et CSR) : taille, états de production et de consommation, conséquence d'un SEU.
  - Rôle du superviseur, actions entreprises, ce qu'il détecte en configuration `soc1`.
  - Réponses obligatoires aux 4 questions d'analyse d'impact d'un SEE :
    1. Que se passe-t-il si un SEE intervient dans l'un des processeurs applicatifs ?
    2. Que se passe-t-il si un SEE intervient dans l'un des GPIOs du SoC applicatif ?
    3. Que se passe-t-il si un SEE intervient dans le processeur du SoC superviseur ?
    4. Que se passe-t-il si un SEE intervient dans l'un des GPIOs du SoC superviseur ?
  - Observations de l'injection de faute sur la carte.
  - Résultats de référence (ressources LUT/DFF et $F_{\max}$).
- **CPU durci : registres parité / TMR** (labo04)
  - Modifications apportées aux sources HDL du CPU (injection, registres protégés, signaux d'erreur).
  - Effet de l'injection sur le compteur de programme : sans protection, avec la parité, avec le TMR (une puis deux copies fausses).
  - Registres protégés et bascules ajoutées ; distances de Hamming entre les états de `state_r`.
  - Resets inutiles de la parité (registre non consommé) ; calcul de `error_uncorrected` registre par registre.
  - Résultats de synthèse de la parité et du TMR (LUT, DFF, $F_{\max}$), éléments restant sans protection.
- **CPU durci : banc de registres ECC et scrubbing** (labo05)
  - Modifications apportées au banc de registres (ECC, injection, *scrubber*).
  - Nombre de cycles minimum et maximum avant la correction d'une erreur par le *scrubber* ; utilité du *scrubbing*.
  - Effet d'une erreur simple et d'une erreur double (`0x8`, `0xC`) ; contenu de la RAM au démarrage et après un reset.
  - Résultats de synthèse de l'ECC et du *scrubber* (LUT, DFF, RAM, $F_{\max}$), éléments restant sans protection.
- **SoC USER Lock-Step** (labo06)
  - Modifications apportées au module `cpu_safety`.
  - Rôle de `LOCK_STEP_DEPTH` et valeur choisie entre 0, 2 et 10.
  - Injections `0x1` et `0x3` dans un processeur durci : ce que le lock-step détecte, et pourquoi.
  - Délai entre l'injection et la détection (simulation, HWLA) ; fautes non détectées ; action du superviseur.
  - Résultats de synthèse et performances.
- **SoC USER TMR** (labo07)
  - Implémentation du TMR au niveau système.
  - Comportement du superviseur à la première et à la seconde erreur ; devenir de la copie fautive ; protection du voteur.
  - Résultats de synthèse et performances.
- **Conclusion**
  - Tableau comparatif des configurations des labos 03 à 07 (question 5 du labo07) : LUT, DFF, RAM, $F_{\max}$, erreurs détectées, erreurs corrigées, disponibilité de l'application.
  - Comparaison globale entre une approche non tolérante aux radiations et les différentes architectures résistantes (facilité de mise en œuvre, surcoût en surface, impact sur la fréquence d’horloge).

---

### Environnement logiciel

Pour réaliser ce TP, l'environnement logiciel est encapsulé dans une machine virtuelle basée sur une distribution CentOS 8 dont les identifiants sont :

> [!IMPORTANT]
> **Login**    : user  
> **Password** : user

Les outils utilisés sont :
- **impulse** (NanoXplore) : génère le bitstream à partir des codes VHDL / Verilog ;
- **nxbase2** (NanoXplore) : télécharge le bitstream dans le FPGA ;
- **fusesoc** : gère les IPs et lance les simulations et les synthèses (appelé par les `Makefile` des labos) ;
- **ghdl** : simulateur VHDL ;
- **screen** : terminal série, pour dialoguer avec la carte (9600 bauds), lancé par le script `tools/uart/uart.sh` du SoC (voir le labo03). Pour quitter : `Ctrl-A`, puis `k`, puis `y` ;
- **openocd** (0.12, par exemple xPack OpenOCD) et **gdb** RISC-V (`gdb-multiarch` ou `riscv-none-elf-gdb`) : debug du processeur sur la carte par JTAG ;
- **python3** : `hwla2vcd.py`, qui reconstruit les captures de l'analyseur logique embarqué (HWLA) ;
- **gtkwave** : visualisation des chronogrammes (simulations, captures du HWLA).

> [!IMPORTANT]
> Accès aux câbles USB sans `sudo` : une seule fois, après le labo02 (qui récupère le SoC), lancez `asylum-soc-picosoc/tools/udev/install.sh`, puis fermez et rouvrez la session.

> [!WARNING]
> Le port série de la carte (câble USB-UART) passe par la machine virtuelle : configurez son contrôleur USB en **USB 2.0 (EHCI)** ou **USB 3.0 (xHCI)**. Avec le contrôleur USB 1.1, des morceaux entiers des messages de la carte sont perdus.

---

### Environnement matériel

Ce TP utilise la carte de développement DK625 intégrant un FPGA rad-hard NX1H35S de la société NanoXplore (35K LUTs).

![image](doc/ressources/Devkit_ng_medium.jpg)

---

### Documentation

| Documentation | Lien |
|---------------|------|
| SoC | [PicoSoC](https://github.com/deuskane/asylum-soc-picosoc/tree/student) |
| CPU | [WardRV](https://github.com/deuskane/asylum-processor-WardRV) |
| Jeu d'instructions | [The RISC-V Instruction Set Manual](https://github.com/riscv/riscv-isa-manual/releases) |
| Devkit | [NanoXplore_NX1H35S_DevKitV3_User_Guide](https://files.nanoxplore.com/f/79d605999def475da0ec/) |
| Schematics | [NanoXplore_NX1H35S_DevKitV3_Schematics](https://files.nanoxplore.com/f/c5dcf72c018e44939a2f) |
| NG-MEDIUM | [NanoXplore NX1H35AS Datasheet](https://files.nanoxplore.com/f/5ad5e8a333654fb2ac76) |

Une copie des documents NanoXplore est disponible dans `doc/NG_MEDIUM`.

---

### Sources

Les sources de la formation sont hébergées sur le dépôt Git principal.
Pour récupérer l'environnement de travail :

```bash
git clone -b 2026_2027 https://github.com/deuskane/ESIEE_SEI_5201A.git
```

---

## labo01 : Prise en main de l'outil Impulse

Dans cette première partie, vous allez prendre en main l'environnement **Impulse** de NanoXplore, sur un circuit très simple : les interrupteurs de la carte commandent ses LEDs.

Vous allez dérouler tout le flot FPGA : description VHDL, synthèse, affectation des E/S, placement, routage, génération du bitstream, puis programmation de la carte.

### Spécification

![image](doc/ressources/labo-labo01.png)

| Port | Direction | Largeur | Fonction |
|---|---|---|---|
| `switch_i` | entrée | 6 bits | interrupteurs S1 à S6 |
| `led_n_o` | sortie | 8 bits | LEDs LD1 à LD8, **actives à l'état bas** |

- `led_n_o[5:0]` est l'inverse de `switch_i[5:0]`.
- `led_n_o[7:6]` est forcé à `0`.

### Travail demandé

1. Éditez le fichier `labo01/src/labo01.vhd` : déclarez les ports de l'entité `labo01` et décrivez son architecture.

2. Dans le répertoire `labo01`, créez le répertoire `build`, placez-vous dedans, puis lancez la commande **impulse**.

   ![image](doc/ressources/labo-impulse_starting.png)

3. Créez un nouveau projet (*Create New Project* ou *File > Project*) :
   - **Onglet « 1. Set Project Information »**
     - Project Name : `labo01`
     - Path : `labo01/build`

     ![image](doc/ressources/labo-impulse_project_1.png)

   - **Onglet « 2. Add Sources »**
     - Ajoutez `labo01/src/labo01.vhd`
     - Top Cell Name : `labo01`
     - Top Cell Library : `work`

     ![image](doc/ressources/labo-impulse_project_2.png)

   - **Onglet « 3. Add Constraints »** : rien à ajouter.
   - **Onglet « 4. Select Devices »**
     - Device : `NG-MEDIUM`
     - Package : `LGA-625`

     ![image](doc/ressources/labo-impulse_project_4.png)

   - **Onglet « 5. Project Summary »** : vérifiez, puis cliquez sur **Finish**.

     ![image](doc/ressources/labo-impulse_project_5.png)

4. Sauvegardez votre projet (*File > Save Project*).

   La fenêtre principale contient la liste des sources (*Project*), les étapes du flot (*Flow Navigator* : SYNTHESIS, PLACE, ROUTE, BITSTREAM) et une console Python. Chaque action de l'interface est enregistrée en Python dans le fichier `Transcript.py`.

   ![image](doc/ressources/labo-impulse_work.png)

5. **Synthèse** : lancez *SYNTHESIS*. Corrigez `labo01.vhd` jusqu'à ce que la synthèse s'exécute sans erreur.

6. **Affectation des E/S** (onglet *I/O*) : affectez chaque port à une broche du FPGA, selon le tableau ci-dessous.

   | HDL Name | FPGA Name | PCB Name |
   |---|---|---|
   | led_n_o[0] | IOB0_D01P | LD1 |
   | led_n_o[1] | IOB0_D03N | LD2 |
   | led_n_o[2] | IOB0_D03P | LD3 |
   | led_n_o[3] | IOB1_D05N | LD4 |
   | led_n_o[4] | IOB1_D05P | LD5 |
   | led_n_o[5] | IOB1_D06N | LD6 |
   | led_n_o[6] | IOB1_D06P | LD7 |
   | led_n_o[7] | IOB1_D02N | LD8 |
   | switch_i[0] | IOB10_D09P | S1 |
   | switch_i[1] | IOB10_D03P | S2 |
   | switch_i[2] | IOB10_D03N | S3 |
   | switch_i[3] | IOB10_D04P | S4 |
   | switch_i[4] | IOB10_D09N | S5 |
   | switch_i[5] | IOB10_D04N | S6 |

   Réglez ensuite la tension de chaque banc d'E/S :

   | Bank Name | Voltage |
   |---|---|
   | IOB0 | 3.3V |
   | IOB1 | 3.3V |
   | IOB10 | 1.8V |

   Ces tensions sont imposées par la carte (voir le *DevKit User Guide*, § 3.3.2).

   Exportez cette configuration dans `labo01/src/pads.py`.

7. Sauvegardez le projet.

8. Lancez **Place**, **Route**, puis **Bitstream**.

   Le rapport des ressources utilisées est disponible dans le menu *Reports*. Il doit ressembler à celui-ci :

   ![image](doc/ressources/labo01_instances.png)

9. Téléchargez le bitstream sur la carte (depuis `labo01/build/nxmap`) :

   ```bash
   nxbase2 labo01.nxb
   ```

10. Vérifiez sur la carte le comportement des LEDs pour chaque position des interrupteurs.

> [!TIP]
> Si Impulse refuse de démarrer à cause de la licence, relancez le serveur de licences avec `scripts/license_restart.sh`.

### Questions

1. Combien de LUTs et de DFFs votre circuit utilise-t-il ? Justifiez ces nombres à partir de votre code VHDL.
2. Les interrupteurs sont sur un banc à 1.8V, les LEDs sur des bancs à 3.3V. Comment un interrupteur à 1.8V peut-il piloter une LED à 3.3V ?

---

## labo02 : Safety Package

Dans ce laboratoire, vous allez concevoir et valider une bibliothèque VHDL de sûreté de fonctionnement, `safety_pkg`, qui protège un mot de données contre les erreurs de bits (SEU). Vous la réutiliserez dans les labos suivants.

### Mise en place

1. Placez-vous dans le dossier `labo02` et exécutez le script d'initialisation :

   ```bash
   cd labo02
   ./init.sh
   ```

   Ce script :
   - récupère les sources du SoC (`asylum-soc-picosoc`, branche `student`), utilisées à partir du labo03 ;
   - déclare dans **fusesoc** la bibliothèque d'IPs `asylum-cores`, dont dépend `safety_pkg`.

2. Placez-vous dans le dossier `labo02/safety_pkg`.

   Le fichier **safety_pkg.core** décrit l'IP pour l'outil **fusesoc** ([https://github.com/olofk/fusesoc](https://github.com/olofk/fusesoc)) : ses sources, ses dépendances et ses cibles (simulations, synthèses). Ce logiciel gère les IPs et aide à créer, construire et simuler des SoC.

   Les appels à **fusesoc** sont encapsulés dans un **Makefile**. La règle *help* affiche les variables, les règles et la liste des cibles :

   ```bash
   make help
   ```

### Organisation de l'IP

| Fichier | Rôle |
|---|---|
| `hdl/safety_pkg.vhd` | déclaration du package (API) : **ne pas modifier** |
| `hdl/safety_pkg_body.vhd` | corps du package : **à compléter** |
| `hdl/safety_enc.vhd`, `hdl/safety_dec.vhd` | encodeur et décodeur, construits avec `encode` et `decode` |
| `hdl/safety_dff.vhd` | registre protégé : encodeur, registre, décodeur |
| `sim/tb_safety_*.vhd` | un banc de test par schéma de protection (fournis) |
| `syn/top_safety_dff.vhd` | top de synthèse : un registre protégé de `WIDTH` bits, entrées et sorties registrées |

### Spécification

Le package définit 5 schémas de protection :

| Schéma | Type (surcharge) | Générique (`safety_algo_t`) | Taille encodée pour `n` bits de donnée |
|---|---|---|---|
| Aucune protection | `SAFETY_NONE` | `USE_NONE` | `n` |
| Parité paire | `SAFETY_PARITY_EVEN` | `USE_PARITY_EVEN` | `n + 1` |
| Parité impaire | `SAFETY_PARITY_ODD` | `USE_PARITY_ODD` | `n + 1` |
| TMR : triplication et vote majoritaire | `SAFETY_TMR` | `USE_TMR` | `3n` |
| ECC : code de Hamming étendu (SEC-DED) | `SAFETY_ECC` | `USE_ECC` | `n + r + 1`, avec `r` le plus petit entier tel que $2^r \ge n + r + 1$ |

Chaque schéma a son propre type énuméré : les fonctions sont **surchargées** sur ce type (par exemple `encode(data, SAFETY_TMR)`). Les entités (`safety_enc`, `safety_dec`, `safety_dff`) choisissent le schéma par leur générique `SAFETY_ALGO` (`USE_NONE`, `USE_TMR`, ...).

L'API contient 4 fonctions :
- `encoded_size(data_len, safety)` : taille du vecteur encodé (donnée et bits de redondance) ;
- `decoded_size(data_len, safety)` : taille de la donnée, sans les bits de redondance ;
- `encode(data, safety)` : la donnée avec ses bits de redondance ;
- `decode(data_enc, safety)` : la donnée, corrigée si possible, et l'état du décodage :
  - `error_detected` : à `1` si une erreur (corrigée ou non) a été détectée ;
  - `error_corrected` : à `1` si `decode` a corrigé une erreur.

La procédure `decode` (utilisée par `safety_dec`) appelle la fonction `decode` : elle est déjà écrite.

Format du mot encodé :
- **Parité paire / impaire** : le bit de parité est ajouté en poids fort (`parité & data`). En parité paire, le mot encodé contient un nombre pair de bits à `1` ; en parité impaire, un nombre impair.
- **TMR** : les trois copies sont concaténées (`data & data & data`) ; le décodage est un vote majoritaire bit à bit.
- **ECC** : l'ordre des bits de donnée et de contrôle est libre, du moment que `encode` et `decode` sont cohérents.

### Travail demandé

Le corps du package (`hdl/safety_pkg_body.vhd`) implémente déjà le schéma *None*. Pour les autres schémas, les fonctions marquées `-- TODO` s'arrêtent sur une assertion (par exemple `encode SAFETY_PARITY_EVEN : TODO`) : complétez-les.

1. Lancez la simulation du schéma *None*, qui doit passer :

   ```bash
   make sim_safety_none
   ```

   Chaque banc de test encode une donnée de 4 bits, vérifie le décodage sans erreur, puis injecte des erreurs (1, 2 ou 3 bits inversés) et vérifie `error_detected`, `error_corrected` et la donnée décodée. Il vérifie aussi `encoded_size` et `decoded_size`.

2. Implémentez les schémas dans cet ordre, en validant chacun par sa simulation :

   | Schéma | Simulation |
   |---|---|
   | Parité paire | `make sim_safety_parity_even` |
   | Parité impaire | `make sim_safety_parity_odd` |
   | TMR | `make sim_safety_tmr` |
   | ECC | `make sim_safety_ecc` |

   Pour lancer toutes les simulations :

   ```bash
   make nonreg
   ```

3. **Synthèse** : chaque schéma a une cible de synthèse pour le FPGA NG-MEDIUM, avec un registre protégé de 32 bits :

   | Schéma | Cible |
   |---|---|
   | None | `make emu_ng_medium_safety_dff_none` |
   | Parité paire | `make emu_ng_medium_safety_dff_parity_even` |
   | Parité impaire | `make emu_ng_medium_safety_dff_parity_odd` |
   | TMR | `make emu_ng_medium_safety_dff_tmr` |
   | ECC | `make emu_ng_medium_safety_dff_ecc` |

   La synthèse, le placement et le routage utilisent les outils NanoXplore (ceux d'Impulse), appelés par **fusesoc**.

   Pour la cible `emu_ng_medium_safety_dff_<schéma>` :

   - le rapport d'utilisation du FPGA est disponible ici :

     `build/asylum_utils_safety_1.0.0/emu_ng_medium_safety_dff_<schéma>-nxmap/work/routing/instances.rpt`

   - le rapport de timing est disponible ici :

     `build/asylum_utils_safety_1.0.0/emu_ng_medium_safety_dff_<schéma>-nxmap/work/routing/general.log`

   Pour lancer une **STA** complète :

   ```bash
   cd build/asylum_utils_safety_1.0.0/emu_ng_medium_safety_dff_<schéma>-nxmap
   make sta
   ```

   Les rapports de timing sont alors disponibles dans le dossier `work/logsPython` (`Summary_Routed3_worstcase.timing`, `Summary_Routed3_typical.timing`, `Summary_Routed3_bestcase.timing`), avec des rapports plus complets.

### Questions

1. **Parité** : quels sont les avantages et les inconvénients de la parité paire par rapport à la parité impaire ?
2. **Comparaison** : réalisez un tableau comparatif des 4 approches (None, Parité, TMR, ECC) précisant, pour une donnée de 32 bits, le nombre de bits de redondance et le nombre d'erreurs détectées et corrigées « à coup sûr ».
3. **Ressources** : réalisez un tableau des ressources (LUTs, DFFs) et de la fréquence maximale ($F_{\max}$) des 5 cibles de synthèse. Commentez.

---

## labo03 : Étude du SoC (USER + Superviseur) et gestion des erreurs

Dans ce laboratoire, vous étudiez le SoC **sans aucune protection** (configuration `soc1`) : un processeur WardRV dans le SoC USER, et un SoC superviseur qui le surveille. Vous observez ce qui se passe quand une faute est injectée, et vous mesurez les **résultats de référence** (ressources et fréquence) auxquels seront comparés les labos suivants.

À partir de ce laboratoire, les modifications s'effectuent **directement dans les sources du processeur et du SoC** ; le Safety Package du labo02 est réutilisé tel quel (seul `safety_dff` recevra une entrée d'injection au labo04).

![picosoc-overview.png](https://raw.githubusercontent.com/deuskane/asylum-soc-picosoc/refs/heads/main/doc/picosoc-overview.png)

### Mise en place

1. Placez-vous dans le dossier `labo03` et exécutez le script d'initialisation : il copie le SoC du labo02.

   ```bash
   cd labo03
   ./init.sh
   cd asylum-soc-picosoc
   make help
   ```

2. Le README du SoC (`asylum-soc-picosoc/README.md`) décrit son architecture, ses configurations et ses cibles. Les configurations des labos sont :

   | Configuration | Superviseur | Sûreté du SoC USER | Labos |
   |---|---|---|---|
   | `soc1` | oui | aucune (`SAFETY = "none"`) | labo03 à labo05 |
   | `soc2` | oui | Lock-Step (à écrire) | labo06 |
   | `soc3` | oui | TMR (à écrire) | labo07 |

### Analyse du SoC

1. **Processeur (WardRV)** : à partir des sources du CPU (dépôt [asylum-processor-WardRV](https://github.com/deuskane/asylum-processor-WardRV), dossier `hdl/fsm`), établissez la liste complète de ses éléments mémorisants (compteur de programme, banc de registres, état de la machine à états, registres internes...), **hors module de debug** (`WardRV_fsm_debug*`) **et hors registres de contrôle et d'état** (CSR, `WardRV_fsm_csr`). Pour chacun, indiquez :
   - sa taille ;
   - les états de la machine à états où il est **produit** (écrit) et ceux où il est **consommé** (lu) : en dehors de cette fenêtre, sa valeur n'est pas utilisée ;
   - la conséquence d'un SEU (inversion d'un de ses bits), selon l'état de la machine à états où il survient.

   | Registre | Taille | Produit en | Consommé en | Conséquence d'un SEU |
   |---|---|---|---|---|

2. **Superviseur** : à partir de `hdl/PicoSoC_top.vhd`, `hdl/cpu_safety.vhd` et du programme du superviseur `esw/system/supervisor.c` :
   - quels signaux du SoC USER le superviseur observe-t-il (`diff_o` de `cpu_safety`, contrôleur d'interruptions du superviseur) ?
   - quelles actions déclenche-t-il quand une erreur est signalée ?
   - avec `SAFETY = "none"`, que peut-il détecter ?

### Simulation

Lancez les simulations de la configuration `soc1` :

```bash
make sim_soc1_wardrv_fsm_fault_c_user_loop_sequence    # l'application de référence : la suite des lignes Loop
make sim_soc1_wardrv_fsm_fault_c_user_loop_fault_none  # une faute injectée, sans protection
```

L'application de référence (`esw/demo/user_loop.c`) recopie les interrupteurs sur les LEDs et affiche à chaque tour de boucle une ligne `Loop <numéro> <nombre pseudo-aléatoire>` (générateur xorwow, en hexadécimal). La suite est toujours la même après un reset : `Loop 00000000 0EB70507`, `Loop 00000001 DBF10AA0`... Une ligne fausse ou absente montre que le processeur s'est trompé.

Les chronogrammes (`dut.fst`) sont dans le dossier de build de chaque cible et s'ouvrent avec `gtkwave`.

### Sur la carte

1. **Câble USB-UART** sur le point de test **TP2** de la carte (banc 0, 3,3 V) :

   | TP2 | Signal du SoC | Câble |
   |---|---|---|
   | 1 | GND | GND |
   | 2 | RX | TXD |
   | 3 | TX | RXD |
   | 4 | CTS* | RTS |
   | 5 | RTS* | CTS |

   Ne branchez pas le VCC du câble. Interrupteurs **S5 et S6 à 0** (UART utilisateur).

2. **Bitstream** (synthèse, placement, routage et programmation de la carte) :

   ```bash
   make emu_ng_medium_soc1_wardrv_fsm_fault
   ```

3. **Terminal** :

   ```bash
   tools/uart/uart.sh /dev/ttyUSB0 9600
   ```

   Le terminal affiche les lignes `Loop` de l'application de référence.

4. **Entrées / sorties de la carte** :

   | Élément | Rôle |
   |---|---|
   | S1 à S4 | interrupteurs du SoC USER, recopiés sur LD1 à LD4 |
   | S11 | reset |
   | S8, S9, S10 | injection d'une faute dans la copie 0, 1 ou 2 du processeur (en `soc1`, une seule copie : S8) |
   | LD9 à LD11 | compteur du superviseur : nombre de resets du SoC USER |

5. **Injection de faute** : appuyez brièvement sur **S8**.
   - Que deviennent les lignes `Loop` du terminal et les LEDs LD1 à LD4 ?
   - Le superviseur réagit-il (LD9 à LD11) ? Pourquoi ?
   - Comment le système revient-il à un fonctionnement normal ? Par quelle ligne l'application repart-elle ?

### Résultats de référence

Relevez les ressources (LUT, DFF) et la fréquence maximale du SoC `soc1`, comme au labo02 :

- utilisation du FPGA : `build/asylum_soc_PicoSoC_<version>/emu_ng_medium_soc1_wardrv_fsm_fault-nxmap/work/routing/instances.rpt` ;
- timing : `general.log` du même dossier, et la STA complète par `make sta` dans le dossier de la cible.

Ces chiffres sont la référence des labos 04 à 07.

### Questions

1. Liste des éléments mémorisants du processeur (hors debug et hors CSR) : taille, états de production et de consommation, conséquence d'un SEU sur chacun.
2. Rôle du superviseur et actions entreprises ; ce qu'il peut détecter en configuration `soc1`.
3. Analyse d'impact d'un SEE :
   - Que se passe-t-il si un SEE intervient dans l'un des processeurs applicatifs ?
   - Que se passe-t-il si un SEE intervient dans l'un des GPIOs du SoC applicatif ?
   - Que se passe-t-il si un SEE intervient dans le processeur du SoC superviseur ?
   - Que se passe-t-il si un SEE intervient dans l'un des GPIOs du SoC superviseur ?
4. Observations de l'injection de faute sur la carte.
5. Résultats de référence : LUT, DFF et $F_{\max}$.

---

## labo04 : CPU – Registres protégés (parité, TMR)

Dans ce laboratoire, vous modifiez **directement le code VHDL du processeur WardRV** : ses registres internes sont protégés grâce au registre protégé `safety_dff` de votre Safety Package (labo02), d'abord par une parité (détection), puis par un TMR (triplication et vote majoritaire, correction). Les erreurs non corrigées sont signalées au superviseur.

Le banc de registres (`x1` à `x31`) est traité au labo05. Le module de debug et les registres de contrôle et d'état (CSR) ne sont pas modifiés.

### Mise en place

1. Placez-vous dans le dossier `labo04` et exécutez le script d'initialisation :

   ```bash
   cd labo04
   ./init.sh
   ```

   Ce script :
   - copie le SoC du labo03 (`asylum-soc-picosoc`) ;
   - récupère les sources du processeur (`asylum-processor-WardRV`), à la version utilisée par le SoC ;
   - déclare dans **fusesoc** votre copie du processeur (elle remplace celle de la bibliothèque `asylum-cores`) et votre Safety Package du labo02.

2. Les sources du cœur sont dans `asylum-processor-WardRV/hdl/fsm` : `WardRV_fsm.vhd` (machine à états, compteur de programme, instruction...), `WardRV_fsm_fetch.vhd`, `WardRV_fsm_memory.vhd`... Ne modifiez ni les fichiers du debug (`WardRV_fsm_debug*`, `hdl/debug`) ni `WardRV_fsm_csr.vhd`.

3. Pour utiliser votre Safety Package dans le processeur, ajoutez `asylum:utils:safety` à la liste `depend` du fileset `files_hdl` de `asylum-processor-WardRV/WardRV.core`, puis `use asylum.safety_pkg.all;` dans les fichiers VHDL concernés.

### Travail demandé

1. **Injection d'erreur dans le processeur** : le TAP d'injection du SoC fournit à chaque processeur 4 impulsions d'injection (registre INJECT, commande OpenOCD `picosoc_inject_cpu <processeur> <masque>`), qui arrivent sur l'entrée `inject_i` (4 bits) de `cpu_wrapper`, encore inutilisée. Ce labo utilise les bits 0 et 1, les bits 2 et 3 servent au labo05.
   - Ajoutez une entrée d'injection de 4 bits à `sbi_WardRV_fsm` et à `WardRV_fsm`, et reliez-la à `inject_i` dans `cpu_wrapper`.
   - Dans `WardRV_fsm`, une impulsion sur le bit 0 inverse le bit 2 du compteur de programme (`pc_r`).
   - Sur la carte (bitstream avec le debug, `emu_ng_medium_soc1_wardrv_fsm_fault_debug`, voir le README du SoC pour OpenOCD) : `picosoc_inject_cpu 0 0x1`. Que deviennent les lignes `Loop` ?

   > [!IMPORTANT]
   > Le JTAG et le terminal utilisent les mêmes broches de TP2 et le même câble : on ne peut pas lire les lignes `Loop` pendant qu'OpenOCD tourne. Pour injecter : S5 S6 à `10`, `tools/openocd/openocd.sh ft232r`, puis dans `telnet localhost 4444` la commande `picosoc_inject_cpu ...` ; quittez OpenOCD (`shutdown`), repassez S5 S6 à `00` et relancez `tools/uart/uart.sh /dev/ttyUSB0 9600`. Le SoC continue de tourner pendant ce temps (les LEDs LD9 à LD11 du superviseur restent visibles).

2. **Registres protégés par parité** : remplacez chaque registre du cœur relevé au labo03 (hors banc de registres, debug et CSR) par une instance de `safety_dff` avec `SAFETY_ALGO => USE_PARITY_EVEN`.
   - `safety_dff` écrit `data_i` quand `we_i = '1'` : pour chaque registre, branchez sa valeur suivante (`<registre>_next`) et sa condition d'écriture (`<registre>_we`, ou `'1'` pour un registre écrit à chaque cycle).
   - Un registre d'un type énuméré (l'état de la machine à états) doit être converti en vecteur pour être stocké. Codez les états de `state_r` en binaire sur 3 bits, dans l'ordre de leur déclaration : `S_RESET` = 0x0, `S_FETCH` = 0x1, `S_DECODE` = 0x2, `S_EXECUTE` = 0x3, `S_BRANCH_DECISION` = 0x4, `S_MEMORY` = 0x5, `S_WRITEBACK` = 0x6, `S_TRAP` = 0x7, et dressez le tableau des distances de Hamming entre chaque paire d'états.
   - `safety_dff` démarre au reset avec la valeur 0 codée : vérifiez que c'est bien la valeur de reset de chaque registre (adresse de reset du SoC, premier état de la machine à états).
   - Ajoutez à votre `safety_dff` (labo02) une entrée d'injection `inject_i` de 3 bits, à `"000"` par défaut, qui inverse un bit du mot codé mémorisé : avec la parité, le bit 0 inverse un bit de la donnée. L'injection de l'étape 1 passe maintenant par l'instance du compteur de programme : elle inverse le bit 2 de `pc_r`.

3. **Signaux d'erreur** : le processeur fait sortir deux signaux, calculés à partir des `error_detected_o` et `error_corrected_o` de ses registres protégés :
   - `error_corrected` : le OU des `error_corrected_o` (erreurs corrigées) ;
   - `error_uncorrected` : le OU, **registre par registre**, de `error_detected_o and not error_corrected_o` (erreurs détectées et non corrigées) ;
   - deux nouveaux ports de sortie du cœur (`WardRV_fsm`), puis de `sbi_WardRV_fsm`, puis de `cpu_wrapper` ;
   - dans `cpu_safety` du SoC, avec `SAFETY = "none"`, le bit `PICOSOC_SUPERVISOR_GIC_CPU0_VS_CPU1` de `diff_o` vaut `error_uncorrected` : seule une erreur **non corrigée** est signalée au superviseur, qui fait alors un reset du SoC USER.

4. **Registres TMR** : passez les registres protégés en `SAFETY_ALGO => USE_TMR`.
   - Les bits 0 et 1 de l'entrée d'injection du processeur inversent maintenant le bit 2 de **la copie 0 ou 1** du compteur de programme : complétez `inject_i` de `safety_dff` pour le TMR (bit `k` vers la copie `k` ; la copie 2 n'est pas injectée, bit 2 de `inject_i` à `'0'`).

5. **Simulation** (avec la parité, puis avec le TMR) : le comportement du processeur ne doit pas changer.

   ```bash
   make sim_soc1_wardrv_fsm_fault_c_user_loop_sequence   # l'application de référence
   make sim_soc1_wardrv_fsm_fault_c_test_uart            # et les autres tests d'intégration sim_soc1_wardrv_fsm_fault_c_test_*
   ```

   Injection dans le processeur pendant l'application de référence :

   ```bash
   make sim_soc1_wardrv_fsm_fault_c_user_loop_inject_cpu_pc   # inject_i(0) de la copie 0, par le TAP d'injection
   ```

   Après 2 lignes `Loop`, le banc de test passe les broches de TP2 en JTAG, écrit le registre INJECT (`picosoc_inject_cpu 0 0x1`), puis revient à l'UART et vérifie que les lignes `Loop` continuent sans reset du superviseur. Avec la parité, la cible doit échouer (reset du superviseur, visible dans les chronogrammes) ; avec le TMR, elle doit passer.

6. **Synthèse et évaluation** (avec la parité, puis avec le TMR) : générez le bitstream (`make emu_ng_medium_soc1_wardrv_fsm_fault`) et relevez les ressources (LUT, DFF) et la fréquence maximale, comme au labo03.

7. **Validation sur la carte** (bitstream avec le debug) :
   - parité : après `picosoc_inject_cpu 0 0x1`, le superviseur fait un reset du SoC USER (LD9 à LD11) et les lignes `Loop` repartent de 0 ;
   - TMR : l'application de référence affiche la même suite de lignes `Loop` qu'au labo03, y compris après `picosoc_inject_cpu 0 0x1` (une copie fausse), sans reset du superviseur. Et avec `picosoc_inject_cpu 0 0x3` (deux copies fausses en même temps) ?

### Questions

1. Effet de l'injection sur le compteur de programme : sans protection, avec la parité, avec le TMR (une puis deux copies fausses).
2. Liste des registres protégés, avec leur taille : combien de bascules la parité et le TMR ajoutent-ils ?
3. Tableau des distances de Hamming entre les états de `state_r` (étape 2) : vers quels états un SEU peut-il faire passer la machine à états depuis chaque état ? Donnez deux sauts dangereux et leur effet. Quelle distance minimale entre les codes faudrait-il pour détecter un SEU, puis pour le corriger ?
4. Surcoût en surface (LUT, DFF) et impact sur $F_{\max}$ de la parité et du TMR, par rapport aux résultats de référence du labo03. Expliquez l'impact sur la fréquence.
5. Avec deux copies fausses du même bit, que valent `error_detected_o` et `error_corrected_o` du registre ? Le superviseur est-il prévenu ? Que devient le programme ?
6. Avec la parité, une erreur dans un registre qui sera réécrit avant d'être consommé provoque-t-elle un reset ? À l'aide de votre tableau de production et de consommation (labo03), donnez des exemples (registre, état). Comment ne signaler une erreur que lorsque le registre est réellement consommé ?
7. Pourquoi calculer `error_uncorrected` registre par registre, plutôt que `(OU des error_detected_o) and not (OU des error_corrected_o)` ? Donnez un cas où les deux diffèrent.
8. Quels éléments mémorisants du processeur restent sans protection après ce labo ?

---

## labo05 : CPU – Banc de registres ECC et Scrubbing

Dans ce laboratoire, vous protégez **le banc de registres du processeur WardRV** (`x1` à `x31`) par le code ECC (SEC-DED) de votre Safety Package (labo02), puis vous ajoutez un balayage actif (*scrubbing*) qui répare les erreurs avant qu'elles ne s'accumulent.

### Mise en place

1. Placez-vous dans le dossier `labo05` et exécutez le script d'initialisation : il copie le SoC et le processeur du labo04, avec leurs bibliothèques **fusesoc**.

   ```bash
   cd labo05
   ./init.sh
   ```

2. Le banc de registres est dans `asylum-processor-WardRV/hdl/fsm/WardRV_fsm_regfile.vhd` : une RAM `ram_2r1w` de 32 mots de 32 bits, avec deux ports de lecture asynchrones (`rs1`, `rs2`) et un port d'écriture (`rd`). `x0` n'est jamais lu (il vaut toujours 0).

   **Tout le travail de ce labo se fait dans ce module** : codage, décodage, injection et *scrubber*. Ajoutez à son entité les ports dont il a besoin (états de la machine à états, injection, signaux d'erreur) et reliez-les dans `WardRV_fsm.vhd`.

3. **Lecture et consommation** : les adresses `rs1` et `rs2` viennent du registre d'instruction, la RAM est donc lue dès `S_DECODE`. La donnée lue n'est **consommée** que plus tard :
   - en `S_EXECUTE` (opérandes de l'ALU) ;
   - en `S_BRANCH_DECISION` (comparaison d'un branchement) ;
   - en `S_MEMORY` (donnée d'un *store*), pendant tout l'accès mémoire.

   Dans les autres états, personne n'utilise la sortie de la RAM. En `S_FETCH`, les adresses sont encore celles de l'instruction précédente. Comme pour la parité du labo04, une erreur ne compte que si la donnée est consommée.

### Travail demandé

1. **Banc de registres ECC** :
   - la RAM stocke des mots codés de `encoded_size(32, USE_ECC)` bits ;
   - le mot écrit est codé par `encode`, chacun des deux mots lus est décodé par `decode` ;
   - les deux décodeurs s'ajoutent aux signaux d'erreur du processeur (`error_corrected`, `error_uncorrected`, labo04) : une erreur simple est corrigée sans prévenir le superviseur, une erreur double est signalée (`diff_o`) et le superviseur fait un reset du SoC USER ;
   - l'erreur d'un décodeur ne compte que si son port lit (`rs1_re_i`, `rs2_re_i`) **et** si la donnée est consommée dans l'état courant (voir la mise en place) ;
   - décodez au moment de la consommation : un registre qui mémoriserait en `S_DECODE` le mot décodé ne serait pas protégé jusqu'à `S_MEMORY`.

2. **Injection d'erreur** : implémentez l'injection par les bits 2 et 3 de l'entrée d'injection du processeur : chacun inverse un bit différent du **prochain mot codé écrit** dans le banc de registres (la RAM ne permet pas d'inverser un bit déjà mémorisé).
   - `picosoc_inject_cpu <processeur> 0x8` (bit 3) injecte une **erreur simple** ; `picosoc_inject_cpu <processeur> 0xC` (bits 2 et 3, dans le même cycle) une **erreur double** dans le même mot.
   - Une impulsion ne dure qu'un cycle : mémorisez les demandes jusqu'à cette écriture.
   - Sans scrubbing, l'erreur reste dans la RAM jusqu'à la prochaine écriture du registre, et elle est corrigée à chaque lecture. Que se passe-t-il si une deuxième erreur touche le même mot entre-temps ?

3. **Scrubbing** : une erreur corrigée à la lecture reste dans la RAM. Le *scrubber* parcourt le banc de registres (`x1` à `x31`), relit chaque mot et réécrit le mot corrigé quand `decode` a corrigé une erreur.
   - Relevez dans la machine à états de `WardRV_fsm` les états où le processeur ne consomme pas de donnée lue et n'écrit pas dans le banc de registres. Le *scrubber* y emprunte un port de lecture ou le port d'écriture sans gêner l'instruction en cours.
   - Utilisez **deux de ces états consécutifs** : dans le premier, le *scrubber* lit et décode le registre pointé (un port de lecture, à l'adresse du *scrubber*), et mémorise le mot corrigé ; dans le second, il le réécrit si une erreur a été corrigée (port d'écriture), puis il passe au registre suivant.

4. **Simulation** : le comportement du processeur ne doit pas changer.

   ```bash
   make sim_soc1_wardrv_fsm_fault_c_user_loop_sequence   # l'application de référence
   make sim_soc1_wardrv_fsm_fault_c_test_uart            # et les autres tests d'intégration sim_soc1_wardrv_fsm_fault_c_test_*
   ```

   Injection dans le banc de registres pendant l'application de référence :

   ```bash
   make sim_soc1_wardrv_fsm_fault_c_user_loop_inject_cpu_regfile_single   # erreur simple : inject_i(3) de la copie 0 (picosoc_inject_cpu 0 0x8)
   make sim_soc1_wardrv_fsm_fault_c_user_loop_inject_cpu_regfile_double   # erreur double : inject_i(3) et inject_i(2) (picosoc_inject_cpu 0 0xC)
   ```

   - `_single` doit passer (erreur simple corrigée, sans reset) : observez dans les chronogrammes le mot faux écrit dans la RAM, puis sa réparation par le *scrubber*.
   - `_double` doit échouer : l'erreur double est détectée et non corrigée, le superviseur fait un reset du SoC USER. Qui la détecte en premier : une lecture du programme ou le *scrubber* ?

   Au démarrage, le contenu de la RAM n'est pas initialisé (`'U'` en simulation) : que lit le *scrubber* dans un registre jamais écrit ? Proposez une solution. Le reset du superviseur ne vide pas non plus la RAM : votre solution traite-t-elle aussi le mot avec une erreur double ?

5. **Synthèse et évaluation** (ECC seul, puis ECC et scrubbing) : ressources (LUT, DFF, RAM) et fréquence maximale, comme au labo03 (`make emu_ng_medium_soc1_wardrv_fsm_fault`).

6. **Validation sur la carte** (bitstream avec le debug) : après `picosoc_inject_cpu 0 0x8`, les lignes `Loop` continuent sans reset du superviseur ; après `picosoc_inject_cpu 0 0xC`, le superviseur fait un reset du SoC USER (LD9 à LD11) et les lignes `Loop` repartent de 0. Le HWLA n'observe que les bus du processeur et `diff`, pas le banc de registres : la réparation par le *scrubber* s'observe en simulation (`sim_soc1_wardrv_fsm_fault_c_user_loop_inject_cpu_regfile_single`).

### Questions

1. Taille du mot codé et surcoût mémoire du banc de registres ECC.
2. Lorsqu'une erreur intervient dans une case du banc de registres, quel est le nombre de cycles d'horloge **minimum** et **maximum** avant sa correction effective par le *scrubber* ?
3. Pourquoi le *scrubbing* est-il nécessaire alors que chaque lecture corrige déjà l'erreur ?
4. La RAM est lue dès `S_DECODE`, mais la donnée est consommée en `S_EXECUTE`, `S_BRANCH_DECISION` et `S_MEMORY`. Pourquoi les signaux d'erreur des décodeurs sont-ils pris dans ces états et pas en `S_DECODE` ? Donnez un cas de fausse alarme et un cas d'erreur manquée si on se trompe d'état.
5. Erreur double (`0xC`) : qui la détecte, que fait le superviseur, et que devient le mot faux après le reset du SoC USER ?
6. Surcoût en surface (LUT, DFF, RAM) et impact sur $F_{\max}$ de l'ECC et du *scrubber*, par rapport aux labos 03 et 04.
7. Quels éléments mémorisants du processeur restent sans protection après ce labo ?

---

## labo06 : SoC USER – Lock-Step

Dans ce laboratoire, la protection est portée au niveau système : le processeur du SoC USER est **dupliqué**, la seconde copie s'exécute avec quelques cycles de retard, et leurs sorties sont comparées en permanence (*lock-step*). Vous écrivez ce mode dans le module `cpu_safety` du SoC (configuration `soc2`).

![picosoc-cpu_safety-lock_step.png](https://raw.githubusercontent.com/deuskane/asylum-soc-picosoc/refs/heads/main/doc/picosoc-cpu_safety-lock_step.png)

### Mise en place

1. Placez-vous dans le dossier `labo06` et exécutez le script d'initialisation : il copie le SoC et le processeur du labo05, avec leurs bibliothèques **fusesoc**.

   ```bash
   cd labo06
   ./init.sh
   ```

2. Dans `asylum-soc-picosoc/hdl/cpu_safety.vhd`, le mode `SAFETY = "lock-step"` (bloc `gen_lock_step`) est vide : il s'arrête sur une assertion `not implemented`. Le commentaire au-dessus du bloc donne la spécification ; le mode `SAFETY = "none"` (bloc `gen_none`) sert de modèle pour instancier un processeur.

3. Les cibles de la configuration `soc2` commencent par `_` (elles échouent tant que le lock-step n'est pas écrit) :

   | Cible | Rôle |
   |---|---|
   | `_sim_soc2_wardrv_fsm_fault_c_user_loop` | simulation : application de référence, puis injection de faute |
   | `_emu_ng_medium_soc2_wardrv_fsm_fault` | bitstream de la carte |
   | `_emu_ng_medium_soc2_wardrv_fsm_fault_debug` | bitstream de la carte avec le debug (OpenOCD, HWLA, injection par JTAG) |

### Travail demandé

1. **Lock-step dans `cpu_safety`** :
   - deux copies du processeur (`cpu_wrapper`) ; la copie 0 pilote les sorties de `cpu_safety` ;
   - la copie 1 s'exécute `LOCK_STEP_DEPTH` cycles après la copie 0 : ses entrées sont celles de la copie 0 retardées par `LOCK_STEP_DEPTH` registres ;
   - les sorties de la copie 0, retardées elles aussi, sont comparées aux sorties de la copie 1 : une différence met à `1` le bit `PICOSOC_SUPERVISOR_GIC_CPU0_VS_CPU1` de `diff_o` jusqu'au reset ;
   - les erreurs non corrigées de chaque copie (`error_uncorrected`, labo04) s'ajoutent à ce bit ;
   - injection : `inject_error_i(i)` inverse un bit de l'instruction de la copie `i` (comme dans `gen_none`), et les 4 bits de la copie `i` de `inject_cpu_i` vont à l'entrée `inject_i` de son `cpu_wrapper`.

2. **Simulation** :

   ```bash
   make _sim_soc2_wardrv_fsm_fault_c_user_loop
   ```

   Le scénario `sequence` vérifie que l'application de référence fonctionne ; le scénario `fault_lock_step` injecte une faute dans chaque copie et vérifie que le superviseur la voit et fait un reset du SoC USER. Dans les chronogrammes, mesurez le nombre de cycles entre l'injection et la levée de `diff_o`.

3. **Synthèse et évaluation** : générez le bitstream (`make _emu_ng_medium_soc2_wardrv_fsm_fault`) et relevez les ressources (LUT, DFF, RAM) et la fréquence maximale.

4. **Validation sur la carte** :
   - S8 (copie 0) puis S9 (copie 1) : le superviseur fait un reset du SoC USER (LD9 à LD11) et les lignes `Loop` repartent de 0 ;
   - avec le debug (`_emu_ng_medium_soc2_wardrv_fsm_fault_debug`) : injection dans le processeur de la copie 1 et capture du HWLA (`picosoc_hwla_dump`), qui se déclenche sur l'injection et enregistre `diff` :
     - `picosoc_inject_cpu 1 0x1` (une copie du compteur de programme) : `diff` se lève-t-il ?
     - `picosoc_inject_cpu 1 0x3` (deux copies du compteur de programme) : relevez le délai entre l'injection et la levée de `diff`. Recommencez plusieurs fois : la faute est-elle toujours détectée ?

### Questions

1. À quoi sert le paramètre générique `LOCK_STEP_DEPTH` ? Quelle valeur faut-il lui attribuer entre **0**, **2** et **10** ? Justifiez votre choix.
2. Délai entre l'injection et la détection, en simulation et sur la carte (HWLA). De quoi dépend-il ?
3. Pourquoi `picosoc_inject_cpu 1 0x1` ne lève-t-il pas `diff`, alors que `picosoc_inject_cpu 1 0x3` est détecté ? Pourquoi `0x3` n'est-il pas détecté à chaque fois ? Qu'apporte le lock-step à un processeur déjà durci ?
4. Une faute qui ne modifie aucune sortie du processeur est-elle détectée ? Donnez un exemple.
5. Le lock-step détecte, mais ne corrige pas : que fait le superviseur ? Que perd l'application ?
6. Surcoût en surface (LUT, DFF, RAM) et impact sur $F_{\max}$ par rapport aux labos précédents.

---

## labo07 : SoC USER – TMR

Dans ce dernier laboratoire, le processeur du SoC USER est **triplé** : les trois copies reçoivent les mêmes entrées au même cycle, et chaque sortie de `cpu_safety` est le vote majoritaire des trois copies. Vous écrivez ce mode dans le module `cpu_safety` du SoC (configuration `soc3`).

![picosoc-cpu_safety-TMR.png](https://raw.githubusercontent.com/deuskane/asylum-soc-picosoc/refs/heads/main/doc/picosoc-cpu_safety-TMR.png)

### Mise en place

1. Placez-vous dans le dossier `labo07` et exécutez le script d'initialisation : il copie le SoC (avec votre lock-step) et le processeur du labo06.

   ```bash
   cd labo07
   ./init.sh
   ```

2. Dans `asylum-soc-picosoc/hdl/cpu_safety.vhd`, le mode `SAFETY = "tmr"` (bloc `gen_tmr`) est vide : il s'arrête sur une assertion `not implemented`. Le commentaire au-dessus du bloc donne la spécification.

3. Le superviseur de la configuration `soc3` est compilé avec `-DSAFETY_TMR` (`esw/system/supervisor.c`) : il masque une première erreur, et fait un reset du SoC USER à la suivante.

4. Les cibles de la configuration `soc3` commencent par `_` (elles échouent tant que le TMR n'est pas écrit) :

   | Cible | Rôle |
   |---|---|
   | `_sim_soc3_wardrv_fsm_fault_c_user_loop` | simulation : application de référence, puis injections de fautes |
   | `_emu_ng_medium_soc3_wardrv_fsm_fault` | bitstream de la carte |
   | `_emu_ng_medium_soc3_wardrv_fsm_fault_debug` | bitstream de la carte avec le debug (OpenOCD, HWLA, injection par JTAG) |

### Travail demandé

1. **TMR dans `cpu_safety`** :
   - trois copies du processeur (`cpu_wrapper`), avec les mêmes entrées au même cycle ;
   - chaque sortie de `cpu_safety` est le vote majoritaire, bit à bit, des sorties des trois copies (vous pouvez utiliser le TMR de votre Safety Package) ;
   - `diff_o` : la copie `i` est comparée à la copie `i+1 mod 3`, et chaque différence met à `1` son bit (`PICOSOC_SUPERVISOR_GIC_CPU0_VS_CPU1`, `_CPU1_VS_CPU2`, `_CPU2_VS_CPU0`) jusqu'au reset ;
   - les erreurs non corrigées de la copie `i` (`error_uncorrected`, labo04) s'ajoutent aux deux bits de `diff_o` qui concernent cette copie ;
   - injection : comme au labo06, pour les trois copies.

2. **Simulation** :

   ```bash
   make _sim_soc3_wardrv_fsm_fault_c_user_loop
   ```

   Le scénario `fault_tmr` injecte une faute dans la copie 0 (votée, le programme continue), puis dans la copie 1 (seconde erreur : reset du SoC USER), puis dans la copie 2, puis dans la copie 0.

3. **Synthèse et évaluation** : générez le bitstream (`make _emu_ng_medium_soc3_wardrv_fsm_fault`) et relevez les ressources (LUT, DFF, RAM) et la fréquence maximale.

4. **Validation sur la carte** :
   - S8 : les lignes `Loop` continuent, sans reset ; puis S9 : le superviseur fait un reset du SoC USER (LD9 à LD11) ;
   - avec le debug (`_emu_ng_medium_soc3_wardrv_fsm_fault_debug`) : `picosoc_inject_cpu <copie> 0x1`, puis `picosoc_inject_cpu <copie> 0x3`, et capture du HWLA : quels bits de `diff` se lèvent dans chaque cas, pour une faute dans chaque copie ?

### Questions

1. Pourquoi le superviseur ne fait-il pas de reset à la première erreur ? Pourquoi en fait-il un à la seconde ?
2. Après une première erreur votée, que devient la copie fautive ? Le système est-il encore protégé ? Comment pourrait-on la resynchroniser sans reset ?
3. Le voteur lui-même est-il protégé ? Que se passe-t-il pour une faute dans le voteur ?
4. Surcoût en surface (LUT, DFF, RAM) et impact sur $F_{\max}$ par rapport au lock-step et aux labos précédents.
5. **Synthèse des labos** : tableau comparatif des configurations (labo03 sans protection, labo04 registres parité / TMR, labo05 banc de registres ECC, labo06 lock-step, labo07 TMR) : LUT, DFF, RAM, $F_{\max}$, erreurs détectées, erreurs corrigées, disponibilité de l'application (reset ou non).

