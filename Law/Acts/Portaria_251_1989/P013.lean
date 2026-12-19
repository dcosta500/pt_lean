import Law.Common

/-!
# Portaria 251/89: categories of seafarers (deck, fishing, local traffic, engine): functions and access

## Articles formalized
Portaria 251/1989 [corpo] arts. 1, 2, 3, 4, 5 (deck officers: capitão, piloto-chefe, pilotos de 1.ª, 2.ª e 3.ª),
7, 8 (capitão pescador, piloto pescador), 9, 10, 11, 12, 13 (mestre costeiro, contramestre, bombeiro, marinheiros de
1.ª e 2.ª), 14, 15, 16, 17 (mestre do largo pescador, mestre costeiro pescador, contramestre pescador, arrais de
pesca), 21, 22, 23 (mestre do TL, operador de gruas flutuantes, marinheiro do TL), 24, 25, 26, 27 (maquinistas),
29 (motorista prático de 1.ª classe).

For each category: the functions it may exercise (tonnage / power caps, experience conditions, operating areas),
the conditions of access to it (embarkation time, courses, alternative routes, transitional entry), and the STCW
certificate rights with their conditions.

## Modelling choices and readings
* Embarkation time is in months (`years * 12`), navigation time in hours, tonnage in whole tAB, power in whole kW.
  "menos de X" is `< X`, "até X" is `≤ X`.
* Art. 2 n.º 1 b), 3 n.º 1 c), 4 n.º 1 d): "conforme se trate, respectivamente, de embarcações da marinha do comércio
  ou da marinha da pesca": the kind of the vessel to be commanded selects the requirement (months as imediato in
  commerce, hours as imediato in fishing) (`cmdExpOk`).
* Functions lists are read **literally** (`pilotLiteral`, `engLiteral`): a category may exercise exactly what its own
  article lists. Read that way art. 1 n.º 1 lets a capitão only command (`literal_capitao_not_imediato`), which is
  hardly intended; the **cumulative** reading (a category also exercises the functions of every lower category of the
  same line, `pilotCumulative`) is monotone (`cumulative_monotone`). The readings differ on concrete cases: a piloto
  de 1.ª classe with three months as imediato may not command a 400 tAB NCN commerce vessel under art. 3 n.º 1 c)
  (four months), while a piloto de 2.ª classe with the same three months may (art. 4 n.º 1 d))
  (`literal_promotion_loses_command`). Since the literal reading is already untenable for the capitão, this is a note,
  not a finding.
* Art. 3 n.º 3 / 25 n.º 6 ("é substituído pelo curso complementar ... para os ... habilitados com o curso geral"):
  read as an alternative route open to curso geral holders; a stricter reading (for them only the complementary course
  counts) differs only for curso geral holders who also hold the CESE.
* STCW certificate articles: "tirocínios estabelecidos no número anterior a bordo de embarcações da marinha do
  comércio" = the embarkation time of the access paragraph, done on commerce vessels; the certificate of the lower
  category, where required, is a `Bool` input.
* Arts. 24–26 (steam / motor modalities): the access time of n.º 2 is split between the two modalities; a modality
  is restricted ("por apostilha") when its own minimums of n.º 4 a) fail. Annulment (n.º 5) = recomputing the
  restriction on the later experience; restrictions only fall away as experience grows (`restr24_antitone`).
  For every candidate meeting n.º 2, at most one modality is restricted (`apostille_at_most_one_24/25/26`).
* Art. 15 / 16 areas: positions in arc-minutes (north latitude, west longitude); the coast-side eastern limits, the
  EEZ subareas and the banks are inputs. The continental area of art. 16 lies inside that of art. 15
  (`area16_sub_area15`). At 30º N the art. 15 boundary jogs from 14º W to 16º W; the parallel itself is taken as
  inside up to 16º W.
* Judgment and administrative facts (capitão do porto's authorisation or recognition of competence, "casos
  excepcionais", approval of the training report, holding a course) are `Bool` inputs.

## Notes (not findings)
* The DB shows vigor 1900-01-01 for many articles (placeholder date of the original text); cited as shown.
* Art. 2 n.º 3, 3 n.º 4 and 4 n.º 3 grant STCW certificates wider than the national functions of n.º 1 (e.g. art. 4
  n.º 3: commander of NCN vessels under 1600 tAB vs 500 tAB in n.º 1 d)); "sem prejuízo do disposto no n.º 1" keeps the
  national limits, so no conflict.
* Contramestre pescador (art. 16 n.º 2): an arrais de pesca needs five years of embarkation, a marinheiro pescador two,
  though the arrais is itself reached from marinheiro pescador after two years (art. 17 n.º 4 a))
  (`arrais_needs_more_than_marinheiro`). A policy choice (the arrais route also requires compulsory schooling), noted.
* Art. 23 n.º 5: former marinheiros de 2.ª classe do TL without the course reach marinheiro do TL after three years
  instead of two (`ex_tl_without_course_three_years`).
* Typos in the DB text ("marinhagam", art. 13 n.º 3; "constramestre", art. 16 n.º 2 a) 2)) change nothing.

## Findings
None.

## Left out
Descriptive competence clauses with nothing to decide (art. 10 n.º 1 b), 11 n.º 1, 12 n.º 1, 13 n.º 1, 22 n.º 1–2,
23 n.º 1), registration notes (art. 13 n.º 5 second part, 21 n.º 2), and STCW rights conferred by the category itself
with no extra condition (art. 9 n.º 3, 10 n.º 3, 24 n.º 3, 25 n.º 3, 26 n.º 3, 27 n.º 3), which mirror the functions
already encoded.
-/

namespace Law.Acts.Portaria_251_1989.P013

/-- Months in a number of years. -/
def yrs (n : Nat) : Nat := n * 12

/-! ## Deck officers (arts. 1–5) -/

inductive Marinha | comercio | pesca
  deriving DecidableEq, Repr

structure Vessel where
  tab : Nat
  marinha : Marinha
  /-- vessel of the navegação costeira nacional (NCN) -/
  ncn : Bool
  deriving Repr

def Vessel.pesca (v : Vessel) : Bool := match v.marinha with | .pesca => true | .comercio => false
def Vessel.comercio (v : Vessel) : Bool := !v.pesca

inductive DeckRole | comandante | imediato | primeiroPiloto | segundoPiloto | terceiroPiloto
  deriving DecidableEq, Repr

/-- Experience as imediato: months on commerce vessels, hours on fishing vessels. -/
structure CmdExp where
  mesesImediatoComercio : Nat
  horasImediatoPesca : Nat
  deriving Repr

/-- Command experience: months as imediato if the vessel is of the marinha do comércio, hours if of the pesca. -/
def cmdExpOk (meses horas : Nat) (v : Vessel) (e : CmdExp) : Bool :=
  match v.marinha with
  | .comercio => decide (meses ≤ e.mesesImediatoComercio)
  | .pesca => decide (horas ≤ e.horasImediatoPesca)

/-- Source: Portaria 251/1989 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Capitão da marinha mercante: command of
any vessel, whatever the tonnage. -/
def capitaoFuncoes : DeckRole → Vessel → CmdExp → Bool
  | .comandante, _, _ => true
  | _, _, _ => false

/-- Source: Portaria 251/1989 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Capitão: piloto-chefe with two years of
embarkation after obtaining that category. -/
def acessoCapitao (mesesComoPilotoChefe : Nat) : Bool := decide (yrs 2 ≤ mesesComoPilotoChefe)

/-- Source: Portaria 251/1989 [corpo] art. 1 n.º 3 (vigor 1900-01-01). STCW certificate as master of any tonnage:
holder of the art. 2 n.º 3 certificate and the two years of n.º 2 done on commerce vessels. -/
def stcwCapitao (certArt2n3 : Bool) (mesesComercioComoPilotoChefe : Nat) : Bool :=
  certArt2n3 && decide (yrs 2 ≤ mesesComercioComoPilotoChefe)

/-- Source: Portaria 251/1989 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Piloto-chefe: imediato of any tonnage;
commander under 5000 tAB with 4 months (commerce) or 700 hours (fishing) as imediato. -/
def pilotoChefeFuncoes : DeckRole → Vessel → CmdExp → Bool
  | .imediato, _, _ => true
  | .comandante, v, e => decide (v.tab < 5000) && cmdExpOk 4 700 v e
  | _, _, _ => false

/-- Source: Portaria 251/1989 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Piloto-chefe: piloto de 1.ª classe with two
years of embarkation after obtaining that category. -/
def acessoPilotoChefe (mesesComoPiloto1 : Nat) : Bool := decide (yrs 2 ≤ mesesComoPiloto1)

/-- Source: Portaria 251/1989 [corpo] art. 2 n.º 3 (vigor 1900-01-01). STCW master certificate (any tonnage,
national commerce ships): art. 3 n.º 4 certificates and the two years of n.º 2 on commerce vessels. -/
def stcwPilotoChefe (certsArt3n4 : Bool) (mesesComercioComoPiloto1 : Nat) : Bool :=
  certsArt3n4 && decide (yrs 2 ≤ mesesComercioComoPiloto1)

/-- Source: Portaria 251/1989 [corpo] art. 3 n.º 1 (vigor 1991-10-15). Piloto de 1.ª classe: primeiro-piloto of any
tonnage; imediato under 5000 tAB; commander under 1600 tAB with 4 months (commerce) or 900 hours (fishing) as
imediato. -/
def piloto1Funcoes : DeckRole → Vessel → CmdExp → Bool
  | .primeiroPiloto, _, _ => true
  | .imediato, v, _ => decide (v.tab < 5000)
  | .comandante, v, e => decide (v.tab < 1600) && cmdExpOk 4 900 v e
  | _, _, _ => false

/-- Academic requirement for piloto de 1.ª / maquinista de 1.ª: the CESE, or (for holders of the ENIDH curso geral)
the ENIDH complementary course. -/
structure Habilitacao where
  cese : Bool
  cursoGeralENIDH : Bool
  cursoComplementarENIDH : Bool
  deriving Repr

/-- Source: Portaria 251/1989 [corpo] art. 3 n.º 2 e n.º 3 (vigor 1991-10-15). Piloto de 1.ª classe: piloto de 2.ª
with 18 months of embarkation after obtaining it, and the CESE in Gestão e Tecnologias Marítimas, replaced by the
ENIDH curso complementar de pilotagem for holders of the ENIDH curso geral. -/
def acessoPiloto1 (mesesComoPiloto2 : Nat) (h : Habilitacao) : Bool :=
  decide (18 ≤ mesesComoPiloto2) && (h.cese || (h.cursoGeralENIDH && h.cursoComplementarENIDH))

/-- Source: Portaria 251/1989 [corpo] art. 3 n.º 4 (vigor 1991-10-15). STCW certificates (imediato any tonnage,
master under 1600 tAB): art. 4 n.º 3 certificates and the 18 months of n.º 2 on commerce vessels. -/
def stcwPiloto1 (certsArt4n3 : Bool) (mesesComercioComoPiloto2 : Nat) : Bool :=
  certsArt4n3 && decide (18 ≤ mesesComercioComoPiloto2)

/-- Source: Portaria 251/1989 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Piloto de 2.ª classe: segundo-piloto any
tonnage; primeiro-piloto under 5000; imediato under 1600; commander of NCN vessels under 500 tAB or fishing vessels up
to 1000 tAB, with 3 months (commerce) or 1100 hours (fishing) as imediato. -/
def piloto2Funcoes : DeckRole → Vessel → CmdExp → Bool
  | .segundoPiloto, _, _ => true
  | .primeiroPiloto, v, _ => decide (v.tab < 5000)
  | .imediato, v, _ => decide (v.tab < 1600)
  | .comandante, v, e =>
      ((v.comercio && v.ncn && decide (v.tab < 500)) || (v.pesca && decide (v.tab ≤ 1000)))
        && cmdExpOk 3 1100 v e
  | .terceiroPiloto, _, _ => false

/-- Source: Portaria 251/1989 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Piloto de 2.ª classe: piloto de 3.ª with 18
months of embarkation after obtaining it. -/
def acessoPiloto2 (mesesComoPiloto3 : Nat) : Bool := decide (18 ≤ mesesComoPiloto3)

/-- Source: Portaria 251/1989 [corpo] art. 4 n.º 3 (vigor 1900-01-01). STCW certificates (imediato under 1600,
master of NCN vessels under 1600): art. 5 n.º 3 certificate and the 18 months of n.º 2 on commerce vessels. -/
def stcwPiloto2 (certArt5n3 : Bool) (mesesComercioComoPiloto3 : Nat) : Bool :=
  certArt5n3 && decide (18 ≤ mesesComercioComoPiloto3)

/-- Source: Portaria 251/1989 [corpo] art. 5 n.º 1 (vigor 1991-10-15). Piloto de 3.ª classe: terceiro-piloto any
tonnage; segundo-piloto under 5000; primeiro-piloto under 1600; imediato of fishing vessels up to 1000 tAB; commander
of fishing vessels up to 700 tAB with 1300 hours as imediato on such vessels. -/
def piloto3Funcoes : DeckRole → Vessel → CmdExp → Bool
  | .terceiroPiloto, _, _ => true
  | .segundoPiloto, v, _ => decide (v.tab < 5000)
  | .primeiroPiloto, v, _ => decide (v.tab < 1600)
  | .imediato, v, _ => v.pesca && decide (v.tab ≤ 1000)
  | .comandante, v, e => v.pesca && decide (v.tab ≤ 700) && decide (1300 ≤ e.horasImediatoPesca)

/-- Source: Portaria 251/1989 [corpo] art. 5 n.º 2 (vigor 1991-10-15). Piloto de 3.ª classe: praticante de piloto
with one year of embarkation and approval by the ENIDH of a training report. -/
def acessoPiloto3 (mesesEmbarque : Nat) (relatorioAprovado : Bool) : Bool :=
  decide (yrs 1 ≤ mesesEmbarque) && relatorioAprovado

/-- Source: Portaria 251/1989 [corpo] art. 5 n.º 3 (vigor 1991-10-15). STCW certificate as officer in charge of a
navigational watch: the one year of n.º 2 done on commerce vessels. -/
def stcwPiloto3 (mesesComercio : Nat) : Bool := decide (yrs 1 ≤ mesesComercio)

inductive PilotCat | piloto3 | piloto2 | piloto1 | pilotoChefe | capitao
  deriving DecidableEq, Repr

def PilotCat.rank : PilotCat → Nat
  | .piloto3 => 0 | .piloto2 => 1 | .piloto1 => 2 | .pilotoChefe => 3 | .capitao => 4

/-- Literal reading: each category exercises exactly the functions its own article lists. -/
def pilotLiteral : PilotCat → DeckRole → Vessel → CmdExp → Bool
  | .capitao => capitaoFuncoes
  | .pilotoChefe => pilotoChefeFuncoes
  | .piloto1 => piloto1Funcoes
  | .piloto2 => piloto2Funcoes
  | .piloto3 => piloto3Funcoes

def allPilotCats : List PilotCat := [.piloto3, .piloto2, .piloto1, .pilotoChefe, .capitao]

/-- Cumulative reading: a category also exercises the functions of every lower category of the line. -/
def pilotCumulative (c : PilotCat) (r : DeckRole) (v : Vessel) (e : CmdExp) : Bool :=
  allPilotCats.any (fun c' => decide (c'.rank ≤ c.rank) && pilotLiteral c' r v e)

/-- Read literally, art. 1 n.º 1 does not let a capitão serve as imediato of any vessel. -/
theorem literal_capitao_not_imediato (v : Vessel) (e : CmdExp) :
    pilotLiteral .capitao .imediato v e = false := rfl

/-- Literal reading: promotion from piloto de 2.ª to 1.ª classe can take away a command right (3 months as imediato
suffice for a 400 tAB NCN commerce vessel under art. 4, 4 months are needed under art. 3). -/
theorem literal_promotion_loses_command :
    let v : Vessel := ⟨400, .comercio, true⟩
    let e : CmdExp := ⟨3, 0⟩
    pilotLiteral .piloto2 .comandante v e = true ∧ pilotLiteral .piloto1 .comandante v e = false := by
  decide

/-- The cumulative reading is monotone in the category. -/
theorem cumulative_monotone (c c' : PilotCat) (h : c.rank ≤ c'.rank) (r : DeckRole) (v : Vessel)
    (e : CmdExp) (hc : pilotCumulative c r v e = true) : pilotCumulative c' r v e = true := by
  unfold pilotCumulative at *
  rw [List.any_eq_true] at *
  obtain ⟨x, hx, hp⟩ := hc
  refine ⟨x, hx, ?_⟩
  simp only [Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨Nat.le_trans hp.1 h, hp.2⟩

/-- Fishing command: every piloto who may command a fishing vessel under the literal lists keeps that right on
promotion (the hours required fall 1300 → 1100 → 900 → 700 while the tonnage caps rise). -/
theorem fishing_command_monotone (v : Vessel) (e : CmdExp) (hp : v.marinha = .pesca) :
    (piloto3Funcoes .comandante v e = true → piloto2Funcoes .comandante v e = true) ∧
    (piloto2Funcoes .comandante v e = true → piloto1Funcoes .comandante v e = true) ∧
    (piloto1Funcoes .comandante v e = true → pilotoChefeFuncoes .comandante v e = true) := by
  obtain ⟨t, m, n⟩ := v
  obtain ⟨a, b⟩ := e
  simp only at hp
  subst hp
  simp [piloto3Funcoes, piloto2Funcoes, piloto1Funcoes, pilotoChefeFuncoes, cmdExpOk, Vessel.pesca,
    Vessel.comercio]
  refine ⟨?_, ?_, ?_⟩ <;> intros <;> omega

/-! ## Fishing officers (arts. 7, 8) -/

/-- Source: Portaria 251/1989 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Capitão pescador: command of fishing vessels of
any tonnage. -/
def capitaoPescadorComanda (v : Vessel) : Bool := v.pesca

structure CandCapitaoPescador where
  /-- oficial de pilotagem of category not below piloto de 3.ª classe -/
  oficialPilotagemMin3 : Bool
  pilotoPescador : Bool
  mesesPescaLargo : Nat
  horasNavegacao : Nat
  horasImediato : Nat
  cursoEspecializacao : Bool
  ano12 : Bool
  deriving Repr

/-- Source: Portaria 251/1989 [corpo] art. 7 n.º 2 e n.º 3 (vigor 1900-01-01). Capitão pescador: two years on
deep-sea fishing vessels, 3600 navigation hours of which 2000 as imediato, the specialisation course; open to officers
not below piloto de 3.ª, or to pilotos pescadores who also have the 12.º ano. -/
def acessoCapitaoPescador (c : CandCapitaoPescador) : Bool :=
  decide (yrs 2 ≤ c.mesesPescaLargo) && decide (3600 ≤ c.horasNavegacao) && decide (2000 ≤ c.horasImediato)
    && decide (c.horasImediato ≤ c.horasNavegacao) && c.cursoEspecializacao
    && (c.oficialPilotagemMin3 || (c.pilotoPescador && c.ano12))

/-- Source: Portaria 251/1989 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Piloto pescador, on fishing vessels:
imediato or piloto of any tonnage; commander up to 1000 tAB. -/
def pilotoPescadorFuncoes (r : DeckRole) (v : Vessel) : Bool :=
  v.pesca && match r with
    | .comandante => decide (v.tab ≤ 1000)
    | _ => true

/-- Source: Portaria 251/1989 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Piloto pescador: mestre do largo pescador with
two years of embarkation after obtaining that category, 3600 navigation hours and the qualification course. -/
def acessoPilotoPescador (mesesApósMestreLargo horas : Nat) (curso : Bool) : Bool :=
  decide (yrs 2 ≤ mesesApósMestreLargo) && decide (3600 ≤ horas) && curso

/-! ## Mestrança and marinhagem (arts. 9–13, 21–23) -/

inductive Trafego | ncn | tl | rebocadorLocal | auxiliarLocal | outro
  deriving DecidableEq, Repr

def Trafego.local : Trafego → Bool
  | .tl | .rebocadorLocal | .auxiliarLocal => true
  | _ => false

/-- Source: Portaria 251/1989 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Mestre costeiro: mestre of NCN vessels under
200 tAB, or of TL vessels, local tugs or local auxiliary vessels of any tonnage. -/
def mestreCosteiroGoverna (t : Trafego) (tab : Nat) : Bool :=
  match t with
  | .ncn => decide (tab < 200)
  | .tl | .rebocadorLocal | .auxiliarLocal => true
  | .outro => false

/-- Source: Portaria 251/1989 [corpo] art. 9 n.º 4 (vigor 1900-01-01). A mestre costeiro governing a local tug under
300 tAB may take it into the NCN area in exceptional cases with the capitão do porto's authorisation. -/
def mestreCosteiroRebocadorNaNCN (governaRebocadorLocal : Bool) (tab : Nat) (excepcional autorizado : Bool) :
    Bool :=
  governaRebocadorLocal && decide (tab < 300) && excepcional && autorizado

/-- Source: Portaria 251/1989 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Mestre costeiro: contramestre with two years
on non-local commerce vessels, tugs or auxiliaries, including six months of coastal navigation or 500 hours as officer
of the watch in coastal navigation, and the promotion course. -/
def acessoMestreCosteiro (mesesNaoLocal mesesCosteira horasChefeQuarto : Nat) (curso : Bool) : Bool :=
  decide (yrs 2 ≤ mesesNaoLocal) && decide (mesesCosteira ≤ mesesNaoLocal)
    && (decide (6 ≤ mesesCosteira) || decide (500 ≤ horasChefeQuarto)) && curso

/-- Source: Portaria 251/1989 [corpo] art. 10 n.º 1 a) (vigor 1900-01-01). Contramestre: officer of the watch on NCN
vessels under 200 tAB on which he is contramestre. -/
def contramestreChefeQuarto (t : Trafego) (tab : Nat) (eContramestreABordo : Bool) : Bool :=
  decide (t = .ncn) && decide (tab < 200) && eContramestreABordo

/-- Source: Portaria 251/1989 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Contramestre: marinheiro de 1.ª classe with
three years on non-local commerce vessels, tugs or auxiliaries and the promotion course. -/
def acessoContramestre (mesesNaoLocal : Nat) (curso : Bool) : Bool := decide (yrs 3 ≤ mesesNaoLocal) && curso

/-- Source: Portaria 251/1989 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Bombeiro: marinheiro de 1.ª classe or
marinheiro motorista with two years on tankers and the short preparation course. -/
def acessoBombeiro (marinheiro1OuMotorista : Bool) (mesesNaviosTanques : Nat) (curso : Bool) : Bool :=
  marinheiro1OuMotorista && decide (yrs 2 ≤ mesesNaviosTanques) && curso

/-- Source: Portaria 251/1989 [corpo] art. 12 n.º 2 e n.º 4 (vigor 1900-01-01). Marinheiro de 1.ª classe:
marinheiro de 2.ª with two years on non-local vessels; those who entered under art. 13 n.º 4 also need the training
course. -/
def acessoMarinheiro1 (mesesNaoLocal : Nat) (entrouArt13n4 cursoFormacao : Bool) : Bool :=
  decide (yrs 2 ≤ mesesNaoLocal) && (!entrouArt13n4 || cursoFormacao)

/-- Source: Portaria 251/1989 [corpo] art. 12 n.º 3 (vigor 1900-01-01). STCW watch-rating document for a marinheiro de
1.ª: six months of navigational-watch duties on non-local vessels. -/
def stcwMarinheiro1 (mesesQuartoNaoLocal : Nat) : Bool := decide (6 ≤ mesesQuartoNaoLocal)

/-- Source: Portaria 251/1989 [corpo] art. 13 n.º 2 e n.º 4 (vigor 1900-01-01). Marinheiro de 2.ª classe: anyone
with the training course; and, transitionally, holders of marinheiro de 2.ª do TL or ajudante de marinheiro. -/
def acessoMarinheiro2 (cursoFormacao eraMarinheiro2TL eraAjudante : Bool) : Bool :=
  cursoFormacao || eraMarinheiro2TL || eraAjudante

/-- Source: Portaria 251/1989 [corpo] art. 13 n.º 3 (vigor 1900-01-01). STCW watch-rating document for a marinheiro de
2.ª: six months of navigational-watch duties on non-local vessels. -/
def stcwMarinheiro2 (mesesQuartoNaoLocal : Nat) : Bool := decide (6 ≤ mesesQuartoNaoLocal)

/-- Source: Portaria 251/1989 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Former marinheiros de 2.ª do TL without the
training course may work only in TL, local tugs and local auxiliaries. -/
def marinheiro2PodeServir (t : Trafego) (eraMarinheiro2TL cursoFormacao : Bool) : Bool :=
  t.local || !eraMarinheiro2TL || cursoFormacao

/-- Source: Portaria 251/1989 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Mestre do tráfego local: governs TL vessels,
local tugs or local auxiliaries in the area of the capitania where the embarkation time was done. -/
def mestreTLGoverna (t : Trafego) (naCapitaniaDoEmbarque : Bool) : Bool := t.local && naCapitaniaDoEmbarque

/-- Source: Portaria 251/1989 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Mestre do TL: marinheiro do TL or marinheiro
de 1.ª with two years on such vessels and the promotion course. -/
def acessoMestreTL (marinheiroTLOu1 : Bool) (mesesLocal : Nat) (curso : Bool) : Bool :=
  marinheiroTLOu1 && decide (yrs 2 ≤ mesesLocal) && curso

/-- Source: Portaria 251/1989 [corpo] art. 21 n.º 4 (vigor 1900-01-01). TL vessels under 5 tAB may be governed by a
marinheiro do TL recognised competent by the capitão do porto, if no mestre do TL wants the post. -/
def marinheiroTLGovernaPequena (t : Trafego) (tab : Nat) (competenciaReconhecida haMestreInteressado : Bool) :
    Bool :=
  decide (t = .tl) && decide (tab < 5) && competenciaReconhecida && !haMestreInteressado

/-- Source: Portaria 251/1989 [corpo] art. 22 n.º 3 e n.º 4 (vigor 1900-01-01). Operador de gruas flutuantes:
(a) marinheiro de 2.ª, do TL or motorista with two years on floating cranes, or (b) anyone with four years of practice
after the grueiro card, plus in both cases the short course; transitionally, the TL crane operators. -/
def acessoOperadorGruas (marinheiroElegivel : Bool) (mesesGruas mesesPraticaGrueiro : Nat) (curso eraOperadorTL : Bool) :
    Bool :=
  eraOperadorTL ||
    (curso && ((marinheiroElegivel && decide (yrs 2 ≤ mesesGruas)) || decide (yrs 4 ≤ mesesPraticaGrueiro)))

/-- Source: Portaria 251/1989 [corpo] art. 23 n.º 2, n.º 3, n.º 4 e n.º 5 (vigor 1900-01-01). Marinheiro do TL:
marinheiro de 2.ª with two years on local vessels and the training course; former marinheiros de 2.ª do TL (art. 13
n.º 4) without the course after three years; transitionally, marinheiros de 1.ª do TL. -/
def acessoMarinheiroTL (mesesLocal : Nat) (cursoFormacao exMarinheiro2TL eraMarinheiro1TL : Bool) : Bool :=
  eraMarinheiro1TL || (decide (yrs 2 ≤ mesesLocal) && cursoFormacao) || (exMarinheiro2TL && decide (yrs 3 ≤ mesesLocal))

theorem ex_tl_without_course_three_years (m : Nat) :
    acessoMarinheiroTL m false true false = decide (36 ≤ m) ∧ acessoMarinheiroTL m false false false = false := by
  simp [acessoMarinheiroTL, yrs]

/-! ## Fishing mestrança (arts. 14–17) -/

inductive TipoPesca | local | costeira | largo
  deriving DecidableEq, Repr

inductive Banco | gorringe | josephine | ampere | seine | dacia | chaucer
  deriving DecidableEq, Repr

inductive Registo | continente | madeira | acores
  deriving DecidableEq, Repr

/-- A position: latitude north and longitude west in arc-minutes, plus the facts the text leaves to geography. -/
structure Posicao where
  latN : Int
  lonW : Int
  /-- seaward of the African coast, the Oran–Almería line and the European coast (art. 15) -/
  aquemLimiteLeste15 : Bool
  /-- seaward of the Iberian coast (art. 16) -/
  aquemCostaIberica : Bool
  /-- within the outer limit of the region's own EEZ subarea -/
  naSubareaZEE : Bool
  banco : Option Banco
  deriving Repr

def box15 (p : Posicao) : Bool :=
  decide (15 * 60 ≤ p.latN) && decide (p.latN ≤ 48 * 60) &&
    ((decide (30 * 60 ≤ p.latN) && decide (p.lonW ≤ 14 * 60)) ||
     (decide (p.latN ≤ 30 * 60) && decide (p.lonW ≤ 16 * 60))) && p.aquemLimiteLeste15

def bancoContinente : Option Banco → Bool
  | some .gorringe | some .josephine | some .ampere | some .seine | some .dacia => true
  | _ => false

/-- Source: Portaria 251/1989 [corpo] art. 15 n.º 1 (vigor 1995-04-26). Operating area of the mestre costeiro
pescador, by port of registry. -/
def area15 : Registo → Posicao → Bool
  | .continente, p => box15 p || bancoContinente p.banco
  | .madeira, p => p.naSubareaZEE ||
      (match p.banco with | some .gorringe | some .josephine | some .dacia => true | _ => false)
  | .acores, p => p.naSubareaZEE || (match p.banco with | some .chaucer => true | _ => false)

/-- Source: Portaria 251/1989 [corpo] art. 15 n.º 1 (vigor 1995-04-26). Mestre costeiro pescador: mestre of fishing
vessels up to 250 TAB operating in the area of n.º 1. -/
def mestreCosteiroPescadorGoverna (tab : Nat) (r : Registo) (p : Posicao) : Bool :=
  decide (tab ≤ 250) && area15 r p

/-- Source: Portaria 251/1989 [corpo] art. 15 n.º 2 (vigor 1995-04-26). Mestre costeiro pescador: contramestre
pescador with one year of embarkation and the qualification course. -/
def acessoMestreCosteiroPescador (meses : Nat) (curso : Bool) : Bool := decide (yrs 1 ≤ meses) && curso

/-- Source: Portaria 251/1989 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Mestre do largo pescador: mestre of fishing
vessels up to 700 tAB, with no area limit. -/
def mestreLargoPescadorGoverna (tab : Nat) : Bool := decide (tab ≤ 700)

/-- Source: Portaria 251/1989 [corpo] art. 14 n.º 2 e n.º 3 (vigor 1900-01-01). Mestre do largo pescador: mestre
costeiro pescador with one year of embarkation and the qualification course; transitionally, mestres do alto
pescador. -/
def acessoMestreLargoPescador (meses : Nat) (curso eraMestreAlto : Bool) : Bool :=
  eraMestreAlto || (decide (yrs 1 ≤ meses) && curso)

def box16 (p : Posicao) : Bool :=
  decide (36 * 60 ≤ p.latN) && decide (p.latN ≤ 43 * 60) && decide (p.lonW ≤ 11 * 60) && p.aquemCostaIberica

/-- Source: Portaria 251/1989 [corpo] art. 16 n.º 1 a) (vigor 1989-07-22). Operating area of the contramestre
pescador as mestre: continental box 36º–43º N east of 11º W plus the five banks; for the Autonomous Regions, the areas
of art. 15 n.º 1 b) and c). -/
def area16 : Registo → Posicao → Bool
  | .continente, p => box16 p || bancoContinente p.banco
  | r, p => area15 r p

/-- Source: Portaria 251/1989 [corpo] art. 16 n.º 1 (vigor 1989-07-22). Contramestre pescador: mestre of coastal
fishing vessels up to 100 tAB in the area of a); officer of the watch on coastal and deep-sea fishing vessels of any
tonnage. -/
def contramestrePescadorMestre (tipo : TipoPesca) (tab : Nat) (r : Registo) (p : Posicao) : Bool :=
  decide (tipo = .costeira) && decide (tab ≤ 100) && area16 r p

def contramestrePescadorChefeQuarto (tipo : TipoPesca) : Bool := decide (tipo ≠ .local)

/-- Candidate to contramestre pescador. -/
structure CandContramestre where
  arrais : Bool
  marinheiroPescador : Bool
  /-- held a valid "pescador" registration when the portaria entered into force -/
  pescadorAntigo : Bool
  meses : Nat
  escolaridadeObrigatoria : Bool
  /-- schooling compulsory at the date of registration as pescador -/
  escolaridadeDaInscricao : Bool
  curso : Bool
  deriving Repr

/-- Source: Portaria 251/1989 [corpo] art. 16 n.º 2 e n.º 3 (vigor 1989-07-22). Contramestre pescador: arrais with
five years and compulsory schooling; marinheiro pescador with two years; or former pescador with five years and the
schooling compulsory when registered; always with the qualification course. -/
def acessoContramestrePescador (c : CandContramestre) : Bool :=
  c.curso &&
    ((c.arrais && decide (yrs 5 ≤ c.meses) && c.escolaridadeObrigatoria) ||
     (c.marinheiroPescador && decide (yrs 2 ≤ c.meses)) ||
     (c.pescadorAntigo && decide (yrs 5 ≤ c.meses) && c.escolaridadeDaInscricao))

/-- The continental area of art. 16 is contained in that of art. 15 (when the Iberian coast lies inside the eastern
limit of art. 15); for the Autonomous Regions the areas coincide. -/
theorem area16_sub_area15 (r : Registo) (p : Posicao)
    (hEast : p.aquemCostaIberica = true → p.aquemLimiteLeste15 = true)
    (h : area16 r p = true) : area15 r p = true := by
  cases r with
  | continente =>
    obtain ⟨lat, lon, e15, e16, z, b⟩ := p
    simp only at hEast
    unfold area16 box16 at h
    unfold area15 box15
    simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
    rcases h with ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ | h
    · exact Or.inl ⟨⟨⟨by omega, by omega⟩, Or.inl ⟨by omega, by omega⟩⟩, hEast h4⟩
    · exact Or.inr h
  | madeira => exact h
  | acores => exact h

/-- Two years as arrais are not enough for contramestre pescador, while two years as marinheiro pescador are. -/
theorem arrais_needs_more_than_marinheiro :
    acessoContramestrePescador ⟨true, false, false, 24, true, false, true⟩ = false ∧
    acessoContramestrePescador ⟨false, true, false, 24, false, false, true⟩ = true :=
  ⟨rfl, rfl⟩

/-- Source: Portaria 251/1989 [corpo] art. 17 n.º 1, n.º 2 e n.º 3 (vigor 1991-10-15). Arrais de pesca: governs
local fishing vessels of any tonnage within his own or a neighbouring capitania, or coastal fishing vessels up to
35 tAB within 50 miles of the coast (of the mainland or of his Autonomous Region). -/
def arraisGoverna (tipo : TipoPesca) (tab : Nat) (capitaniaPropriaOuLimitrofe : Bool) (milhasDaCosta : Nat) :
    Bool :=
  match tipo with
  | .local => capitaniaPropriaOuLimitrofe
  | .costeira => decide (tab ≤ 35) && decide (milhasDaCosta ≤ 50)
  | .largo => false

/-- Source: Portaria 251/1989 [corpo] art. 17 n.º 4 e n.º 5 (vigor 1991-10-15). Arrais de pesca: marinheiro-pescador
with two years on local or coastal fishing vessels; pescador with five years and the qualification course;
transitionally, arrais de pesca costeira and de pesca local. -/
def acessoArrais (marinheiroPescador : Bool) (mesesLocalCosteira : Nat) (pescador : Bool) (meses : Nat)
    (curso eraArraisAntigo : Bool) : Bool :=
  eraArraisAntigo || (marinheiroPescador && decide (yrs 2 ≤ mesesLocalCosteira)) ||
    (pescador && decide (yrs 5 ≤ meses) && curso)

/-! ## Engine officers (arts. 24–27, 29) -/

inductive EngRole | chefe | primeiro | segundo | terceiro
  deriving DecidableEq, Repr

structure EngVessel where
  kW : Nat
  pesca : Bool
  deriving Repr

/-- Source: Portaria 251/1989 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Maquinista-chefe: chief engineer of any
power. -/
def maqChefeFuncoes : EngRole → EngVessel → Bool
  | .chefe, _ => true
  | _, _ => false

/-- Source: Portaria 251/1989 [corpo] art. 25 n.º 1 (vigor 1991-10-15). Maquinista de 1.ª: first engineer of any
power; chief engineer under 3000 kW. -/
def maq1Funcoes : EngRole → EngVessel → Bool
  | .primeiro, _ => true
  | .chefe, v => decide (v.kW < 3000)
  | _, _ => false

/-- Source: Portaria 251/1989 [corpo] art. 26 n.º 1 (vigor 1991-10-15). Maquinista de 2.ª: second engineer of any
power; first engineer under 3000 kW; chief engineer of fishing vessels under 2000 kW. -/
def maq2Funcoes : EngRole → EngVessel → Bool
  | .segundo, _ => true
  | .primeiro, v => decide (v.kW < 3000)
  | .chefe, v => v.pesca && decide (v.kW < 2000)
  | .terceiro, _ => false

/-- Source: Portaria 251/1989 [corpo] art. 27 n.º 1 (vigor 1991-10-15). Maquinista de 3.ª: third engineer of any
power; second engineer under 3000 kW; first engineer of fishing vessels under 2000 kW; chief engineer of fishing
vessels under 1250 kW. -/
def maq3Funcoes : EngRole → EngVessel → Bool
  | .terceiro, _ => true
  | .segundo, v => decide (v.kW < 3000)
  | .primeiro, v => v.pesca && decide (v.kW < 2000)
  | .chefe, v => v.pesca && decide (v.kW < 1250)

/-- The chief-engineer and first-engineer caps rise with the category. -/
theorem eng_caps_monotone (v : EngVessel) :
    (maq3Funcoes .chefe v = true → maq2Funcoes .chefe v = true) ∧
    (maq2Funcoes .chefe v = true → maq1Funcoes .chefe v = true) ∧
    (maq1Funcoes .chefe v = true → maqChefeFuncoes .chefe v = true) ∧
    (maq3Funcoes .primeiro v = true → maq2Funcoes .primeiro v = true) ∧
    (maq2Funcoes .primeiro v = true → maq1Funcoes .primeiro v = true) := by
  obtain ⟨k, p⟩ := v
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> cases p <;> simp [maq3Funcoes, maq2Funcoes, maq1Funcoes, maqChefeFuncoes] <;>
    omega

/-- Months of embarkation per modality (steam, motor). -/
structure PorModalidade where
  vapor : Nat
  motor : Nat
  deriving Repr

/-- Restrictions ("apostilha") per modality. -/
structure Restricoes where
  vapor : Bool
  motor : Bool
  deriving Repr

/-- Source: Portaria 251/1989 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Maquinista-chefe: maquinista de 1.ª with two
years, after obtaining that category, on vessels of at least 3000 kW (steam and/or motor). -/
def acessoMaqChefe (apos1_3000 : PorModalidade) : Bool := decide (yrs 2 ≤ apos1_3000.vapor + apos1_3000.motor)

/-- Source: Portaria 251/1989 [corpo] art. 24 n.º 4 e n.º 5 (vigor 1900-01-01). A modality is restricted unless it has
six months on ≥ 750 kW after maquinista de 3.ª and three months on ≥ 3000 kW after maquinista de 1.ª; the apostille
falls when the requirement is later met (recompute on the new experience). -/
def restr24 (apos3_750 apos1_3000 : PorModalidade) : Restricoes :=
  ⟨!(decide (6 ≤ apos3_750.vapor) && decide (3 ≤ apos1_3000.vapor)),
   !(decide (6 ≤ apos3_750.motor) && decide (3 ≤ apos1_3000.motor))⟩

/-- Source: Portaria 251/1989 [corpo] art. 25 n.º 2 e n.º 6 (vigor 1991-10-15). Maquinista de 1.ª: maquinista de 2.ª
with 18 months, after obtaining it, on vessels of at least 750 kW, and the CESE in Engenharia de Máquinas Marítimas
(or, for ENIDH curso geral holders, the ENIDH complementary course). -/
def acessoMaq1 (apos2_750 : PorModalidade) (h : Habilitacao) : Bool :=
  decide (18 ≤ apos2_750.vapor + apos2_750.motor) && (h.cese || (h.cursoGeralENIDH && h.cursoComplementarENIDH))

/-- Source: Portaria 251/1989 [corpo] art. 25 n.º 4 e n.º 5 (vigor 1991-10-15). A modality is restricted unless it has,
on ≥ 750 kW, three months after maquinista de 3.ª and three months after maquinista de 2.ª. -/
def restr25 (apos3_750 apos2_750 : PorModalidade) : Restricoes :=
  ⟨!(decide (3 ≤ apos3_750.vapor) && decide (3 ≤ apos2_750.vapor)),
   !(decide (3 ≤ apos3_750.motor) && decide (3 ≤ apos2_750.motor))⟩

/-- Source: Portaria 251/1989 [corpo] art. 26 n.º 2 (vigor 1991-10-15). Maquinista de 2.ª: maquinista de 3.ª with 18
months, after obtaining it, on vessels of at least 750 kW. -/
def acessoMaq2 (apos3_750 : PorModalidade) : Bool := decide (18 ≤ apos3_750.vapor + apos3_750.motor)

/-- Source: Portaria 251/1989 [corpo] art. 26 n.º 4 e n.º 5 (vigor 1991-10-15). A modality is restricted unless it has
three months on ≥ 750 kW. -/
def restr26 (apos3_750 : PorModalidade) : Restricoes :=
  ⟨!(decide (3 ≤ apos3_750.vapor)), !(decide (3 ≤ apos3_750.motor))⟩

/-- Source: Portaria 251/1989 [corpo] art. 27 n.º 2 (vigor 1991-10-15). Maquinista de 3.ª: praticante de maquinista
with one year of embarkation and approval by the ENIDH of a training report. -/
def acessoMaq3 (meses : Nat) (relatorioAprovado : Bool) : Bool := decide (yrs 1 ≤ meses) && relatorioAprovado

/-- Art. 24: whoever meets n.º 2 is restricted in at most one modality (time after 1.ª on ≥ 3000 kW is also time
after 3.ª on ≥ 750 kW). -/
theorem apostille_at_most_one_24 (a3 a1 : PorModalidade) (hv : a1.vapor ≤ a3.vapor) (hm : a1.motor ≤ a3.motor)
    (h : acessoMaqChefe a1 = true) : ¬ ((restr24 a3 a1).vapor = true ∧ (restr24 a3 a1).motor = true) := by
  obtain ⟨v3, m3⟩ := a3
  obtain ⟨v1, m1⟩ := a1
  simp only [acessoMaqChefe, restr24, yrs, decide_eq_true_eq, Bool.not_eq_true', Bool.and_eq_false_iff,
    decide_eq_false_iff_not] at *
  omega

/-- Art. 25: whoever meets n.º 2 is restricted in at most one modality. -/
theorem apostille_at_most_one_25 (a3 a2 : PorModalidade) (hv : a2.vapor ≤ a3.vapor) (hm : a2.motor ≤ a3.motor)
    (h : decide (18 ≤ a2.vapor + a2.motor) = true) :
    ¬ ((restr25 a3 a2).vapor = true ∧ (restr25 a3 a2).motor = true) := by
  obtain ⟨v3, m3⟩ := a3
  obtain ⟨v2, m2⟩ := a2
  simp only [restr25, decide_eq_true_eq, Bool.not_eq_true', Bool.and_eq_false_iff,
    decide_eq_false_iff_not] at *
  omega

/-- Art. 26: whoever meets n.º 2 is restricted in at most one modality. -/
theorem apostille_at_most_one_26 (a3 : PorModalidade) (h : acessoMaq2 a3 = true) :
    ¬ ((restr26 a3).vapor = true ∧ (restr26 a3).motor = true) := by
  obtain ⟨v3, m3⟩ := a3
  simp only [acessoMaq2, restr26, decide_eq_true_eq, Bool.not_eq_true', decide_eq_false_iff_not] at *
  omega

/-- Art. 24 n.º 5: more experience never adds a restriction. -/
theorem restr24_antitone (a3 a1 b3 b1 : PorModalidade) (h3v : a3.vapor ≤ b3.vapor) (h1v : a1.vapor ≤ b1.vapor)
    (h3m : a3.motor ≤ b3.motor) (h1m : a1.motor ≤ b1.motor) :
    ((restr24 b3 b1).vapor = true → (restr24 a3 a1).vapor = true) ∧
    ((restr24 b3 b1).motor = true → (restr24 a3 a1).motor = true) := by
  obtain ⟨av3, am3⟩ := a3
  obtain ⟨av1, am1⟩ := a1
  obtain ⟨bv3, bm3⟩ := b3
  obtain ⟨bv1, bm1⟩ := b1
  simp only [restr24, Bool.not_eq_true', Bool.and_eq_false_iff, decide_eq_false_iff_not] at *
  omega

/-- Source: Portaria 251/1989 [corpo] art. 29 n.º 1 (vigor 1991-10-15). Motorista prático de 1.ª, within the NCN, TL,
local tugs and auxiliaries and fishing, on internal-combustion propulsion: second engineer under 2000 kW, first under
1500 kW, chief under 1250 kW. -/
def motoristaPratico1Funcoes (r : EngRole) (kW : Nat) (ambitoPermitido combustaoInterna : Bool) : Bool :=
  ambitoPermitido && combustaoInterna &&
    match r with
    | .segundo => decide (kW < 2000)
    | .primeiro => decide (kW < 1500)
    | .chefe => decide (kW < 1250)
    | .terceiro => false

/-- Source: Portaria 251/1989 [corpo] art. 29 n.º 2 e n.º 3 (vigor 1991-10-15). Motorista prático de 1.ª: motorista
prático de 2.ª with three years and the qualification course; or maquinista prático de 1.ª passing an exam on the
course subjects. -/
def acessoMotoristaPratico1 (motorista2 : Bool) (meses : Nat) (curso maquinistaPratico1 exame : Bool) : Bool :=
  (motorista2 && decide (yrs 3 ≤ meses) && curso) || (maquinistaPratico1 && exame)

end Law.Acts.Portaria_251_1989.P013
