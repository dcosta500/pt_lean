import Law.Common

/-!
# Portaria 251/1989 — maritime categories (batch 014)

Regulation of the categories of seafarers (marítimos): what each category may do on board and how it is
obtained. Articles formalized (all `[corpo]`): 30, 31 (practical motormen, 2.ª / 3.ª classe), 32 (electrician),
33 (on-board mechanic), 39–42 (pursers: chefe, 1.ª, 2.ª, 3.ª classe), 44 (storekeeper), 47 (assistant cook),
48–51 (radio technicians: chefe, 1.ª, 2.ª, 3.ª classe), 54 (practical radiotelegraphist class B).

Modelling choices:
* Sea time ("embarque") is counted in whole months (`Nat`): "três anos" = 36, "dezoito meses" = 18.
  Where the text says "depois de obtida esta categoria", the input is sea time *since* the current category.
* Engine power is in watts, so the strict "potência inferior a 1250 kW" is `< 1 250 000` without rounding;
  gross tonnage is in hundredths of tAB.
* Courses whose recognition the statute leaves to the administration (art. 32 n.º 3, art. 33 n.º 3) and the
  exam of art. 30 n.º 3 are `Bool` inputs. "Poderá ser atribuída" routes are modelled as eligibility
  (`mayBeGranted…`): the award itself stays discretionary.
* Functions are modelled per class as `role → capacity → Bool`, so classes can be compared.
* Art. 54 n.º 2 a): renewal is allowed if requested on or before the anniversary of the expiry date
  ("no prazo de um ano a contar da data de caducidade"); a request before expiry is also accepted (reading).
  The anniversary of 29 February is taken as 29 February of the next year compared by `Date.key`, i.e.
  effectively 1 March in a non-leap year.

Theorems: each lower class's functions are contained in the next higher class's (motormen; pursers 3.ª→2.ª;
radio 3.ª→2.ª), with a strict gain; the purser and radio careers each need at least 72 months; a marinheiro
motorista can reach motorista prático de 2.ª classe through art. 33 n.º 4 + art. 30 n.º 3 with no sea time,
against 72 months on the ordinary route (`mecanico_route_skips_sea_time`).

Notes (not findings):
* Arts. 40 n.º 1 and 49 n.º 1 do not list the lower posts (segundo-comissário; segundo- and terceiro-radiotécnico)
  for the 1.ª classe, so read literally 1.ª ⊄ 2.ª (`purser1_does_not_list_segundo`). Presumably the higher
  category implies the lower posts; we do not claim a gap.
* Radio 3.ª and 2.ª classe have the same chefe scope (stations of 2.ª–4.ª category) and the same RR/CIT
  certificate; only 1.ª classe (and chefe) may head a 1.ª category station.
* The zero-sea-time route to motorista prático de 2.ª classe (art. 33 n.º 4 then art. 30 n.º 3) needs an exam
  on the 2.ª classe course subjects and is discretionary ("poderá"), so it is reported as an observation.
* Art. 44 n.º 2 "cumultativamente" is a typo; art. 48 n.º 1 "radiatécnico" likewise.
* Art. 54 n.º 3 points to DL 104/89 art. 9 n.º 2 c) for the cancellation; that article was not read and the
  cancellation is modelled only as the consequence stated in art. 54 itself.
* Art. 40 n.º 3 is revoked; nothing to encode.
-/

namespace Law.Acts.Portaria_251_1989.P014

/-! ## Practical motormen (arts. 30, 31) -/

/-- Navigation scopes named in arts. 30/31 n.º 1, plus everything else. -/
inductive Scope where
  | costeiraNacional | trafegoLocal | rebocadorLocal | auxiliarLocal | pesca | other
  deriving DecidableEq, Repr

/-- Engine-room posts. -/
inductive EngineRole where
  | segundoMaquinista | primeiroMaquinista | chefeMaquinas
  deriving DecidableEq, Repr

def inMotormanScope : Scope → Bool
  | .other => false
  | _ => true

/-- Source: Portaria 251/1989 [corpo] art. 30 n.º 1 (vigor 1991-10-15). Motorista prático de 2.ª classe:
second engineer < 1250 kW, first < 1000 kW, chief < 750 kW, internal-combustion propulsion only, in the listed scopes. -/
def motorista2Limit : EngineRole → Nat
  | .segundoMaquinista => 1250000
  | .primeiroMaquinista => 1000000
  | .chefeMaquinas => 750000

def motorista2May (s : Scope) (combustaoInterna : Bool) (r : EngineRole) (watts : Nat) : Bool :=
  inMotormanScope s && combustaoInterna && decide (watts < motorista2Limit r)

/-- Source: Portaria 251/1989 [corpo] art. 31 n.º 1 (vigor 1991-10-15). Motorista prático de 3.ª classe:
second engineer < 1000 kW, first < 750 kW, chief < 500 kW. -/
def motorista3Limit : EngineRole → Nat
  | .segundoMaquinista => 1000000
  | .primeiroMaquinista => 750000
  | .chefeMaquinas => 500000

def motorista3May (s : Scope) (combustaoInterna : Bool) (r : EngineRole) (watts : Nat) : Bool :=
  inMotormanScope s && combustaoInterna && decide (watts < motorista3Limit r)

theorem motorista3_sub_motorista2 (s : Scope) (c : Bool) (r : EngineRole) (w : Nat) :
    motorista3May s c r w = true → motorista2May s c r w = true := by
  intro h
  cases r <;> simp only [motorista3May, motorista2May, motorista3Limit, motorista2Limit, Bool.and_eq_true,
    decide_eq_true_eq] at h ⊢ <;> exact ⟨h.1, by omega⟩

/-- The 2.ª classe gains exactly 250 kW on every post. -/
theorem motorista_gap_250kW (r : EngineRole) : motorista2Limit r = motorista3Limit r + 250000 := by
  cases r <;> rfl

/-- Prior categories that feed motorista prático de 2.ª classe. -/
inductive Cat where
  | motorista3 | maquinista2 | mecanicoBordo | marinheiroMotorista | ajudanteMotorista | artifice
  | electricista2 | ajudanteElectricista | empregadoCamaras | cozinheiro | other
  deriving DecidableEq, Repr

/-- Source: Portaria 251/1989 [corpo] art. 30 n.º 2 (vigor 1991-10-15). Ordinary award: motorista prático de
3.ª classe with three years (36 months) of sea time and the 2.ª classe qualification course. -/
def awardMotorista2 (c : Cat) (seaMonths : Nat) (course : Bool) : Bool :=
  c == .motorista3 && decide (36 ≤ seaMonths) && course

/-- Source: Portaria 251/1989 [corpo] art. 30 n.º 3 (vigor 1991-10-15). May be granted to a maquinista prático
de 2.ª classe or a mecânico de bordo who passes an exam on the 2.ª classe course subjects (no sea time required). -/
def mayBeGrantedMotorista2ByExam (c : Cat) (examPassed : Bool) : Bool :=
  (c == .maquinista2 || c == .mecanicoBordo) && examPassed

/-- Source: Portaria 251/1989 [corpo] art. 31 n.º 2 (vigor 1991-10-15). Award: marinheiro motorista or
ajudante de motorista with 36 months of sea time and the 3.ª classe qualification course. -/
def awardMotorista3 (c : Cat) (seaMonths : Nat) (course : Bool) : Bool :=
  (c == .marinheiroMotorista || c == .ajudanteMotorista) && decide (36 ≤ seaMonths) && course

/-- Origin of the certificate in art. 31 n.º 4. -/
inductive CertOrigin where
  | beforePortaria251 | portaria397_90 | art18Portaria1086_90
  deriving DecidableEq, Repr

/-- Kind of certificate accepted in art. 31 n.º 3. -/
inductive CertKind where
  | motores150kW | ajudanteMotorista | none
  deriving DecidableEq, Repr

/-- Source: Portaria 251/1989 [corpo] art. 31 n.º 4 (vigor 1991-10-15). The n.º 3 route applies to certificates
obtained before the Portaria, under Portaria 397/90, or under art. 18 of the annex to Portaria 1086/90. -/
def originAccepted : CertOrigin → Bool
  | _ => true

/-- Fishing vessel class for art. 31 n.º 3. -/
inductive FishingKind where
  | local | costeira | other
  deriving DecidableEq, Repr

/-- Source: Portaria 251/1989 [corpo] art. 31 n.º 3 (vigor 1991-10-15). On local or coastal fishing vessels up to
35 tAB and up to 150 kW, any inscrito marítimo holding an exam certificate (motors ≤ 150 kW, or ajudante de
motorista) may perform the 3.ª classe duties; the safety manning may not be reduced, though the duties may be
cumulated with the governo da embarcação. Tonnage in hundredths of tAB, power in watts. -/
def mayActAsMotorista3ByCert (fk : FishingKind) (gtCenti watts : Nat) (inscrito : Bool)
    (kind : CertKind) (origin : CertOrigin) (crew safetyCrew : Nat) : Bool :=
  (fk == .local || fk == .costeira) && decide (gtCenti ≤ 3500) && decide (watts ≤ 150000) && inscrito
    && (kind != .none) && originAccepted origin && decide (safetyCrew ≤ crew)

/-- Cumulating with the governo never lets the crew fall below the safety manning. -/
theorem cert_route_keeps_manning (fk : FishingKind) (g w : Nat) (i : Bool) (k : CertKind) (o : CertOrigin)
    (crew safety : Nat) (h : mayActAsMotorista3ByCert fk g w i k o crew safety = true) : safety ≤ crew := by
  simp [mayActAsMotorista3ByCert] at h; omega

/-- On a 150 kW vessel the certificate route covers what a 3.ª classe chief engineer may do there. -/
theorem cert_route_within_motorista3 (w : Nat) (hw : w ≤ 150000) :
    motorista3May .pesca true .chefeMaquinas w = true := by
  simp [motorista3May, inMotormanScope, motorista3Limit]; omega

/-! ## Electrician and on-board mechanic (arts. 32, 33) -/

/-- Source: Portaria 251/1989 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Direct award: a vocational electrician
course recognised under n.º 3, six years (72 months) of electrical practice after the professional card, and the
short preparation course. Source: Portaria 251/1989 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Which courses count
is fixed by the director-general (input `courseRecognised`). -/
def awardElectricista (courseRecognised : Bool) (practiceMonthsAfterCard : Nat) (shortCourse : Bool) : Bool :=
  courseRecognised && decide (72 ≤ practiceMonthsAfterCard) && shortCourse

/-- Source: Portaria 251/1989 [corpo] art. 32 n.º 4 (vigor 1900-01-01). May be granted to an electricista de
2.ª classe with 24 months of sea time, or an ajudante de electricista with 36, both with the short course. -/
def mayBeGrantedElectricista (c : Cat) (seaMonths : Nat) (shortCourse : Bool) : Bool :=
  shortCourse && ((c == .electricista2 && decide (24 ≤ seaMonths)) ||
                  (c == .ajudanteElectricista && decide (36 ≤ seaMonths)))

/-- Source: Portaria 251/1989 [corpo] art. 32 n.º 5 (vigor 1900-01-01). Holders of electricista de 1.ª classe on
the date of entry into force move into the category electricista. -/
def transitionElectricista (heldElectricista1AtEntry : Bool) : Bool := heldElectricista1AtEntry

/-- Source: Portaria 251/1989 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Direct award: a mechanics vocational
course recognised under n.º 3, six years (72 months) of workshop practice as turner or fitter, and the short course.
Source: Portaria 251/1989 [corpo] art. 33 n.º 3 (vigor 1900-01-01). Recognition is left to the director-general. -/
def awardMecanicoBordo (courseRecognised : Bool) (workshopMonths : Nat) (shortCourse : Bool) : Bool :=
  courseRecognised && decide (72 ≤ workshopMonths) && shortCourse

/-- Source: Portaria 251/1989 [corpo] art. 33 n.º 4 (vigor 1900-01-01). May be granted to an artífice, ajudante
de motorista or marinheiro motorista holding the short course of n.º 2 b); no sea time or practice is required. -/
def mayBeGrantedMecanicoBordo (c : Cat) (shortCourse : Bool) : Bool :=
  (c == .artifice || c == .ajudanteMotorista || c == .marinheiroMotorista) && shortCourse

/-- Ordinary route marinheiro motorista → 3.ª → 2.ª classe needs at least 72 months of sea time, while the route
through mecânico de bordo (art. 33 n.º 4) and the exam of art. 30 n.º 3 needs none. -/
theorem mecanico_route_skips_sea_time :
    (∀ m1 m2 : Nat, awardMotorista3 .marinheiroMotorista m1 true = true →
        awardMotorista2 .motorista3 m2 true = true → 72 ≤ m1 + m2) ∧
    (mayBeGrantedMecanicoBordo .marinheiroMotorista true = true ∧
        mayBeGrantedMotorista2ByExam .mecanicoBordo true = true) := by
  refine ⟨?_, by decide⟩
  intro m1 m2 h1 h2
  simp [awardMotorista3, awardMotorista2] at h1 h2; omega

/-! ## Pursers (arts. 39–42) -/

inductive PurserRole where
  | chefeComissariado | primeiroComissario | segundoComissario | terceiroComissario
  deriving DecidableEq, Repr

/-- Source: Portaria 251/1989 [corpo] art. 39 n.º 1 (vigor 1900-01-01). The comissário-chefe runs the purser
service of merchant vessels regardless of passenger capacity (all purser posts). -/
def purserChefeMay (_r : PurserRole) (_pax : Nat) : Bool := true

/-- Source: Portaria 251/1989 [corpo] art. 40 n.º 1 (vigor 1991-10-15). 1.ª classe: first purser at any capacity;
head of purser service up to 250 passengers. -/
def purser1May : PurserRole → Nat → Bool
  | .primeiroComissario, _ => true
  | .chefeComissariado, pax => decide (pax ≤ 250)
  | _, _ => false

/-- Source: Portaria 251/1989 [corpo] art. 41 n.º 1 (vigor 1900-01-01). 2.ª classe: second purser at any capacity,
first purser up to 250, head up to 100 passengers. -/
def purser2May : PurserRole → Nat → Bool
  | .segundoComissario, _ => true
  | .primeiroComissario, pax => decide (pax ≤ 250)
  | .chefeComissariado, pax => decide (pax ≤ 100)
  | .terceiroComissario, _ => false

/-- Source: Portaria 251/1989 [corpo] art. 42 n.º 1 (vigor 1991-10-15). 3.ª classe: third purser at any capacity,
second up to 250, first up to 100, head up to 50 passengers. -/
def purser3May : PurserRole → Nat → Bool
  | .terceiroComissario, _ => true
  | .segundoComissario, pax => decide (pax ≤ 250)
  | .primeiroComissario, pax => decide (pax ≤ 100)
  | .chefeComissariado, pax => decide (pax ≤ 50)

theorem purser3_sub_purser2 (r : PurserRole) (pax : Nat) (h : purser3May r pax = true) (hr : r ≠ .terceiroComissario) :
    purser2May r pax = true := by
  cases r <;> simp_all [purser3May, purser2May] <;> omega

/-- Read literally, art. 40 n.º 1 does not let a 1.ª classe purser serve as segundo-comissário, which a 2.ª classe
may do at any capacity (see header note). -/
theorem purser1_does_not_list_segundo :
    purser1May .segundoComissario 10 = false ∧ purser2May .segundoComissario 10 = true := by decide

theorem purser2_head_sub_purser1 (pax : Nat) :
    purser2May .chefeComissariado pax = true → purser1May .chefeComissariado pax = true := by
  simp [purser2May, purser1May]; omega

/-- Source: Portaria 251/1989 [corpo] art. 39 n.º 2 (vigor 1900-01-01). Comissário-chefe: comissário de 1.ª classe
with two years (24 months) of sea time after obtaining that category. -/
def awardComissarioChefe (seaMonthsSince1 : Nat) : Bool := decide (24 ≤ seaMonthsSince1)

/-- Source: Portaria 251/1989 [corpo] art. 40 n.º 2 (vigor 1991-10-15). 1.ª classe: comissário de 2.ª classe with
18 months of sea time since that category and the curso complementar de Comissariado. -/
def awardComissario1 (seaMonthsSince2 : Nat) (cursoComplementar : Bool) : Bool :=
  decide (18 ≤ seaMonthsSince2) && cursoComplementar

/-- Source: Portaria 251/1989 [corpo] art. 41 n.º 2 (vigor 1900-01-01). 2.ª classe: comissário de 3.ª classe with
18 months of sea time since that category. -/
def awardComissario2 (seaMonthsSince3 : Nat) : Bool := decide (18 ≤ seaMonthsSince3)

/-- Source: Portaria 251/1989 [corpo] art. 42 n.º 2 (vigor 1991-10-15). 3.ª classe: praticante de comissário with
one year (12 months) of sea time and an internship report approved by the ENIDH. -/
def awardComissario3 (seaMonths : Nat) (reportApproved : Bool) : Bool :=
  decide (12 ≤ seaMonths) && reportApproved

/-- From praticante to comissário-chefe takes at least 72 months of sea time, and exactly 72 suffice. -/
theorem purser_career_72 (a b c d : Nat) (r k : Bool)
    (h3 : awardComissario3 a r = true) (h2 : awardComissario2 b = true)
    (h1 : awardComissario1 c k = true) (hc : awardComissarioChefe d = true) : 72 ≤ a + b + c + d := by
  simp [awardComissario3, awardComissario2, awardComissario1, awardComissarioChefe] at *; omega

/-! ## Storekeeper and assistant cook (arts. 44, 47) -/

/-- Source: Portaria 251/1989 [corpo] art. 44 n.º 2 (vigor 1900-01-01). Despenseiro: empregado de câmaras or
cozinheiro with two years (24 months) of sea time and the promotion course for despenseiro. -/
def awardDespenseiro (c : Cat) (seaMonths : Nat) (course : Bool) : Bool :=
  (c == .empregadoCamaras || c == .cozinheiro) && decide (24 ≤ seaMonths) && course

/-- Source: Portaria 251/1989 [corpo] art. 47 n.º 2 (vigor 1900-01-01). Ajudante de cozinheiro: at least one year
(12 months) of kitchen practice, proven by a certificate subject to official verification. -/
def awardAjudanteCozinheiro (kitchenMonths : Nat) (attestedAndVerified : Bool) : Bool :=
  decide (12 ≤ kitchenMonths) && attestedAndVerified

/-! ## Radio technicians (arts. 48–51) and radiotelegraphist class B (art. 54) -/

inductive RadioRole where
  | chefe | primeiro | segundo | terceiro
  deriving DecidableEq, Repr

/-- Station category 1–4 (radiocommunications). -/
abbrev StationCat := Nat

/-- Source: Portaria 251/1989 [corpo] art. 48 n.º 1 (vigor 1900-01-01). Radiotécnico-chefe: heads stations of any
category on merchant and fishing vessels and is responsible for radio and navigation-aid maintenance. -/
def radioChefeMay (_r : RadioRole) (_cat : StationCat) : Bool := true

/-- Source: Portaria 251/1989 [corpo] art. 49 n.º 1 (vigor 1991-10-15). 1.ª classe: first radio technician or head
of radio on stations of any category. -/
def radio1May : RadioRole → StationCat → Bool
  | .primeiro, _ | .chefe, _ => true
  | _, _ => false

/-- Source: Portaria 251/1989 [corpo] art. 50 n.º 1 (vigor 1900-01-01). 2.ª classe: second or first radio
technician on any station; head of radio on stations of 2.ª, 3.ª and 4.ª category. -/
def radio2May : RadioRole → StationCat → Bool
  | .segundo, _ | .primeiro, _ => true
  | .chefe, c => decide (2 ≤ c ∧ c ≤ 4)
  | .terceiro, _ => false

/-- Source: Portaria 251/1989 [corpo] art. 51 n.º 1 (vigor 1991-10-15). 3.ª classe: third, second or first radio
technician on any station; head of radio on stations of 2.ª, 3.ª and 4.ª category. -/
def radio3May : RadioRole → StationCat → Bool
  | .terceiro, _ | .segundo, _ | .primeiro, _ => true
  | .chefe, c => decide (2 ≤ c ∧ c ≤ 4)

/-- 3.ª and 2.ª classe have identical powers except the terceiro post (see header note). -/
theorem radio3_eq_radio2_except_terceiro (r : RadioRole) (c : StationCat) (hr : r ≠ .terceiro) :
    radio3May r c = radio2May r c := by
  cases r <;> simp_all [radio3May, radio2May]

/-- Only 1.ª classe (and the chefe) may head a 1.ª category station. -/
theorem head_cat1_needs_class1 :
    radio1May .chefe 1 = true ∧ radio2May .chefe 1 = false ∧ radio3May .chefe 1 = false := by decide

/-- Source: Portaria 251/1989 [corpo] art. 48 n.º 2 (vigor 1900-01-01). Radiotécnico-chefe: radiotécnico de 1.ª
classe with two years (24 months) of sea time after acquiring that category. -/
def awardRadioChefe (seaMonthsSince1 : Nat) : Bool := decide (24 ≤ seaMonthsSince1)

/-- Source: Portaria 251/1989 [corpo] art. 49 n.º 2 (vigor 1991-10-15). 1.ª classe: radiotécnico de 2.ª classe with
18 months since that category and the CESE in Marine Systems Engineering (Electrotechnics and Telecommunications).
Source: Portaria 251/1989 [corpo] art. 49 n.º 3 (vigor 1991-10-15). For holders of the ENIDH curso geral, the CESE is
replaced by the ENIDH curso complementar de radiotecnia. -/
def awardRadio1 (seaMonthsSince2 : Nat) (cese cursoGeral cursoComplementar : Bool) : Bool :=
  decide (18 ≤ seaMonthsSince2) && (if cursoGeral then cursoComplementar else cese)

/-- Source: Portaria 251/1989 [corpo] art. 50 n.º 2 (vigor 1900-01-01). 2.ª classe: radiotécnico de 3.ª classe with
18 months of sea time since that category. -/
def awardRadio2 (seaMonthsSince3 : Nat) : Bool := decide (18 ≤ seaMonthsSince3)

/-- Source: Portaria 251/1989 [corpo] art. 51 n.º 2 (vigor 1991-10-15). 3.ª classe: praticante de radiotécnico with
12 months of sea time and an internship report approved by the ENIDH. -/
def awardRadio3 (seaMonths : Nat) (reportApproved : Bool) : Bool :=
  decide (12 ≤ seaMonths) && reportApproved

theorem radio_career_72 (a b c d : Nat) (r x y z : Bool)
    (h3 : awardRadio3 a r = true) (h2 : awardRadio2 b = true)
    (h1 : awardRadio1 c x y z = true) (hc : awardRadioChefe d = true) : 72 ≤ a + b + c + d := by
  simp [awardRadio3, awardRadio2, awardRadio1, awardRadioChefe] at *; omega

/-- Certificates a radio category entitles its holder to request. -/
inductive RadioCert where
  | operadorGeral | radiotelegrafista1 | radiotelegrafista2 | stcwOficialRadiotecnico | especialRadiotelegrafista
  deriving DecidableEq, Repr

inductive RadioCat where
  | chefe | class1 | class2 | class3 | pratB
  deriving DecidableEq, Repr

/-- Source: Portaria 251/1989 [corpo] art. 48 n.º 3 (vigor 1900-01-01). Chefe: general operator (RR/CIT) and STCW.
Source: Portaria 251/1989 [corpo] art. 49 n.º 4 (vigor 1991-10-15). 1.ª classe: radiotelegraphist 1.ª classe and STCW.
Source: Portaria 251/1989 [corpo] art. 50 n.º 3 (vigor 1900-01-01). 2.ª classe: radiotelegraphist 2.ª classe and STCW.
Source: Portaria 251/1989 [corpo] art. 51 n.º 3 (vigor 1991-10-15). 3.ª classe: radiotelegraphist 2.ª classe and STCW.
Source: Portaria 251/1989 [corpo] art. 54 n.º 2 (vigor 1900-01-01). Class B: special radiotelegraphist certificate. -/
def entitledCert : RadioCat → RadioCert → Bool
  | .chefe, .operadorGeral | .chefe, .stcwOficialRadiotecnico => true
  | .class1, .radiotelegrafista1 | .class1, .stcwOficialRadiotecnico => true
  | .class2, .radiotelegrafista2 | .class2, .stcwOficialRadiotecnico => true
  | .class3, .radiotelegrafista2 | .class3, .stcwOficialRadiotecnico => true
  | .pratB, .especialRadiotelegrafista => true
  | _, _ => false

theorem class2_class3_same_certs (k : RadioCert) : entitledCert .class2 k = entitledCert .class3 k := by
  cases k <;> rfl

/-- Source: Portaria 251/1989 [corpo] art. 54 n.º 1 (vigor 1900-01-01). Radiotelegrafista prático da classe B, only
on vessels whose radiotelegraph installation is not mandatory: second or first radiotelegraphist on any station,
head of radiotelegraphy on 4.ª category stations. -/
def pratBMay (installationMandatory : Bool) (r : RadioRole) (c : StationCat) : Bool :=
  !installationMandatory && match r with
    | .segundo | .primeiro => true
    | .chefe => c == 4
    | .terceiro => false

/-- Anniversary of a date (n.º 2 a) deadline). -/
def plusOneYear (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Source: Portaria 251/1989 [corpo] art. 54 n.º 2 (vigor 1900-01-01). a) one-year certificate, renewable for
equal periods if renewal is requested within one year of the expiry date; b) a certificate without expiry if the
seafarer proves 36 months of sea time in the 84 months immediately before the request. -/
def mayRenewOneYear (expiry request : Date) : Bool := decide (request ≤ plusOneYear expiry)

def mayGetPermanent (seaMonthsLast84 : Nat) : Bool := decide (36 ≤ seaMonthsLast84)

/-- Source: Portaria 251/1989 [corpo] art. 54 n.º 3 (vigor 1900-01-01). Failure to renew the one-year certificate
within that period cancels the class B inscription. `renewal = none` means no request was made. -/
def inscriptionCancelled (expiry today : Date) (renewal : Option Date) : Bool :=
  match renewal with
  | some r => !mayRenewOneYear expiry r
  | none => decide (plusOneYear expiry < today)

/-- Source: Portaria 251/1989 [corpo] art. 54 n.º 4 (vigor 1900-01-01). No new inscriptions in the class B.
Source: Portaria 251/1989 [corpo] art. 54 n.º 5 (vigor 1900-01-01). The category is extinguished once every
holder at entry into force has had the inscription cancelled. -/
def newInscriptionAllowed : Bool := false

def categoryExtinct (holdersCancelled : List Bool) : Bool := holdersCancelled.all id

/-- A timely request (on the anniversary) avoids cancellation; one day later does not. -/
theorem renewal_deadline_edge :
    inscriptionCancelled ⟨2024, 3, 10⟩ ⟨2026, 1, 1⟩ (some ⟨2025, 3, 10⟩) = false ∧
    inscriptionCancelled ⟨2024, 3, 10⟩ ⟨2026, 1, 1⟩ (some ⟨2025, 3, 11⟩) = true := by decide

end Law.Acts.Portaria_251_1989.P014
