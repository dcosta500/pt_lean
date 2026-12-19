import Law.Common

/-!
# DL 54/2005 — Regulamento do Número e Chapa de Matrícula, batch 007

## Articles formalized ([anexo])
3 (registration-number formats by assignment era, industrial-machine class suffix, optional and supplementary
electronic registration devices), 5 (which annex/model of plate applies by vehicle kind and assignment date,
colours, continued validity of old plates), 6 (export and diplomatic colour overrides), 7 (number and position of
plates, 200–1200 mm window, immovable fixing, machine exception), 9 (homologation, reduced plates with characters
≥ 60 mm, no alterations), 16 (sale conditions, 5-year record retention), 22 (24-hour publication of detector
locations).

Triaged: [decreto] art. 4 (competence of ASAE / inspector-general; n.º 3 only refers the split of coimas to the RJCE).

## Modelling choices and readings
* Art. 3 n.º 2 c) ("a partir do fim da utilização do modelo referido na alínea anterior") and n.º 4 ("quando se
  esgotarem os números") have no fixed date: they are parameters `startC` (first day of 00-AA-00) and `startD`
  (first day of AA-00-AA). Art. 5 n.º 1 c)/d) keys on the same `startD`. `Params.wf` assumes the chronology
  1992-03-01 < startC ≤ startD and 1998-01-01 ≤ startD.
* A group is either two digits or two letters, so the format of a number is read off its groups; the letter
  alphabet is not stated and letters are left as `Char`.
* Art. 5 n.º 6 / 8 / 10 / 11 "a partir da data a que se refere a alínea d) do n.º 1" is read as keyed on the
  registration date of the vehicle (consistent with n.º 12, which keeps older plates valid).
* Art. 5 n.º 10 (motorcycles > 50 cm³ and tricycles registered from 2007-01-01) refines n.º 1 c)/d): for those
  vehicles only the named model is allowed. N.º 9 (tricycles with suitable width) adds model i as an alternative.
* Art. 5 n.º 12 "modelo correspondente, constante do anexo V": read as a model the same vehicle would be allowed
  if registered on `startD`.
* Art. 7 n.º 3 "se tal não for possível" and n.º 4 / 7 "razões construtivas ou funcionais" are Bool inputs; a DGV
  authorisation under n.º 4 relaxes the position rules (n.º 1–3) but never n.º 5 (immovable and unobscured).
* Art. 22: "no prazo máximo de vinte e quatro horas" has no stated trigger; read as hours from installation.
* Art. 16 n.º 3 "período mínimo de cinco anos" counted as calendar anniversaries of the record date.

## Notes (not findings)
* Art. 3 n.º 2 a)/b) switch formats on 1992-03-01 while art. 5 n.º 1 a)/b) switch plate annex on 1992-01-01:
  numbers assigned in January–February 1992 are letters-first but take annex III plates
  (`jan_feb_1992_old_format_annex_III`). Two different criteria, not a conflict.
* Art. 5 n.º 3 gives colours for models i–iv of annexes III and V, n.º 4 for models I–II of annex IV; no colour is
  stated for annex IV models iii–v, nor annex V model vi (n.º 5 and 7 are revoked). `baseColours` returns `none`.
* Art. 6 n.º 1 (export) uses the same yellow/black scheme as mopeds under art. 5 n.º 6
  (`export_same_colours_as_moped`); the format/model differs, so it is only noted.
* Art. 6 n.º 2 covers automobiles, trailers and motorcycles > 50 cm³ only (not tricycles).
* Art. 7 n.º 7 allows removable plates on industrial machines despite n.º 5 "em circunstância alguma"; it is an
  express exception (`removable_only_machines`).
* The DB vigor of art. 6, 7, 16 is 1900-01-01 (DB placeholder for the original text).

## Findings
None.

## Left out
The plate drawings and dimensions of annexes II–V (not in the batch), the technical characteristics fixed by
despacho (art. 9 n.º 2), the class letters of the machine regulation (art. 3 n.º 3, a parameter), the model of the
sales register (art. 16 n.º 2).
-/

namespace Law.Acts.DL_54_2005.P007

open Law

theorem dle (a b : Date) : (a ≤ b) = (a.key ≤ b.key) := rfl
theorem dlt (a b : Date) : (a < b) = (a.key < b.key) := rfl

/-! ## Art. 3 — registration number -/

/-- A two-character group of a registration number. -/
inductive Group where
  | digits (a b : Fin 10)
  | letters (a b : Char)
  deriving DecidableEq, Repr

inductive Kind where
  | D | L
  deriving DecidableEq, Repr

def Group.kind : Group → Kind
  | .digits .. => .D
  | .letters .. => .L

/-- A registration number: three groups separated by dashes. -/
structure Plate where
  g1 : Group
  g2 : Group
  g3 : Group
  deriving DecidableEq, Repr

/-- The four formats of art. 3. -/
inductive Fmt where
  | lettersFirst   -- AA-00-00, n.º 2 a)
  | lettersLast    -- 00-00-AA, n.º 2 b)
  | lettersMiddle  -- 00-AA-00, n.º 2 c)
  | digitsMiddle   -- AA-00-AA, n.º 4
  deriving DecidableEq, Repr

/-- Source: DL 54/2005 [anexo] art. 3 n.º 1 (vigor 2020-01-15). Group pattern of each format (n.º 1-2: two digit
groups and one letter group; n.º 4: two letter groups around a central digit group). -/
def Fmt.pattern : Fmt → Kind × Kind × Kind
  | .lettersFirst => (.L, .D, .D)
  | .lettersLast => (.D, .D, .L)
  | .lettersMiddle => (.D, .L, .D)
  | .digitsMiddle => (.L, .D, .L)

def Plate.pattern (p : Plate) : Kind × Kind × Kind := (p.g1.kind, p.g2.kind, p.g3.kind)

def Plate.hasFmt (p : Plate) (f : Fmt) : Prop := p.pattern = f.pattern

instance (p : Plate) (f : Fmt) : Decidable (p.hasFmt f) := inferInstanceAs (Decidable (_ = _))

/-- Undated switch points of art. 3 n.º 2 c) and n.º 4 (shared by art. 5 n.º 1 c)/d)). -/
structure Params where
  /-- first assignment date of the 00-AA-00 model (end of use of 00-00-AA) -/
  startC : Date
  /-- first assignment date of the AA-00-AA model (00-AA-00 exhausted) -/
  startD : Date

/-- Chronology assumed for the parameters (not stated in the text). -/
def Params.wf (p : Params) : Prop :=
  (⟨1992, 3, 1⟩ : Date) < p.startC ∧ p.startC ≤ p.startD ∧ (⟨1998, 1, 1⟩ : Date) ≤ p.startD

/-- Source: DL 54/2005 [anexo] art. 3 n.º 2 (vigor 2020-01-15). Format by assignment date: a) until 1992-02-29,
b) from 1992-03-01, c) from the end of use of b), and n.º 4 once the c) numbers are exhausted. -/
def formatFor (p : Params) (d : Date) : Fmt :=
  if d ≤ ⟨1992, 2, 29⟩ then .lettersFirst
  else if d < p.startC then .lettersLast
  else if d < p.startD then .lettersMiddle
  else .digitsMiddle

/-- Source: DL 54/2005 [anexo] art. 3 n.º 3 (vigor 2020-01-15). Industrial machines (and towed industrial
machines): the number is followed by the letter of the circulation class (defined in annex II of the machine
regulation; parameter `classLetter`). -/
structure MachinePlate where
  number : Plate
  classLetter : Char
  deriving DecidableEq, Repr

/-- Source: DL 54/2005 [anexo] art. 3 n.º 5 (vigor 2020-01-15). The electronic registration device is never
mandatory; it may be installed, at the owner's voluntary option, only on automobiles and their trailers,
motorcycles and tricycles authorised on motorways. -/
def deviceMayBeInstalled (eligibleVehicle authorisedOnMotorways ownerAdheres : Bool) : Bool :=
  eligibleVehicle && authorisedOnMotorways && ownerAdheres

/-- Source: DL 54/2005 [anexo] art. 3 n.º 5 (vigor 2020-01-15). Installation is optional. -/
def deviceMandatory : Bool := false

/-- Source: DL 54/2005 [anexo] art. 3 n.º 6 (vigor 2020-01-15). An installed device must be associated with the
vehicle's registration number. -/
def deviceCompliant (installed associatedWithNumber : Bool) : Bool :=
  !installed || associatedWithNumber

/-- Source: DL 54/2005 [anexo] art. 3 n.º 8 (vigor 2020-01-15). Supplementary devices: on request of security
forces/services, military and diplomatic entities or judicial authorities, IMTT may authorise them, exceptionally,
on unequivocally operational vehicles or for personal security, assigned to those services' competences. -/
def supplementaryDeviceAllowed (requestByListedEntity imttAuthorises operationalOrPersonalSecurity
    assignedToCompetences : Bool) : Bool :=
  requestByListedEntity && imttAuthorises && operationalOrPersonalSecurity && assignedToCompetences

/-- Source: DL 54/2005 [anexo] art. 3 n.º 9 (vigor 2020-01-15). Vehicles registered abroad may get a supplementary
device for security reasons on request of the n.º 8 entities. -/
def foreignSupplementaryDeviceAllowed (securityReasons requestByListedEntity granted : Bool) : Bool :=
  securityReasons && requestByListedEntity && granted

/-- A number matches at most one format: the era of a number can be read off the number itself. -/
theorem format_unique (pl : Plate) (f f' : Fmt) (h : pl.hasFmt f) (h' : pl.hasFmt f') : f = f' := by
  unfold Plate.hasFmt at h h'
  rw [h] at h'
  cases f <;> cases f' <;> first | rfl | (simp [Fmt.pattern] at h')

/-- Formats a) and b) meet without a gap: no valid date lies strictly between 1992-02-29 and 1992-03-01. -/
theorem no_gap_1992 (d : Date) (hv : d.valid = true) :
    ¬ ((⟨1992, 2, 29⟩ : Date) < d ∧ d < ⟨1992, 3, 1⟩) := by
  rintro ⟨h1, h2⟩
  obtain ⟨y, m, dd⟩ := d
  simp only [dlt, Date.key] at h1 h2
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨hm1, hm2⟩, hd1⟩, hd2⟩ := hv
  have hy : y = 1992 := by
    have : dd ≤ 31 := by
      have : Date.daysInMonth y m ≤ 31 := by
        unfold Date.daysInMonth; split <;> (try split) <;> omega
      omega
    omega
  have hmm : m = 2 := by
    subst hy
    have : dd ≤ 31 := by
      have : Date.daysInMonth 1992 m ≤ 31 := by
        unfold Date.daysInMonth; split <;> (try split) <;> omega
      omega
    omega
  subst hy; subst hmm
  simp [Date.daysInMonth, Date.isLeap] at hd2
  omega

/-- Under the assumed chronology the format sequence is monotone in the assignment date: a later number never
uses an earlier format (order a < b < c < n.º 4). -/
def Fmt.rank : Fmt → Nat
  | .lettersFirst => 0 | .lettersLast => 1 | .lettersMiddle => 2 | .digitsMiddle => 3

theorem formatFor_monotone (p : Params) (d e : Date) (h : d ≤ e) :
    (formatFor p d).rank ≤ (formatFor p e).rank := by
  unfold formatFor
  simp only [dle, dlt, Date.key] at *
  repeat' split
  all_goals simp only [Fmt.rank] <;> omega

/-! ## Art. 5 — plate model -/

inductive Annex where
  | II | III | IV | V
  deriving DecidableEq, Repr

structure Model where
  annex : Annex
  num : Nat
  deriving DecidableEq, Repr

inductive Vehicle where
  | automovel
  | reboque
  | motociclo (cc : Nat)
  | triciclo
  | ciclomotor
  | quadriciclo
  | maqIndustrial
  | maqIndustrialRebocavel
  deriving DecidableEq, Repr

/-- Source: DL 54/2005 [anexo] art. 5 n.º 1 (vigor 2020-01-15). General annex by assignment date for
automobiles, trailers, motorcycles > 50 cm³ and tricycles: II until 1991-12-31, III 1992–1997, IV from 1998-01-01
until the start of the art. 3 n.º 4 format, V from then on. -/
def generalAnnex (p : Params) (d : Date) : Annex :=
  if d ≤ ⟨1991, 12, 31⟩ then .II
  else if d ≤ ⟨1997, 12, 31⟩ then .III
  else if d < p.startD then .IV
  else .V

/-- What a plate must be: an annex and, when the article names them, the allowed model numbers
(`models = []` means any model of the annex). -/
structure Req where
  annex : Annex
  models : List Nat
  deriving DecidableEq, Repr

def Req.admits (r : Req) (m : Model) : Bool :=
  m.annex == r.annex && (r.models.isEmpty || r.models.contains m.num)

/-- Source: DL 54/2005 [anexo] art. 5 n.º 6 (vigor 2020-01-15). Mopeds, motorcycles ≤ 50 cm³ and quadricycles:
model vi of annex IV, replaced by model v of annex V from `startD`.
Source: DL 54/2005 [anexo] art. 5 n.º 8 (vigor 2020-01-15). Three-wheel mopeds and quadricycles with suitable
width or a proper space may use model vii of annex IV, or model vi of annex V from `startD`.
Source: DL 54/2005 [anexo] art. 5 n.º 9 (vigor 2020-01-15). Tricycles with such characteristics may use model i of
annex IV, or model i of annex V from `startD`.
Source: DL 54/2005 [anexo] art. 5 n.º 10 (vigor 2020-01-15). Motorcycles > 50 cm³ and tricycles registered from
2007-01-01: model v of annex IV, replaced by model iv of annex V from `startD`.
Source: DL 54/2005 [anexo] art. 5 n.º 11 (vigor 2020-01-15). Industrial machines: models viii and ix of annex IV,
replaced by models vii and viii of annex V from `startD`.
The list of plate requirements any one of which is satisfied (alternatives of n.º 8–9). -/
def allowed (p : Params) (v : Vehicle) (d : Date) (threeWheel wideOrSpace : Bool) : List Req :=
  let after := p.startD ≤ d
  let pick (iv vv : List Nat) : Req := if after then ⟨.V, vv⟩ else ⟨.IV, iv⟩
  match v with
  | .ciclomotor =>
      [pick [6] [5]] ++ (if threeWheel && wideOrSpace then [pick [7] [6]] else [])
  | .quadriciclo =>
      [pick [6] [5]] ++ (if wideOrSpace then [pick [7] [6]] else [])
  | .motociclo cc =>
      if cc ≤ 50 then [pick [6] [5]]
      else if (⟨2007, 1, 1⟩ : Date) ≤ d then [pick [5] [4]]
      else [⟨generalAnnex p d, []⟩]
  | .triciclo =>
      (if (⟨2007, 1, 1⟩ : Date) ≤ d then [pick [5] [4]] else [⟨generalAnnex p d, []⟩])
        ++ (if wideOrSpace then [pick [1] [1]] else [])
  | .maqIndustrial | .maqIndustrialRebocavel => [pick [8, 9] [7, 8]]
  | .automovel | .reboque => [⟨generalAnnex p d, []⟩]

/-- Source: DL 54/2005 [anexo] art. 5 n.º 12 (vigor 2020-01-15). A plate is valid if it meets the requirement for
the registration date, or — for vehicles registered before `startD` — if it is the corresponding annex V model. -/
def plateValid (p : Params) (v : Vehicle) (d : Date) (threeWheel wideOrSpace : Bool) (m : Model) : Bool :=
  (allowed p v d threeWheel wideOrSpace).any (·.admits m) ||
    (decide (d < p.startD) && m.annex == .V &&
      (allowed p v p.startD threeWheel wideOrSpace).any (·.admits m))

inductive Colour where
  | black | white | yellow | red
  deriving DecidableEq, Repr

structure Colours where
  background : Colour
  characters : Colour
  retroreflective : Bool
  yearMonthStrip : Bool
  deriving DecidableEq, Repr

/-- Source: DL 54/2005 [anexo] art. 5 n.º 2 (vigor 2020-01-15). Annex II: black background, white characters.
Source: DL 54/2005 [anexo] art. 5 n.º 3 (vigor 2020-01-15). Models i–iv of annexes III and V: retroreflective,
white background, black characters and border.
Source: DL 54/2005 [anexo] art. 5 n.º 4 (vigor 2020-01-15). Models I–II of annex IV: as n.º 3 plus year and month
of first registration on the right.
Colours for mopeds (n.º 6, yellow) and machines (n.º 11, red) are included; `none` = not stated. -/
def baseColours : Model → Option Colours
  | ⟨.II, _⟩ => some ⟨.black, .white, false, false⟩
  | ⟨.III, n⟩ => if 1 ≤ n ∧ n ≤ 4 then some ⟨.white, .black, true, false⟩ else none
  | ⟨.V, n⟩ =>
      if 1 ≤ n ∧ n ≤ 4 then some ⟨.white, .black, true, false⟩
      else if n = 5 then some ⟨.yellow, .black, false, false⟩
      else if n = 7 ∨ n = 8 then some ⟨.red, .black, false, false⟩
      else none
  | ⟨.IV, n⟩ =>
      if n = 1 ∨ n = 2 then some ⟨.white, .black, true, true⟩
      else if n = 6 then some ⟨.yellow, .black, false, false⟩
      else if n = 8 ∨ n = 9 then some ⟨.red, .black, false, false⟩
      else none

/-! ## Art. 6 — special cases -/

/-- Source: DL 54/2005 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Export vehicles: an annex V model, yellow, black
characters and border.
Source: DL 54/2005 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Automobiles, trailers and motorcycles > 50 cm³ of
diplomats, career consuls, foreign non-resident technical staff and EU-protocol entities: red characters. -/
def specialColours (v : Vehicle) (m : Model) (forExport diplomatic : Bool) : Option Colours :=
  if forExport then
    if m.annex = .V then some ⟨.yellow, .black, (baseColours m).any (·.retroreflective), false⟩ else none
  else
    let diplomaticVehicle := match v with
      | .automovel | .reboque => true
      | .motociclo cc => decide (50 < cc)
      | _ => false
    if diplomatic && diplomaticVehicle then (baseColours m).map fun c => { c with characters := .red }
    else baseColours m

theorem export_same_colours_as_moped (n : Nat) :
    ((specialColours .automovel ⟨.V, n⟩ true false).map fun c => (c.background, c.characters)) =
      some (.yellow, .black) ∧
    ((baseColours ⟨.V, 5⟩).map fun c => (c.background, c.characters)) = some (.yellow, .black) := by
  simp [specialColours, baseColours]

/-! ## Art. 7 — installation -/

def Vehicle.isMachine : Vehicle → Bool
  | .maqIndustrial | .maqIndustrialRebocavel => true
  | _ => false

structure Mounting where
  vertical : Bool
  perpendicular : Bool
  centred : Bool
  leftOfCentre : Bool
  centringPossible : Bool
  lowerEdgeMm : Nat
  upperEdgeMm : Nat
  /-- can be removed without a tool (n.º 6) -/
  removableWithoutTool : Bool
  /-- totally or partially covered by a vehicle part or the load (n.º 5) -/
  obscured : Bool
  /-- constructive (or, for machines, functional) reasons prevent the standard mounting -/
  constructionPrevents : Bool
  /-- DGV authorised an adapted mounting (n.º 4) -/
  dgvAdapted : Bool
  /-- single plate on the right side (n.º 7) -/
  lateralRight : Bool
  /-- removable plates authorised (n.º 7) -/
  removableAuthorised : Bool

/-- Source: DL 54/2005 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Automobiles and industrial machines: two plates,
front and rear; others (n.º 2): rear only.
Source: DL 54/2005 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Motorcycles, mopeds, tricycles, quadricycles,
trailers and towed machines: rear only. Under n.º 7 a machine may carry a single lateral plate. -/
def platesRequired (v : Vehicle) (n7 : Bool) : Nat :=
  match v with
  | .automovel => 2
  | .maqIndustrial => if n7 then 1 else 2
  | _ => 1

/-- Source: DL 54/2005 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Vertical, perpendicular, centred (or left of the
centre plane when centring is impossible); lower edge ≥ 200 mm and upper edge ≤ 1200 mm from the ground. -/
def positionOk (m : Mounting) : Bool :=
  m.vertical && m.perpendicular && (m.centred || (!m.centringPossible && m.leftOfCentre)) &&
    decide (200 ≤ m.lowerEdgeMm) && decide (m.upperEdgeMm ≤ 1200)

/-- Source: DL 54/2005 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Adapted mounting authorised by DGV when the
construction prevents the standard one; it may not prejudice n.º 5.
Source: DL 54/2005 [anexo] art. 7 n.º 5 (vigor 1900-01-01). Immovable fixing, never covered.
Source: DL 54/2005 [anexo] art. 7 n.º 6 (vigor 1900-01-01). Immovable = cannot be removed without a tool.
Source: DL 54/2005 [anexo] art. 7 n.º 7 (vigor 1900-01-01). Machines that cannot comply: one plate on the right
side, and removable plates may be authorised. -/
def mountingCompliant (v : Vehicle) (m : Mounting) : Bool :=
  let n7 := v.isMachine && m.constructionPrevents
  let posOk := positionOk m || (m.constructionPrevents && m.dgvAdapted) || (n7 && m.lateralRight)
  let fixOk := (!m.removableWithoutTool || (n7 && m.removableAuthorised)) && !m.obscured
  posOk && fixOk

/-- No authorisation ever permits an obscured plate (n.º 4 "desde que não prejudique o disposto no número
seguinte"). -/
theorem compliant_never_obscured (v : Vehicle) (m : Mounting) (h : mountingCompliant v m = true) :
    m.obscured = false := by
  simp [mountingCompliant] at h
  cases ho : m.obscured <;> simp_all

/-- Only industrial machines (n.º 7) may carry a plate removable without a tool. -/
theorem removable_only_machines (v : Vehicle) (m : Mounting) (h : mountingCompliant v m = true)
    (hr : m.removableWithoutTool = true) : v.isMachine = true := by
  cases hv : v.isMachine <;> simp_all [mountingCompliant]

/-! ## Art. 9 — plates -/

structure PlateSpec where
  annex : Annex
  homologated : Bool
  reducedDims : Bool
  constructiveReasons : Bool
  imtAuthorised : Bool
  charHeightMm : Nat
  homologationAltered : Bool
  folded : Bool
  obstructingElement : Bool

/-- Source: DL 54/2005 [anexo] art. 9 n.º 1 (vigor 2020-01-15). Annex III, IV and V plates must be of a model
homologated by IMT.
Source: DL 54/2005 [anexo] art. 9 n.º 3 (vigor 2020-01-15). Smaller plates only for constructive/functional
reasons, with IMT authorisation, characters at least 60 mm high.
Source: DL 54/2005 [anexo] art. 9 n.º 4 (vigor 2020-01-15). No alteration of homologated characteristics, no
folding, no emblem or element hindering reading. -/
def plateSpecCompliant (s : PlateSpec) : Bool :=
  (s.annex == .II || s.homologated) &&
    (!s.reducedDims || (s.constructiveReasons && s.imtAuthorised && decide (60 ≤ s.charHeightMm))) &&
    !s.homologationAltered && !s.folded && !s.obstructingElement

theorem reduced_char_floor (s : PlateSpec) (h : plateSpecCompliant s = true) (hr : s.reducedDims = true) :
    60 ≤ s.charHeightMm := by
  simp [plateSpecCompliant, hr] at h
  omega

/-! ## Art. 16 — sale of plates -/

/-- Source: DL 54/2005 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Sale to the public only on presentation of the
livrete (or the DGV substitute document) and the requester's identity document. -/
def saleAllowed (livreteOrSubstitute identityDocument : Bool) : Bool :=
  livreteOrSubstitute && identityDocument

/-- Source: DL 54/2005 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Every plate produced is entered in the register
(requester identity and plate number). -/
def registerComplete (platesProduced platesRecorded : Nat) : Bool := platesRecorded == platesProduced

/-- Source: DL 54/2005 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Records kept for at least five years: they may be
discarded only from the fifth anniversary of the record. -/
def mayDiscardRecord (recorded today : Date) : Bool :=
  decide ((⟨recorded.y + 5, recorded.m, recorded.d⟩ : Date) ≤ today)

theorem discard_after_record (r t : Date) (h : mayDiscardRecord r t = true) : r < t := by
  simp only [mayDiscardRecord, decide_eq_true_eq, dle, dlt, Date.key] at *
  omega

/-! ## Art. 22 — publication of detector locations -/

/-- Source: DL 54/2005 [anexo] art. 22 (vigor 2010-09-08). The managing entity publishes on its website, within
24 hours (read: of installation), the location of detection devices at toll plazas or gantries, kept permanently
up to date. -/
def publicationCompliant (published : Bool) (hoursToPublish : Nat) (keptUpdated : Bool) : Bool :=
  published && decide (hoursToPublish ≤ 24) && keptUpdated

/-! ## Cross-article facts -/

/-- Numbers assigned in January–February 1992 keep the letters-first format (art. 3 n.º 2 a)) but take annex III
plates (art. 5 n.º 1 b)). -/
theorem jan_feb_1992_old_format_annex_III (p : Params) (hp : p.wf) (d : Date)
    (h1 : (⟨1992, 1, 1⟩ : Date) ≤ d) (h2 : d ≤ ⟨1992, 2, 29⟩) :
    formatFor p d = .lettersFirst ∧ generalAnnex p d = .III := by
  obtain ⟨_, _, _⟩ := hp
  simp only [formatFor, generalAnnex, dle, dlt, Date.key] at *
  constructor
  · rw [if_pos h2]
  · rw [if_neg (by omega), if_pos (by omega)]

/-- Under the assumed chronology, an annex V plate (art. 5 n.º 1 d)) is always paired with the AA-00-AA format
(art. 3 n.º 4) and vice versa. -/
theorem annexV_iff_fmtD (p : Params) (hp : p.wf) (d : Date) :
    generalAnnex p d = .V ↔ formatFor p d = .digitsMiddle := by
  obtain ⟨h1, h2, h3⟩ := hp
  unfold generalAnnex formatFor
  simp only [dle, dlt, Date.key] at *
  repeat' split
  all_goals first | omega | simp

end Law.Acts.DL_54_2005.P007
