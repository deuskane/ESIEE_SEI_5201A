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

Dans ces séances de TP, vous rendez tolérant aux fautes un System-on-Chip (SoC) académique, pour une application spatiale.

Ce SoC, **PicoSoC**, est construit autour du processeur RISC-V **WardRV** (RV32I) et de périphériques (GPIO, UART, SPI, I2C, PWM, timer...). Le **SoC USER** exécute l'application ; le **SoC superviseur** le surveille et le réinitialise en cas d'erreur.

![labo-preambule.png](doc/ressources/labo-preambule.png)

Les travaux pratiques sont réparties en 7 labos :

| Étape | Labo | Ce que vous modifiez |
|---|---|---|
| Prise en main de l'environnement | *labo01* | un circuit simple, sous Impulse |
| Implémentation d'une bibliothèqe de sûreté | *labo02* | votre bibliothèque `safety_pkg` (parité, TMR, ECC) |
| Étude du SoC et du superviseur | *labo03* | rien : analyse du SoC et résultats de référence |
| Sûreté dans le processeur | *labo04*, *labo05* | WardRV : registres protégés (parité, puis TMR), puis banc de registres ECC avec *scrubbing* |
| Sûreté au niveau du SoC | *labo06*, *labo07* | `cpu_safety` : duplication (lock-step), puis triplication (TMR) du CPU |

> [!IMPORTANT]
> Les premiers labos sont dirigistes ; la difficulté et l'autonomie requise sont croissantes.

---

### Évaluation

**Livraison** : une archive avec votre rapport en PDF et vos sources modifiées.

**Rapport** : une dizaine de pages, avec les sections suivantes.

> [!IMPORTANT]
> Vous pouvez utiliser l'IA pour générer votre rapport, mais précisez-le explicitement dans l'introduction.

| Section | Contenu |
|---|---|
| Introduction | les enjeux d'un circuit numérique pour une application spatiale (radiations, SEE, SEU, SEL) |
| Outils et environnement | la prise en main d'Impulse et du flot NanoXplore, les difficultés rencontrées ; questions du labo01 |
| Safety Package | la bibliothèque de protection ; questions du labo02 |
| Étude du SoC et du superviseur | questions du labo03, dont les 4 questions d'analyse d'impact d'un SEE (**obligatoires**) |
| CPU durci : registres | vos modifications du processeur ; questions du labo04 |
| CPU durci : banc de registres | vos modifications du banc de registres ; questions du labo05 |
| SoC USER Lock-Step | vos modifications de `cpu_safety` ; questions du labo06 |
| SoC USER TMR | vos modifications de `cpu_safety` ; questions 1 à 4 du labo07 |
| Conclusion | le tableau de synthèse des labos (question 5 du labo07) ; une comparaison globale des architectures (facilité de mise en œuvre, surcoût en surface, impact sur la fréquence) |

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
- **openocd** (0.12, par exemple xPack OpenOCD) et **gdb** RISC-V (`riscv-none-elf-gdb`) : debug du processeur sur la carte par JTAG ;
- **python3** : `hwla2vcd.py`, qui reconstruit les captures de l'analyseur logique embarqué (HWLA) ;
- **gtkwave** : visualisation des chronogrammes (simulations, captures du HWLA).

<!--
> [!IMPORTANT]
> Accès sans `sudo` aux câbles FTDI du SoC (câble USB-UART et JTAG, à partir du labo03) : une seule fois, après le labo02 (qui récupère le SoC), lancez `labo02/asylum-soc-picosoc/tools/udev/install.sh`, puis fermez et rouvrez la session.

> [!WARNING]
> Le port série de la carte (câble USB-UART) passe par la machine virtuelle : configurez son contrôleur USB en **USB 2.0 (EHCI)** ou **USB 3.0 (xHCI)**. Avec le contrôleur USB 1.1, des morceaux entiers des messages de la carte sont perdus.
-->

---

### Environnement matériel

Ce TP utilise la carte de développement DK625 intégrant un FPGA rad-hard NX1H35S de la société NanoXplore (35K LUTs).

![image](doc/ressources/Devkit_ng_medium.jpg)

---

### Documentation

| Documentation | Lien |
|---------------|------|
| SoC | [PicoSoC](https://github.com/deuskane/asylum-soc-picosoc/tree/student) |
| CPU | [WardRV 1.5.0](https://github.com/deuskane/asylum-processor-WardRV/tree/asylum-processor-WardRV-1.5.0) (la version du TP) |
| Jeu d'instructions | [The RISC-V Instruction Set Manual](https://github.com/riscv/riscv-isa-manual/releases) |
| Devkit | [NanoXplore_NX1H35S_DevKitV3_User_Guide](https://files.nanoxplore.com/f/79d605999def475da0ec/) |
| Schematics | [NanoXplore_NX1H35S_DevKitV3_Schematics](https://files.nanoxplore.com/f/c5dcf72c018e44939a2f) |
| NG-MEDIUM | [NanoXplore NX1H35AS Datasheet](https://files.nanoxplore.com/f/5ad5e8a333654fb2ac76) |

Une copie des documents NanoXplore est disponible dans `doc/NG_MEDIUM` (schémas de la carte : `DK625 Board V3.pdf`).

---

### Sources

Les sources de la formation sont hébergées sur le dépôt Git principal.
Pour récupérer l'environnement de travail :

```bash
git clone https://github.com/deuskane/ESIEE_SEI_5201A.git
```

---

## labo01 : Prise en main de l'outil Impulse

Vous prenez en main l'environnement **Impulse** de NanoXplore sur un circuit très simple, où les interrupteurs de la carte commandent ses LEDs, en déroulant tout le flot FPGA : VHDL, synthèse, affectation des E/S, placement, routage, bitstream et programmation de la carte.

### Spécification

![image](doc/ressources/labo-labo01.png)

| Port | Direction | Type | Fonction |
|---|---|---|---|
| `switch_i` | entrée | `std_logic_vector(5 downto 0)` | interrupteurs S1 à S6 |
| `led_n_o` | sortie | `std_logic_vector(7 downto 0)` | LEDs LD1 à LD8, **actives à l'état bas** |

`led_n_o(5 downto 0)` est l'inverse de `switch_i(5 downto 0)` ; `led_n_o(7 downto 6)` est forcé à `0` : LD7 et LD8 restent allumées.

### Travail demandé

1. **VHDL** : dans `labo01/src/labo01.vhd`, déclarez les ports de l'entité `labo01` et décrivez son architecture.

2. **Projet Impulse** : lancez Impulse dans un répertoire `build`, puis créez un projet (*Create New Project* ou *File > Project*) et sauvegardez-le (*File > Save Project*) :

   ```bash
   cd labo01
   mkdir build
   cd build
   impulse
   ```

   | Onglet | Réglages |
   |---|---|
   | 1. Set Project Information | Project Name `labo01`, Path : le chemin absolu de `labo01/build` (*Browse...*) |
   | 2. Add Sources | `labo01/src/labo01.vhd`, Top Cell Name `labo01`, Top Cell Library `work` |
   | 3. Add Constraints | rien |
   | 4. Select Devices | Device `NG-MEDIUM`, Package `LGA-625` |
   | 5. Project Summary | vérifiez, puis **Finish** |

   La fenêtre principale contient les sources (*Project*), les étapes du flot (*Flow Navigator* : SYNTHESIS, PLACE, ROUTE, BITSTREAM) et une console Python ; chaque action est enregistrée en Python dans `Transcript.py`.

   ![image](doc/ressources/labo-impulse_starting.png)
   ![image](doc/ressources/labo-impulse_project_1.png)
   ![image](doc/ressources/labo-impulse_project_2.png)
   ![image](doc/ressources/labo-impulse_project_4.png)
   ![image](doc/ressources/labo-impulse_project_5.png)
   ![image](doc/ressources/labo-impulse_work.png)

3. **Synthèse** : lancez *SYNTHESIS* et corrigez `labo01.vhd` jusqu'à ce qu'elle passe sans erreur.

4. **Affectation des E/S** (onglet *I/O*) : affectez les broches, réglez la tension des bancs (imposée par la carte, *DevKit User Guide* § 3.3.2 : IOB0 et IOB1 à 3.3V, IOB10 à 1.8V), exportez la configuration dans `labo01/src/pads.py` et sauvegardez le projet.

   | HDL Name | FPGA Name | PCB Name | | HDL Name | FPGA Name | PCB Name |
   |---|---|---|---|---|---|---|
   | led_n_o[0] | IOB0_D01P | LD1 | | switch_i[0] | IOB10_D09P | S1 |
   | led_n_o[1] | IOB0_D03N | LD2 | | switch_i[1] | IOB10_D03P | S2 |
   | led_n_o[2] | IOB0_D03P | LD3 | | switch_i[2] | IOB10_D03N | S3 |
   | led_n_o[3] | IOB1_D05N | LD4 | | switch_i[3] | IOB10_D04P | S4 |
   | led_n_o[4] | IOB1_D05P | LD5 | | switch_i[4] | IOB10_D09N | S5 |
   | led_n_o[5] | IOB1_D06N | LD6 | | switch_i[5] | IOB10_D04N | S6 |
   | led_n_o[6] | IOB1_D06P | LD7 | | | | |
   | led_n_o[7] | IOB1_D02N | LD8 | | | | |

5. **Place, Route, Bitstream** : lancez-les dans l'ordre. Le rapport des ressources (menu *Reports*) doit ressembler à celui-ci :

   ![image](doc/ressources/labo01_instances.png)

6. **Carte** : programmez le bitstream (`nxbase2 labo01.nxb` dans `labo01/build/nxmap`), puis vérifiez les LEDs pour chaque position des interrupteurs.

> [!TIP]
> Si Impulse refuse de démarrer à cause de la licence, relancez le serveur de licences avec `scripts/license_restart.sh`.

### Questions

1. Combien de LUTs et de DFFs votre circuit utilise-t-il ? Justifiez ces nombres à partir de votre code VHDL.
2. Les interrupteurs sont sur un banc à 1.8V, les LEDs sur des bancs à 3.3V. Comment un interrupteur à 1.8V peut-il piloter une LED à 3.3V ?

---

## labo02 : Safety Package

Vous concevez et validez `safety_pkg`, une bibliothèque VHDL qui protège un mot de données contre les inversions de bits (SEU). Vous la réutiliserez dans les labos suivants.

![labo02](doc/ressources/labo-labo02.png)

### Mise en place

```bash
cd labo02
./init.sh        # récupère le SoC (asylum-soc-picosoc, branche student) pour le labo03, déclare asylum-cores dans fusesoc
cd safety_pkg
make help        # variables, règles et cibles
```

`safety_pkg.core` décrit l'IP pour [fusesoc](https://github.com/olofk/fusesoc) (sources, dépendances, cibles de simulation et de synthèse) ; le `Makefile` encapsule ses appels.

| Fichier | Rôle |
|---|---|
| `hdl/safety_pkg.vhd` | déclaration du package (API) : **ne pas modifier** |
| `hdl/safety_pkg_body.vhd` | corps du package : **à compléter** (il importe `logic_pkg` et `math_pkg` de la bibliothèque `asylum`, facultatifs : les opérateurs de VHDL-2008 suffisent) |
| `hdl/safety_enc.vhd`, `hdl/safety_dec.vhd` | encodeur et décodeur, construits avec `encode` et `decode` |
| `hdl/safety_dff.vhd` | registre protégé : encodeur, registre, décodeur (son générique `SELF_REFRESH` reste à `false` dans ce TP) |
| `sim/tb_safety_*.vhd` | un banc de test par schéma de protection (fournis) |
| `syn/top_safety_dff.vhd` | top de synthèse : un registre protégé de `WIDTH` bits, entrées et sorties registrées |

### Spécification

| Schéma | Type (surcharge) | Générique (`safety_algo_t`) | Taille encodée pour `n` bits |
|---|---|---|---|
| Aucune protection | `SAFETY_NONE` | `USE_NONE` | `n` |
| Parité paire | `SAFETY_PARITY_EVEN` | `USE_PARITY_EVEN` | `n + 1` |
| Parité impaire | `SAFETY_PARITY_ODD` | `USE_PARITY_ODD` | `n + 1` |
| TMR : triplication et vote majoritaire | `SAFETY_TMR` | `USE_TMR` | `3n` |
| ECC : code de Hamming étendu (SEC-DED) | `SAFETY_ECC` | `USE_ECC` | `n + r + 1`, `r` le plus petit entier tel que $2^r \ge n + r + 1$ |

Les fonctions sont **surchargées** sur le type de chaque schéma (par exemple `encode(data, SAFETY_TMR)`) ; les entités (`safety_enc`, `safety_dec`, `safety_dff`) choisissent le schéma par leur générique `SAFETY_ALGO`.

- `encoded_size(data_len, safety)` : taille du mot codé d'une donnée de `data_len` bits ;
- `decoded_size(data_len, safety)` : l'inverse, taille de la donnée d'un mot codé de `data_len` bits (appelée seulement avec une taille donnée par `encoded_size`) ;
- `encode(data, safety)` : la donnée avec ses bits de redondance ;
- `decode(data_enc, safety)` : la donnée, corrigée si possible, avec `error_detected` (une erreur, corrigée ou non) et `error_corrected` (`decode` l'a corrigée). En TMR, toute différence entre les copies donne `error_detected = error_corrected = 1`, même quand le vote se trompe (deux copies fausses sur le même bit). Les procédures `decode`, utilisées par `safety_dec`, appellent la fonction : elles sont déjà écrites.

Format du mot codé (voir le schéma) : en parité, le bit de parité est en poids fort (`parité & data`), et le mot codé a un nombre pair (paire) ou impair (impaire) de bits à `1` ; en TMR, `data & data & data`, décodé par un vote bit à bit ; en ECC, l'ordre des bits est libre si `encode` et `decode` sont cohérents.

### Travail demandé

Le schéma *None* est déjà écrit. Pour les autres, les fonctions marquées `-- TODO` s'arrêtent sur une assertion (par exemple `encode SAFETY_PARITY_EVEN : TODO`) : complétez-les dans l'ordre du tableau, en validant chacune par sa simulation. Chaque banc de test encode une donnée de 4 bits, injecte 0 à 3 erreurs (0 à 2 en ECC) et vérifie `error_detected`, `error_corrected`, la donnée décodée, `encoded_size` et `decoded_size`.

| Schéma | Simulation | Synthèse (registre protégé de 32 bits) |
|---|---|---|
| None | `make sim_safety_none` (passe déjà) | `make emu_ng_medium_safety_dff_none` |
| Parité paire | `make sim_safety_parity_even` | `make emu_ng_medium_safety_dff_parity_even` |
| Parité impaire | `make sim_safety_parity_odd` | `make emu_ng_medium_safety_dff_parity_odd` |
| TMR | `make sim_safety_tmr` | `make emu_ng_medium_safety_dff_tmr` |
| ECC | `make sim_safety_ecc` | `make emu_ng_medium_safety_dff_ecc` |

`make -k nonreg` lance toutes les simulations, même quand l'une échoue (sans `-k`, `make` s'arrête au premier échec, et `sim_safety_ecc` passe en premier). La synthèse, le placement et le routage utilisent les outils NanoXplore (ceux d'Impulse), appelés par fusesoc. Rapports, dans `build/asylum_utils_safety_1.0.0/emu_ng_medium_safety_dff_<schéma>-nxmap/` :

- utilisation du FPGA : `work/routing/instances.rpt` ;
- timing : `work/routing/general.log` ;
- STA complète : `make sta` dans ce dossier, puis `work/logsPython/Summary_Routed3_{worstcase,typical,bestcase}.timing`.

### Questions

1. **Parité** : avantages et inconvénients de la parité paire par rapport à la parité impaire ?
2. **Comparaison** : tableau des 4 approches (None, Parité, TMR, ECC) pour une donnée de 32 bits : nombre de bits de redondance, nombre d'erreurs détectées « à coup sûr », nombre d'erreurs corrigées « à coup sûr ».
3. **Ressources** : tableau des ressources (LUT, DFF) et de la fréquence maximale ($F_{\max}$) des 5 cibles de synthèse. Commentez.

---

## labo03 : Étude du SoC (USER + Superviseur) et gestion des erreurs

Vous étudiez le SoC **sans protection** (configuration `soc1`) : un processeur WardRV dans le SoC USER, surveillé par un SoC superviseur. Vous observez l'effet d'une faute et mesurez les **résultats de référence** des labos suivants. À partir du labo04, vous modifiez directement les sources du processeur et du SoC ; le Safety Package du labo02 est réutilisé tel quel.

![picosoc-overview.png](https://raw.githubusercontent.com/deuskane/asylum-soc-picosoc/refs/heads/student/doc/picosoc-overview.png)

### Mise en place

```bash
cd labo03
./init.sh                 # copie le SoC du labo02, récupère WardRV (version 1.5.0)
cd asylum-soc-picosoc     # les commandes make et tools/ se lancent ici
make help                 # les cibles du SoC
```

Les `WARNING: Replacing asylum:...` de fusesoc sont normaux : vos copies locales (SoC, WardRV, Safety Package) remplacent celles d'asylum-cores. La version du SoC (`make help`) est 4.8.8.

Le README du SoC (`asylum-soc-picosoc/README.md`) décrit son architecture, ses configurations et ses cibles. Configurations des labos :

| Configuration | Superviseur | Sûreté du SoC USER | Labos |
|---|---|---|---|
| `soc1` | oui | aucune (`SAFETY = "none"`) | labo03 à labo05 |
| `soc2` | oui | Lock-Step (à écrire) | labo06 |
| `soc3` | oui | TMR (à écrire) | labo07 |

### Analyse du SoC

1. **Processeur** : dans `labo03/asylum-processor-WardRV/hdl/fsm` (`sbi_WardRV_fsm.vhd` compris ; le pont `dmem2sbi` de `hdl/bridge` est hors du périmètre), listez les éléments mémorisants, **hors debug** (`WardRV_fsm_debug*`, `WardRV_fsm_trigger.vhd`), **hors CSR** (`WardRV_fsm_csr.vhd`) et hors signaux de simulation (`pending_report_r`) : taille, états où ils sont **produits** (écrits) et **consommés** (leur valeur est utilisée ; « tous » s'ils le sont à chaque cycle), conséquence d'un SEU selon l'état où il survient. 

    
  ![labo03](doc/ressources/labo-labo03.png)

 
2. **Superviseur** (`hdl/PicoSoC_top.vhd`, `hdl/cpu_safety.vhd`, `esw/system/supervisor.c`) : quels signaux du SoC USER observe-t-il (`diff_o` de `cpu_safety`, contrôleur d'interruptions) ? Quelles actions déclenche-t-il ? Que peut-il détecter avec `SAFETY = "none"` ?

### Simulation

```bash
make sim_soc1_wardrv_fsm_fault_c_user_loop_sequence    # l'application de référence
make sim_soc1_wardrv_fsm_fault_c_user_loop_fault_none  # une faute injectée, sans protection
```

L'application de référence (`esw/demo/user_loop.c`) recopie les interrupteurs sur les LEDs et affiche à chaque tour une ligne `Loop <numéro> <nombre pseudo-aléatoire>` (xorwow, en hexadécimal). La suite est la même après chaque reset : `Loop 00000000 0EB70507`, `Loop 00000001 DBF10AA0`... Une ligne fausse ou absente montre une erreur du processeur. Les chronogrammes (`dut.fst`, dans le dossier de build de la cible) s'ouvrent avec `gtkwave`.

### Sur la carte

1. **Câble USB-UART** sur le point de test **TP2** (banc 0, 3,3 V), interrupteurs **S5 et S6 à 0** (UART utilisateur) :

   | TP2 | Signal du SoC | Câble | Couleur |
   |---|---|---|---|
   | 1 | GND | GND | Noir |
   | 2 | RX | TXD | Bleu |
   | 3 | TX | RXD | Vert |
   | 4 | CTS* | RTS | Orange |
   | 5 | RTS* | CTS | Blanc |

   > [!IMPORTANT]
   > Ne branchez pas le VCC du câble.

   ![image](doc/ressources/Devkit_connection_ftdi.jpg)

2. **Bitstream et terminal** :

   ```bash
   make emu_ng_medium_soc1_wardrv_fsm_fault   # synthèse, placement, routage, programmation
   tools/uart/uart.sh /dev/ttyUSB0 9600       # terminal : les lignes Loop
   ```

   Le câble USB-UART est le `/dev/ttyUSB*` qui apparaît quand vous le branchez (`ls /dev/ttyUSB*` avant et après).

3. **Entrées / sorties** :

   | Élément | Rôle |
   |---|---|
   | S1 à S4 | interrupteurs du SoC USER, recopiés sans inversion sur LD4 à LD1 (S1 sur LD4, S4 sur LD1) ; les LEDs sont actives à l'état bas : un interrupteur à 1 éteint sa LED, et LD5 à LD8 (bits à 0) restent allumées |
   | S11 (bouton poussoir) | reset |
   | S8, S9, S10 (boutons poussoirs) | injection d'une faute dans la copie 0, 1 ou 2 du processeur (en `soc1`, une seule copie : S8) |
   | LD9 à LD11 | compteur du superviseur : nombre de resets du SoC USER |

4. **Injection** : appuyez brièvement sur **S8**. Que deviennent les lignes `Loop` et les LEDs LD1 à LD4 ? Le superviseur réagit-il (LD9 à LD11), et pourquoi ? Comment le système revient-il à la normale, et par quelle ligne l'application repart-elle ?

### Résultats de référence

Relevez LUT, DFF et $F_{\max}$ de `soc1`, comme au labo02 : `instances.rpt` et `general.log` dans `build/asylum_soc_PicoSoC_4.8.8/emu_ng_medium_soc1_wardrv_fsm_fault-nxmap/work/routing/` (STA complète : `make sta` dans le dossier de la cible). Ils servent de référence aux labos 04 à 07.

### Questions

1. Éléments mémorisants du processeur (hors debug et CSR) : taille, états de production et de consommation, conséquence d'un SEU.
2. Rôle du superviseur, actions entreprises, et ce qu'il peut détecter en `soc1`.
3. Que se passe-t-il si un SEE touche : un processeur applicatif ; un GPIO du SoC applicatif ; le processeur du superviseur ; un GPIO du superviseur ?
4. Observations de l'injection de faute sur la carte.
5. Résultats de référence : LUT, DFF et $F_{\max}$.

---

## labo04 : CPU – Registres protégés (parité, TMR)

Vous protégez les registres internes du processeur WardRV, d'abord par une parité (détection), puis par un TMR (correction). Une erreur non corrigée est signalée au superviseur, qui fait un reset du SoC USER. Le banc de registres est traité au labo05 ; le debug et les CSR ne sont pas modifiés.

![labo04](doc/ressources/labo-labo04.png)

### Mise en place

```bash
cd labo04
./init.sh               # copie le SoC et WardRV du labo03, déclare dans fusesoc votre WardRV et votre Safety Package
cd asylum-soc-picosoc   # les commandes make et tools/ se lancent ici
```

- Sources du cœur : `labo04/asylum-processor-WardRV/hdl/fsm` (`WardRV_fsm.vhd`, `WardRV_fsm_fetch.vhd`, `WardRV_fsm_memory.vhd`...). Ne modifiez pas le debug (`WardRV_fsm_debug*`, `WardRV_fsm_trigger.vhd`, `hdl/debug`) ni `WardRV_fsm_csr.vhd`.
- Safety Package : ajoutez `asylum:utils:safety` au `depend` du fileset `files_hdl` de `WardRV.core`, et `use asylum.safety_pkg.all;` dans les fichiers concernés.
- Le CPU du superviseur est le même WardRV (même `cpu_wrapper`) : il est durci lui aussi. Ses sorties d'erreur ne sont reliées à rien (avertissements de GHDL normaux), et les surcoûts mesurés comprennent les deux CPU.
- Les instances de `cpu_wrapper` sont des `entity` : le composant `cpu_wrapper` de `PicoSoC_pkg.vhd` n'est pas utilisé, inutile de le mettre à jour.
- Gardez les deux protections, parité et TMR, au choix d'une constante (par exemple dans `WardRV_pkg.vhd`) : vous comparez leurs surcoûts. À la fin du labo, choisissez le **TMR** : les labos suivants partent de ce processeur.

### Travail demandé

1. **Injection** : le TAP d'injection, dernier de la chaîne JTAG, envoie à chaque processeur 4 demandes sur l'entrée `inject_i` de `cpu_wrapper`, encore inutilisée (bits 0 et 1 : ce labo ; bits 2 et 3 : labo05). Une demande est un **niveau** : elle reste active jusqu'à ce que son bit soit remis à 0.
   - Ajoutez une entrée `inject_i` de 4 bits à `WardRV_fsm` et `sbi_WardRV_fsm`, et reliez-la dans `cpu_wrapper`.
   - Tant que `inject_i(0)` vaut 1, le bit 3 de la **sortie** de `pc_r` est inversé ; la valeur mémorisée ne change pas.
   - Sur la carte (`make emu_ng_medium_soc1_wardrv_fsm_fault_debug`), injectez avec `picosoc_inject_cpu 0 0x1`. Que deviennent les lignes `Loop` ?

   Le JTAG et le terminal partagent TP2 et le câble : pas de lignes `Loop` pendant qu'OpenOCD tourne.

   | Étape | Commande |
   |---|---|
   | JTAG | S5 S6 à `10`, puis `tools/openocd/openocd.sh ft232r` |
   | Injection | dans un autre terminal, `telnet localhost 4444`, puis `picosoc_inject_cpu <processeur> <masque>` (`<masque>` : les bits de `inject_i`, `0x1` = bit 0) ; fin de l'injection : `picosoc_inject_cpu <processeur> 0` |
   | Fin | `shutdown` (arrête OpenOCD), S5 S6 à `00`, puis `tools/uart/uart.sh /dev/ttyUSB0 9600` |

2. **Parité** : chaque registre relevé au labo03 devient `safety_enc`, un registre qui mémorise le mot codé, puis `safety_dec` (`SAFETY_ALGO => USE_PARITY_EVEN`). `state_r` est d'un type énuméré : choisissez son codage.
   - L'injection inverse maintenant un bit du **mot codé** de `pc_r`, entre le registre et `safety_dec`, tant que la demande est active : `inject_i(0)` le bit 3, `inject_i(1)` le bit 4.

3. **Signaux d'erreur** : deux nouvelles sorties de `WardRV_fsm`, `sbi_WardRV_fsm` et `cpu_wrapper` (les registres de `WardRV_fsm_fetch.vhd`, `WardRV_fsm_memory.vhd` et `sbi_WardRV_fsm.vhd` remontent leurs erreurs par de nouveaux ports) :
   - `error_corrected` : OU des `error_corrected_o` des décodeurs (le SoC ne l'utilise pas : observez-le dans les chronogrammes) ;
   - `error_uncorrected` : OU, **registre par registre**, de `error_detected_o and not error_corrected_o` ;
   - dans `cpu_safety` (`SAFETY = "none"`), `error_uncorrected` pilote le bit `PICOSOC_SUPERVISOR_GIC_CPU0_VS_CPU1` de `diff_o` ;
   - dans la branche OpenBlaze8 de `cpu_wrapper`, forcez ces deux sorties à `'0'`.

   Que se passe-t-il avec un bit inversé (`0x1`), puis avec deux (`0x3`) ? L'injection est un niveau : l'erreur est encore là après le reset du SoC USER, attendez-vous à plusieurs resets jusqu'à la fin de l'injection.

4. **TMR** : passez en `SAFETY_ALGO => USE_TMR`. `inject_i(0)` inverse le bit 3 du mot codé, `inject_i(1)` le bit 35 (le bit 3 d'une autre copie). Mêmes essais : `0x1`, puis `0x3`.

5. **Vérification** (avec la parité, puis avec le TMR) :

   | Cible `make` | Attendu |
   |---|---|
   | `sim_soc1_wardrv_fsm_fault_c_user_loop_sequence` | la suite de lignes `Loop` du labo03 |
   | `make -k nonreg TARGETS_FILTER=soc1_wardrv_fsm_fault_c_test_` (commande complète) | les 10 tests d'intégration `sim_soc1_wardrv_fsm_fault_c_test_<ip>` passent |
   | `sim_soc1_wardrv_fsm_fault_c_user_loop_inject_cpu_pc` | après 2 lignes `Loop`, le banc de test écrit le masque `0x1`, le maintient 100 µs, puis écrit 0 : qu'observez-vous ? La cible échoue si les lignes `Loop` s'arrêtent, deviennent fausses ou repartent de 0 : à l'étape 1 (sans protection) et avec la parité, c'est le comportement attendu. Pour `0x3` : `fusesoc run --target sim_soc1_wardrv_fsm_fault_c_user_loop_inject_cpu_pc asylum:soc:PicoSoC:4.8.8 --TB_INJECT_CPU=3` |
   | `emu_ng_medium_soc1_wardrv_fsm_fault` | LUT, DFF et $F_{\max}$, relevés comme au labo03 |
   | `emu_ng_medium_soc1_wardrv_fsm_fault_debug` | sur la carte, `0x1` puis `0x3` : reset du SoC USER par le superviseur (LD9 à LD11) ou non ? |

### Questions

1. Effet de l'injection sur `pc_r` : sans protection, avec la parité, avec le TMR (une puis deux copies fausses).
2. Registres protégés et leur taille : combien de bascules la parité et le TMR ajoutent-ils ?
3. Quel codage avez-vous choisi pour `state_r` ? Dressez le tableau des distances de Hamming entre ses états, et donnez deux sauts dangereux et leur effet. Quelle distance minimale faudrait-il pour détecter un SEU, puis pour le corriger ?
4. Surcoût en LUT et DFF, et impact sur $F_{\max}$ de la parité et du TMR, par rapport au labo03. Expliquez l'impact sur la fréquence.
5. Avec deux copies fausses du même bit, que valent `error_detected_o` et `error_corrected_o` ? Le superviseur est-il prévenu ? Que devient le programme ?
6. Avec la parité, une erreur dans un registre réécrit avant d'être consommé provoque-t-elle un reset ? Donnez des exemples (registre, état) à l'aide de votre tableau du labo03. Comment ne signaler que les erreurs consommées ?
7. Pourquoi calculer `error_uncorrected` registre par registre, plutôt que `(OU des error_detected_o) and not (OU des error_corrected_o)` ? Donnez un cas où les deux diffèrent (pensez au labo05 : registres en TMR et banc de registres en ECC).
8. Quels éléments mémorisants du processeur restent sans protection ?

---

## labo05 : CPU – Banc de registres ECC et Scrubbing

Vous protégez le banc de registres de WardRV (`x1` à `x31`) par l'ECC (SEC-DED) de votre Safety Package, puis vous ajoutez un *scrubber* qui répare les erreurs avant qu'elles ne s'accumulent.

![labo05](doc/ressources/labo-labo05.png)

### Mise en place

```bash
cd labo05
./init.sh               # copie le SoC et le processeur du labo04 (registres en TMR), avec leurs bibliothèques fusesoc
cd asylum-soc-picosoc   # les commandes make et tools/ se lancent ici
```

- Le banc de registres est `labo05/asylum-processor-WardRV/hdl/fsm/WardRV_fsm_regfile.vhd` : une RAM `ram_2r1w` de 32 mots de 32 bits, deux ports de lecture asynchrones (`rs1`, `rs2`) et un port d'écriture (`rd`). `x0` n'est jamais lu.
- **Tout le travail se fait dans ce module** (codage, décodage, injection, *scrubber*) : ajoutez-lui les ports nécessaires et reliez-les dans `WardRV_fsm.vhd`.

### Travail demandé

1. **ECC** : la RAM stocke des mots de `encoded_size(32, USE_ECC)` bits, codés par `encode` à l'écriture et décodés par `decode` sur chaque port de lecture.
   - Les erreurs des deux décodeurs s'ajoutent à `error_corrected` et `error_uncorrected` (labo04), seulement quand leur port lit pour le programme : `rs1_re_i` (ou `rs2_re_i`) à 1 et un registre autre que `x0` (le module ne lit jamais `x0`). Ces signaux viennent du décodage de `inst_r` : ils restent à 1 jusqu'au FETCH suivant compris.
   - Une erreur simple est corrigée sans reset ; une erreur double provoque un reset du SoC USER.

2. **Injection** : une demande (front montant de `inject_i(2)` ou `inject_i(3)`) inverse le bit 12 ou 21 du **prochain mot codé écrit par le programme** dans `x1` à `x31` (on ne peut pas modifier un mot déjà dans la RAM). Mémorisez la demande jusqu'à cette écriture : une seule écriture est touchée par demande, même si la demande reste active. Une erreur double fait un reset du SoC USER pendant que la demande est encore active : remettez le registre qui détecte le front à `1` au reset, pour qu'une demande déjà présente ne soit pas prise pour une nouvelle.

   Sans *scrubbing* : jusqu'à quand l'erreur reste-t-elle dans la RAM ? Que se passe-t-il à la lecture du registre ? Et si une deuxième erreur touche le même mot ?

3. **Scrubbing** : le *scrubber* parcourt `x1` à `x31` et réécrit le mot corrigé quand `decode` a corrigé une erreur.
   - Relevez les états de `WardRV_fsm` où le processeur ne consomme aucune donnée lue et n'écrit pas dans le banc de registres.
   - Utilisez **deux de ces états consécutifs** : dans le premier, lisez et décodez le registre pointé (un port de lecture) et mémorisez le mot corrigé ; dans le second, réécrivez-le si une erreur a été corrigée (port d'écriture), puis passez au registre suivant. Le premier état peut durer plusieurs cycles.
   - Les erreurs vues par le *scrubber* (lecture dans le premier état) s'ajoutent aussi à `error_corrected` et `error_uncorrected`. Pendant qu'il emprunte un port de lecture, les erreurs de ce port sont les siennes : ne les comptez pas aussi pour le programme.
   - Au démarrage, la RAM n'est pas initialisée (`'U'` en simulation, une valeur quelconque sur la carte) : le *scrubber* lit aussi les registres jamais écrits, et leur décodage donne des indicateurs d'erreur faux (`'X'` en simulation). Prévoyez une solution avant la vérification.

4. **Vérification** (ECC seul, puis ECC et *scrubbing*) :

   | Cible `make` | Attendu |
   |---|---|
   | `sim_soc1_wardrv_fsm_fault_c_user_loop_sequence`, les tests d'intégration | comme au labo04 |
   | `sim_soc1_wardrv_fsm_fault_c_user_loop_inject_cpu_pc` | passe (registres en TMR) |
   | `sim_soc1_wardrv_fsm_fault_c_user_loop_inject_cpu_regfile_single` | erreur simple (`0x8`) : pas de reset. Dans les chronogrammes, le mot faux écrit, corrigé à chaque lecture, puis remplacé à la prochaine écriture du registre : par le programme ou par le *scrubber* ? |
   | `sim_soc1_wardrv_fsm_fault_c_user_loop_inject_cpu_regfile_double` | erreur double (`0xC`) : reset du SoC USER, la cible **échoue : c'est attendu**. Qui la détecte en premier : le programme ou le *scrubber* ? Après le reset, le mot faux est-il encore signalé ? |
   | `emu_ng_medium_soc1_wardrv_fsm_fault` | LUT, DFF, RAM et $F_{\max}$ |
   | `emu_ng_medium_soc1_wardrv_fsm_fault_debug` | sur la carte (procédure du labo04) : `0x8` sans reset, `0xC` avec reset (LD9 à LD11) |

### Questions

1. Taille du mot codé et surcoût mémoire du banc de registres.
2. Nombre de cycles **minimum** et **maximum** entre une erreur dans le banc de registres et sa correction par le *scrubber*.
3. Pourquoi le *scrubbing* est-il nécessaire alors que chaque lecture corrige déjà l'erreur ?
4. Erreur double : qui la détecte, que fait le superviseur, et que devient le mot faux après le reset du SoC USER ?
5. Registres jamais écrits : quelle solution avez-vous choisie ? Traite-t-elle aussi le mot avec une erreur double, que le reset du superviseur ne vide pas ?
6. Surcoût en LUT, DFF et RAM, et impact sur $F_{\max}$ de l'ECC et du *scrubber*, par rapport aux labos 03 et 04.
7. Quels éléments mémorisants du processeur restent sans protection ?

---

## labo06 : SoC USER – Lock-Step

La protection passe au niveau système : le processeur du SoC USER est **dupliqué**, la seconde copie s'exécute avec quelques cycles de retard et leurs sorties sont comparées en permanence (*lock-step*). Vous écrivez ce mode dans `cpu_safety` (configuration `soc2`).

![picosoc-cpu_safety-lock_step.png](https://raw.githubusercontent.com/deuskane/asylum-soc-picosoc/refs/heads/student/doc/picosoc-cpu_safety-lock_step.png)

### Mise en place

```bash
cd labo06
./init.sh               # copie le SoC et le processeur du labo05, avec leurs bibliothèques fusesoc
cd asylum-soc-picosoc   # les commandes make et tools/ se lancent ici
```

- Dans `hdl/cpu_safety.vhd`, le bloc `gen_lock_step` (`SAFETY = "lock-step"`) est vide (assertion `not implemented`). Le commentaire au-dessus donne la spécification ; `gen_none` sert de modèle pour instancier un processeur.
- Les cibles `soc2` commencent par `_` : elles échouent tant que le lock-step n'est pas écrit, et `make nonreg` ne les lance pas : lancez-les une par une.

### Travail demandé

1. **Lock-step dans `cpu_safety`** :
   - deux copies de `cpu_wrapper` ; la copie 0 pilote les sorties de `cpu_safety` ;
   - la copie 1 reçoit les entrées de la copie 0 retardées de `LOCK_STEP_DEPTH` cycles, reset compris : il est appliqué tout de suite et relâché `LOCK_STEP_DEPTH` cycles plus tard ;
   - les sorties de la copie 0, retardées de même, sont comparées à celles de la copie 1 : une différence met à `1` le bit `PICOSOC_SUPERVISOR_GIC_CPU0_VS_CPU1` de `diff_o` jusqu'au reset ;
   - les `error_uncorrected` des deux copies (labo04) s'ajoutent (OU) à la différence, avant le registre qui la maintient jusqu'au reset ;
   - injection : `inject_error_i(i)` inverse un bit de l'instruction de la copie `i` (comme dans `gen_none`) ; les 4 bits de la copie `i` de `inject_cpu_i` vont à l'entrée `inject_i` de son `cpu_wrapper`.
   - les enregistrements de bus `sbi_ini_t` et `sbi_tgt_t` ([`sbi_pkg`](https://github.com/deuskane/asylum-utils-pkg/blob/asylum-utils-pkg-1.12.0/hdl/sbi_pkg.vhd), dépendance `asylum:utils:pkg:1.12.0`) ont des champs non contraints : déclarez-en des sous-types contraints pour les registres de retard ; `"/="` de `sbi_pkg` compare deux `sbi_ini_t`.

2. **Vérification** :

   | Cible `make` | Attendu |
   |---|---|
   | `_sim_soc2_wardrv_fsm_fault_c_user_loop` | scénario `sequence` : l'application de référence ; scénario `fault_lock_step` : une faute dans chaque copie, reset du SoC USER. Dans les chronogrammes (`dut.fst`, `gtkwave`), mesurez les cycles entre le front montant de `inject_error_i` de `cpu_safety` (sortie du piège d'injection, pas le bouton) et celui de `diff_o` |
   | `_sim_soc2_wardrv_fsm_fault_c_user_openocd_hwla` | co-simulation OpenOCD, sans carte : capture HWLA déclenchée sur l'injection, décodée par `hwla2vcd.py` (pour préparer la capture sur la carte) |
   | `_emu_ng_medium_soc2_wardrv_fsm_fault` | LUT, DFF, RAM et $F_{\max}$ ; sur la carte, S8 (copie 0) puis S9 (copie 1) : reset du SoC USER (LD9 à LD11), lignes `Loop` depuis 0 |
   | `_emu_ng_medium_soc2_wardrv_fsm_fault_debug` | sur la carte (procédure du labo04), avec une capture HWLA déclenchée sur l'injection (`picosoc_hwla_dump <fichier>`, puis décodage par `hwla2vcd.py` : README du SoC, section *Debug: HWLA*) : `picosoc_inject_cpu 1 0x1`, puis `0x3` plusieurs fois (`picosoc_inject_cpu 1 0` entre deux essais). `diff` se lève-t-il, et après combien de cycles ? |

### Questions

1. À quoi sert `LOCK_STEP_DEPTH` (2 par défaut) ? Que se passerait-il avec **0**, puis avec **10** ?
2. Délai entre l'injection et la détection, en simulation et sur la carte (HWLA). De quoi dépend-il ?
3. Avec les registres en TMR du labo04 : pourquoi `0x1` ne lève-t-il pas `diff`, alors que `0x3` est détecté ? Dans quel cas `0x3` peut-il ne pas être détecté ? Qu'apporte le lock-step à un processeur déjà durci ?
4. Une faute qui ne modifie aucune sortie du processeur est-elle détectée ? Donnez un exemple.
5. Le lock-step détecte, mais ne corrige pas : que fait le superviseur ? Que perd l'application ?
6. Surcoût en LUT, DFF et RAM, et impact sur $F_{\max}$ par rapport aux labos précédents.

---

## labo07 : SoC USER – TMR

Le processeur du SoC USER est **triplé** : les trois copies reçoivent les mêmes entrées au même cycle, et chaque sortie de `cpu_safety` est le vote majoritaire des trois. Vous écrivez ce mode dans `cpu_safety` (configuration `soc3`).

![picosoc-cpu_safety-TMR.png](https://raw.githubusercontent.com/deuskane/asylum-soc-picosoc/refs/heads/student/doc/picosoc-cpu_safety-TMR.png)

### Mise en place

```bash
cd labo07
./init.sh               # copie le SoC (avec votre lock-step) et le processeur du labo06
cd asylum-soc-picosoc   # les commandes make et tools/ se lancent ici
```

- Dans `hdl/cpu_safety.vhd`, le bloc `gen_tmr` (`SAFETY = "tmr"`) est vide (assertion `not implemented`) ; le commentaire au-dessus donne la spécification.
- Le superviseur de `soc3` est compilé avec `-DSAFETY_TMR` (`esw/system/supervisor.c`) : il masque une première erreur et fait un reset du SoC USER à la suivante.
- Les cibles `soc3` commencent par `_` : elles échouent tant que le TMR n'est pas écrit (à lancer une par une, comme au labo06).

### Travail demandé

1. **TMR dans `cpu_safety`** :
   - trois copies de `cpu_wrapper`, avec les mêmes entrées au même cycle ;
   - chaque sortie de `cpu_safety` est le vote majoritaire bit à bit des trois copies. Le TMR de votre Safety Package vote des vecteurs : ajoutez alors `asylum:utils:safety` au `depend` du fileset `files_hdl` de `PicoSoC.core`, et `use asylum.safety_pkg.all;` ; `vote` de `sbi_pkg` vote trois `sbi_ini_t` ;
   - `diff_o` : la copie `i` est comparée à la copie `i+1 mod 3`, et chaque différence met à `1` son bit (`PICOSOC_SUPERVISOR_GIC_CPU0_VS_CPU1`, `_CPU1_VS_CPU2`, `_CPU2_VS_CPU0`) jusqu'au reset ;
   - les `error_uncorrected` de la copie `i` (labo04) s'ajoutent aux deux bits de `diff_o` qui la concernent ;
   - injection : comme au labo06, pour les trois copies.

2. **Vérification** :

   | Cible `make` | Attendu |
   |---|---|
   | `_sim_soc3_wardrv_fsm_fault_c_user_loop` | scénario `fault_tmr` : une faute dans la copie 0 (votée, le programme continue), puis dans la copie 1 (seconde erreur : reset du SoC USER), puis dans les copies 2 et 0 |
   | `_emu_ng_medium_soc3_wardrv_fsm_fault` | LUT, DFF, RAM et $F_{\max}$ ; sur la carte, S8 : les lignes `Loop` continuent ; puis S9 : reset du SoC USER (LD9 à LD11) |
   | `_emu_ng_medium_soc3_wardrv_fsm_fault_debug` | sur la carte (procédure du labo04), avec une capture HWLA : `picosoc_inject_cpu <copie> 0x1`, puis `0x3`, puis `picosoc_inject_cpu <copie> 0` (fin de l'injection). Quels bits de `diff` se lèvent, pour une faute dans chaque copie ? |

### Questions

1. Pourquoi le superviseur ne fait-il pas de reset à la première erreur ? Pourquoi en fait-il un à la seconde ?
2. Après une première erreur votée, que devient la copie fautive ? Le système est-il encore protégé ? Comment la resynchroniser sans reset ?
3. Le voteur est-il protégé ? Que se passe-t-il pour une faute dans le voteur ?
4. Surcoût en LUT, DFF et RAM, et impact sur $F_{\max}$ par rapport au lock-step et aux labos précédents.
5. **Synthèse des labos** : comparez les configurations (labo03 sans protection, labo04 parité / TMR des registres, labo05 ECC du banc de registres, labo06 lock-step, labo07 TMR). Erreurs détectées et corrigées : les fautes que la configuration traite (SEU d'un registre du processeur, du banc de registres, faute d'une copie entière du processeur) :

   | Configuration | LUT | DFF | RAM | $F_{\max}$ | Erreurs détectées | Erreurs corrigées | Reset de l'application |
   |---|---|---|---|---|---|---|---|
   | labo03 | | | | | | | |
   | labo04 parité | | | | | | | |
   | labo04 TMR | | | | | | | |
   | labo05 | | | | | | | |
   | labo06 | | | | | | | |
   | labo07 | | | | | | | |
