import Law.Common

/-!
# DL 190/98 — Regulamento das radiocomunicações das embarcações (batch 007)

## Articles formalized
* [decreto] art. 5 — entry into force 30 days after publication (DR 1998-07-10).
* [anexo] art. 14 n.º 2 — elements may be a "memória descritiva" for vessels < 24 m.
* [anexo] art. 16 — 30-day regularisation period from registration; reuse of equipment on change of owner
  (n.º 2 a)) and on transfer from a foreign register (n.º 2 b)).
* [anexo] art. 24 — fixed direct supply with automatic switching; voltage within 10 % of nominal; fixed voltmeter
  for arqueação > 100 or fishing vessels with length ≥ 24 m.
* [anexo] art. 25 — reserve source: Convention vessels by reference; others at least 6 h (reception 6 h, transmission
  3 h, standby 3 h); batteries charged daily while navigating.
* [anexo] art. 28 — anti-rupture device (≥ 300 and wire antenna between masts); switching device (≥ 300 with MF/HF);
  antenna placement over tanks of dangerous cargo.
* [anexo] art. 29 — UTC clock, minimum diameter 12,5 cm, when international voyages or silence periods.
* [anexo] art. 31 n.º 3 — call sign characters at least 2 cm wide × 3 cm high.
* [anexo] art. 36 — radio log book required, except local area or (< 300 and coastal national area).
* [anexo] art. 40 n.º 4 — station licence valid five years.
* [anexo] art. 48 — negligence and attempt punishable.
* [anexo] art. 49 n.º 3 — split of coima revenue 60 / 15 / 25 %.
* [anexo] arts. 51–54 — coima frames by violated provision and offender.
* [anexo] art. 55 — accessory sanctions: forfeiture (n.º 1); suspension 30 days to one year after three or more
  grave/muito grave infractions "previstas nos artigos 52.º e 53.º" in five years (n.º 2).

## Modelling choices and readings
* Amounts in euro cents. Lengths in millimetres. "Arqueação" is a plain natural number (the text gives no unit).
* "Within 10 % of nominal" is read as |actual − nominal| · 100 ≤ 10 · nominal (inclusive).
* Art. 25 n.º 2: the parenthesis is read as a duty cycle over the 6 hours: receiver on throughout (6 h), transmitter
  half at maximum power (3 h) and half on standby (3 h). Under this reading the figures are consistent
  (`reserve_cycle_consistent`); they are not a sum of 12 h.
* Art. 55 n.º 2 window: infractions on or after the first one and strictly before its fifth anniversary
  (same day/month, year + 5). One year of suspension is modelled as 365 days (upper bound).
* Arts. 51–54: each violated provision is a constructor of `Provision`; `coimaFrame` gives the frame for the
  provision and offender, `none` when no article of 51–54 covers that pair. The lists in 51–54 are disjoint
  (by construction each provision is mapped once). Provisions outside this batch (arts. 4, 6, 7, 13, 17, 18, 21,
  22, 23, 26, 27, 30, 33, 34, 35, 37, 38, 39, 46) are only named, as listed in arts. 51–54; their content is not
  encoded.
* Judgment-laden duties (antennas "de modo a não prejudicar", "comprimento suficiente de blindagem", art. 16 n.º 2
  approval/licensing facts, art. 13 compliance) are `Bool` inputs.

## Findings
* Art. 55 n.º 2 (omission): the suspension applies «aos operadores de radiocomunicações», but it
  counts only the infractions «previstas nos artigos 52.º e 53.º», those of the armador and of the
  comandante or mestre. The grave and muito grave infractions of the operators are in art. 54,
  which is not counted: a record with only infractions committed as operator never opens the
  suspension (`suspensionAvailable_operator_only_eq_false`). It is not claimed that the sanction
  can never be imposed: a comandante or mestre who also operates the radio may have three
  infractions of art. 53. Probably art. 54 was meant, or the sanction was meant for armadores and
  comandantes.

## Notes (not findings)
* Art. 36 n.º 2 has the typo "não de aplica" (for "não se aplica"); harmless.
* Art. 14 n.os 3–5 are revoked; art. 48 n.º 3 refers to the RGCO (DL 433/82).

## Left out
Art. 14 n.º 1, art. 31 n.os 1, 4 and art. 49 n.os 1–2 (competence rules); art. 40 n.os 1–3, 5–7
(descriptive or organisational); art. 48 n.º 3 (reference to the RGCO).
-/

namespace Law.Acts.DL_190_1998.P007

open Law

/-! ## Decreto art. 5 — entry into force -/

/-- Publication date of DL 190/98 (DR n.º 157/1998, Série I-A de 1998-07-10). -/
def publication : Date := ⟨1998, 7, 10⟩

/-- Source: DL 190/1998 [decreto] art. 5 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce (pub : Date) : Date := pub.addDays 30

example : entryIntoForce publication = ⟨1998, 8, 9⟩ := by unfold entryIntoForce publication; decide

/-! ## Anexo art. 14 n.º 2 — memória descritiva -/

/-- Source: DL 190/1998 [anexo] art. 14 n.º 2 (vigor 2007-04-26). The n.º 1 elements may be submitted as a
memória descritiva when the length between perpendiculars is below 24 m (lengths in mm). -/
def mayUseMemoriaDescritiva (lengthMm : Nat) : Bool := lengthMm < 24000

/-! ## Anexo art. 16 — equipment installed by the previous owner -/

/-- Source: DL 190/1998 [anexo] art. 16 n.º 1 (vigor 2007-04-26). Deadline to regularise equipment installed
outside the art. 13 regimes: 30 days counted from registration of the vessel in the new owner's name. -/
def regularisationDeadline (registration : Date) : Date := registration.addDays 30

/-- Source: DL 190/1998 [anexo] art. 16 n.º 1 (vigor 2007-04-26). Regularisation is late if done after the
deadline (only relevant when the equipment was installed/altered outside art. 13). -/
def regularisationLate (outsideArt13 : Bool) (registration done : Date) : Bool :=
  outsideArt13 && decide (regularisationDeadline registration < done)

/-- How the vessel came to the new owner (art. 16 n.º 2). -/
inductive Acquisition where
  | nationalChangeOfOwner
  | foreignToNationalRegister
  deriving DecidableEq, Repr

/-- Facts about pre-existing equipment (art. 16 n.º 2). -/
structure OldEquipment where
  /-- installed before the dates of art. 13 n.º 2 -/
  installedBeforeArt13Dates : Bool
  /-- approved and installed under the Regulamento (a)) -/
  approvedAndInstalledUnderReg : Bool
  /-- has a certificate of approval under the Regulamento (b)) -/
  hasApprovalCertificate : Bool
  /-- licensed or authorised by a previous flag administration (b)) -/
  licensedByPreviousFlag : Bool

/-- Source: DL 190/1998 [anexo] art. 16 n.º 2 a) b) (vigor 2007-04-26). The new owner may keep using equipment
installed before the art. 13 n.º 2 dates: national change of owner requires approval and installation under the
Regulamento; transfer from a foreign register requires an approval certificate or a previous flag licence. -/
def mayUseOldEquipment (a : Acquisition) (e : OldEquipment) : Bool :=
  e.installedBeforeArt13Dates &&
  match a with
  | .nationalChangeOfOwner => e.approvedAndInstalledUnderReg
  | .foreignToNationalRegister => e.hasApprovalCertificate || e.licensedByPreviousFlag

/-- A foreign-flag licence suffices on transfer from a foreign register but never on a national change of owner
(without Portuguese approval and installation). -/
theorem foreign_licence_only_for_transfer (e : OldEquipment)
    (h1 : e.installedBeforeArt13Dates = true) (h2 : e.licensedByPreviousFlag = true)
    (h3 : e.approvedAndInstalledUnderReg = false) :
    mayUseOldEquipment .foreignToNationalRegister e = true ∧
    mayUseOldEquipment .nationalChangeOfOwner e = false := by
  simp [mayUseOldEquipment, h1, h2, h3]

/-! ## Anexo art. 24 — main supply -/

/-- Source: DL 190/1998 [anexo] art. 24 n.º 1 (vigor 1900-01-01). With main and emergency switchboards, the
stations must have a fixed direct supply, automatic switching, and no derivation to other circuits. -/
def mainSupplyCompliant (hasMainAndEmergencyBoards fixedDirect autoSwitching hasDerivation : Bool) : Bool :=
  !hasMainAndEmergencyBoards || (fixedDirect && autoSwitching && !hasDerivation)

/-- Source: DL 190/1998 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Supply voltage within 10 % of nominal
(inclusive), any consistent unit. -/
def voltageWithinTolerance (nominal actual : Nat) : Bool :=
  let dev := if actual ≥ nominal then actual - nominal else nominal - actual
  dev * 100 ≤ 10 * nominal

/-- Source: DL 190/1998 [anexo] art. 24 n.º 3 (vigor 1900-01-01). A fixed voltmeter is required on vessels with
arqueação above 100, or fishing vessels with length between perpendiculars ≥ 24 m (mm). -/
def voltmeterRequired (arqueacao : Nat) (fishing : Bool) (lengthMm : Nat) : Bool :=
  arqueacao > 100 || (fishing && lengthMm ≥ 24000)

/-- Example: a 230 V nominal supply is within tolerance from 207 V to 253 V and outside just beyond. -/
example : voltageWithinTolerance 230 207 = true ∧ voltageWithinTolerance 230 253 = true ∧
    voltageWithinTolerance 230 206 = false ∧ voltageWithinTolerance 230 254 = false := by decide

/-- Arqueação exactly 100 does not trigger the voltmeter (strictly "superior a 100"), unless a fishing vessel ≥ 24 m. -/
example : voltmeterRequired 100 false 30000 = false ∧ voltmeterRequired 100 true 24000 = true := by decide

/-! ## Anexo art. 25 — reserve source of energy -/

/-- Minimum reserve-source durations, in hours. -/
structure ReserveSpec where
  total : Nat
  reception : Nat
  transmissionMaxPower : Nat
  standby : Nat
  deriving DecidableEq, Repr

/-- Source: DL 190/1998 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Vessels not covered by the Convention: battery
reserve of at least 6 h (reception 6 h, transmission at maximum power 3 h, standby 3 h). -/
def minReserveNonConvention : ReserveSpec := ⟨6, 6, 3, 3⟩

/-- Source: DL 190/1998 [anexo] art. 25 n.º 2 (vigor 1900-01-01). A battery meets the minimum if it covers each
listed duration, is protected against short-circuit and reverse current, and is charged from the main switchboard. -/
def reserveCompliantNonConvention (offered : ReserveSpec) (isProtected chargedFromMainBoard : Bool) : Bool :=
  decide (offered.total ≥ 6) && decide (offered.reception ≥ 6) &&
  decide (offered.transmissionMaxPower ≥ 3) && decide (offered.standby ≥ 3) &&
  isProtected && chargedFromMainBoard

/-- Source: DL 190/1998 [anexo] art. 25 n.os 1 3 (vigor 1900-01-01). Convention vessels meet the Convention's
requirements (input); while navigating, batteries are kept charged and brought daily to full charge. -/
def reserveCompliant (coveredByConvention meetsConvention : Bool) (offered : ReserveSpec)
    (isProtected chargedFromMainBoard navigating chargedDaily : Bool) : Bool :=
  (if coveredByConvention then meetsConvention
   else reserveCompliantNonConvention offered isProtected chargedFromMainBoard) &&
  (!navigating || chargedDaily)

/-- The art. 25 n.º 2 figures are consistent as a duty cycle: the receiver runs for the whole period and the
transmitter splits it between maximum power and standby. -/
theorem reserve_cycle_consistent :
    minReserveNonConvention.reception = minReserveNonConvention.total ∧
    minReserveNonConvention.transmissionMaxPower + minReserveNonConvention.standby =
      minReserveNonConvention.total := by decide

/-! ## Anexo art. 28 — antennas -/

/-- Source: DL 190/1998 [anexo] art. 28 n.º 2 (vigor 1900-01-01). Anti-rupture device required for arqueação
≥ 300 with main wire antenna between masts. -/
def antiRuptureRequired (arqueacao : Nat) (wireBetweenMasts : Bool) : Bool :=
  arqueacao ≥ 300 && wireBetweenMasts

/-- Source: DL 190/1998 [anexo] art. 28 n.º 5 (vigor 1900-01-01). Antenna switching device (connect transmitter
to any antenna, isolate, earth the lead-in) required for arqueação ≥ 300 with MF or HF stations. -/
def antennaSwitchRequired (arqueacao : Nat) (hasMF hasHF : Bool) : Bool :=
  arqueacao ≥ 300 && (hasMF || hasHF)

/-- Source: DL 190/1998 [anexo] art. 28 n.º 3 (vigor 1900-01-01). On vessels carrying flammable fuel or other
dangerous cargo, transmitting antennas must not be placed over the tanks. -/
def antennaPlacementOk (dangerousCargo antennaOverTanks : Bool) : Bool :=
  !(dangerousCargo && antennaOverTanks)

/-! ## Anexo art. 29 — clock -/

/-- Source: DL 190/1998 [anexo] art. 29 (vigor 1900-01-01). A UTC clock with h/min/s and silence periods in red,
diameter ≥ 12,5 cm (125 mm), is required on international voyages or where silence periods apply. -/
def clockCompliant (international silencePeriods : Bool) (hasClock utcHMS silenceInRed : Bool)
    (diameterMm : Nat) : Bool :=
  !(international || silencePeriods) || (hasClock && utcHMS && silenceInRed && diameterMm ≥ 125)

/-! ## Anexo art. 31 n.º 3 — call sign size -/

/-- Source: DL 190/1998 [anexo] art. 31 n.º 3 (vigor 2007-04-26). Posted call-sign characters at least 2 cm wide
by 3 cm high (mm). -/
def callSignSizeOk (widthMm heightMm : Nat) : Bool := widthMm ≥ 20 && heightMm ≥ 30

/-! ## Anexo art. 36 — radio log -/

/-- Registration navigation area (as used in art. 36 n.º 2). -/
inductive Area where
  | local
  | coastalNational
  | other
  deriving DecidableEq, Repr

/-- Source: DL 190/1998 [anexo] art. 36 n.os 1 2 (vigor 1900-01-01). Vessels with ship and ship-earth stations
keep the radio log, except those registered in the local area and those under 300 in the coastal national area. -/
def radioLogRequired (hasStations : Bool) (area : Area) (arqueacao : Nat) : Bool :=
  hasStations && !(area == .local || (area == .coastalNational && arqueacao < 300))

/-! ## Anexo art. 40 n.º 4 — licence validity -/

/-- Source: DL 190/1998 [anexo] art. 40 n.º 4 (vigor 2007-04-26). The ship station licence is valid five years;
expiry is the same day/month five years after issue. -/
def licenceExpiry (issue : Date) : Date := ⟨issue.y + 5, issue.m, issue.d⟩

/-! ## Coimas — arts. 48, 49, 51–55 -/

/-- Offender categories named in arts. 51–55. -/
inductive Offender where
  | armador
  | comandante   -- comandante ou mestre
  | operador     -- operador de radiocomunicações
  deriving DecidableEq, Repr

/-- Violated provisions listed in arts. 51–54 (article and number of the anexo). -/
inductive Provision where
  -- art. 51 list
  | a13 | a16n1 | a21 | a22n1 | a22n2 | a24n1 | a24n2 | a24n3 | a25n1 | a25n3
  | a26n1 | a26n2 | a26n3 | a27n1 | a27n2 | a28n1 | a28n2 | a28n5 | a29 | a30
  | a31n2 | a31n3 | a31n4 | a34 | a35n2 | a36n1 | a38n4 | a39 | a40n5
  -- art. 52 list
  | a4 | a6 | a17 | a23 | a25n2 | a28n3 | a28n4 | a31n5 | a33n3 | a37n1 | a7n1
  -- art. 53 list
  | a18n3 | a37n2 | a38n2 | a46n1
  -- art. 54 list
  | a7n2 | a33n4 | a35n1 | a38n1a | a38n1b | a38n1c
  deriving DecidableEq, Repr

/-- A coima frame in cents, with the article that sets it and its gravity. -/
structure Frame where
  article : Nat
  gravity : String
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 190/1998 [anexo] art. 51 (vigor 2007-04-26). Ordinary infractions by armadores, comandantes or mestres
and operadores: € 25 to € 250. -/
def frame51 : Frame := ⟨51, "simples", 2500, 25000⟩
/-- Source: DL 190/1998 [anexo] art. 52 n.º 1 (vigor 2007-04-26). Grave infraction by the armador: € 50 to € 500. -/
def frame52g : Frame := ⟨52, "grave", 5000, 50000⟩
/-- Source: DL 190/1998 [anexo] art. 52 n.º 2 (vigor 2007-04-26). Muito grave by the armador (art. 7 n.º 1): € 125 to € 1250. -/
def frame52mg : Frame := ⟨52, "muito grave", 12500, 125000⟩
/-- Source: DL 190/1998 [anexo] art. 53 (vigor 2007-04-26). Grave infraction by comandantes or mestres: € 50 to € 500. -/
def frame53 : Frame := ⟨53, "grave", 5000, 50000⟩
/-- Source: DL 190/1998 [anexo] art. 54 n.º 1 (vigor 2007-04-26). Grave infraction by operadores: € 50 to € 500. -/
def frame54g : Frame := ⟨54, "grave", 5000, 50000⟩
/-- Source: DL 190/1998 [anexo] art. 54 n.º 2 (vigor 2007-04-26). Muito grave by operadores (art. 38 n.º 1 c)): € 125 to € 1250. -/
def frame54mg : Frame := ⟨54, "muito grave", 12500, 125000⟩

/-- Source: DL 190/1998 [anexo] art. 51 (vigor 2007-04-26). Provisions whose violation (by any of the three
offender categories) is an ordinary contra-ordenação. -/
def inArt51 : Provision → Bool
  | .a13 | .a16n1 | .a21 | .a22n1 | .a22n2 | .a24n1 | .a24n2 | .a24n3 | .a25n1 | .a25n3
  | .a26n1 | .a26n2 | .a26n3 | .a27n1 | .a27n2 | .a28n1 | .a28n2 | .a28n5 | .a29 | .a30
  | .a31n2 | .a31n3 | .a31n4 | .a34 | .a35n2 | .a36n1 | .a38n4 | .a39 | .a40n5 => true
  | _ => false

/-- Source: DL 190/1998 [anexo] art. 52 n.os 1 2 (vigor 2007-04-26). Armador-only grave / muito grave lists. -/
def art52Frame : Provision → Option Frame
  | .a4 | .a6 | .a17 | .a23 | .a25n2 | .a28n3 | .a28n4 | .a31n5 | .a33n3 | .a37n1 => some frame52g
  | .a7n1 => some frame52mg
  | _ => none

/-- Source: DL 190/1998 [anexo] art. 53 (vigor 2007-04-26). Comandante/mestre-only grave list. -/
def art53Frame : Provision → Option Frame
  | .a18n3 | .a37n2 | .a38n2 | .a46n1 => some frame53
  | _ => none

/-- Source: DL 190/1998 [anexo] art. 54 n.os 1 2 (vigor 2007-04-26). Operador-only grave / muito grave lists. -/
def art54Frame : Provision → Option Frame
  | .a7n2 | .a33n4 | .a35n1 | .a38n1a | .a38n1b => some frame54g
  | .a38n1c => some frame54mg
  | _ => none

/-- Source: DL 190/1998 [anexo] art. 51 (vigor 2007-04-26). The applicable coima frame for a violation of `p` by
`o`, or `none` if arts. 51–54 do not cover that pair. -/
def coimaFrame (o : Offender) (p : Provision) : Option Frame :=
  if inArt51 p then some frame51 else
  match o with
  | .armador => art52Frame p
  | .comandante => art53Frame p
  | .operador => art54Frame p

/-- Source: DL 190/1998 [anexo] art. 48 n.º 2 (vigor 1900-01-01). Negligence and attempt are punishable: a
violation is punishable whatever the mode, if a frame exists. -/
inductive Mode where
  | dolo
  | negligencia
  | tentativa
  deriving DecidableEq, Repr

/-- Source: DL 190/1998 [anexo] art. 48 n.os 1 2 (vigor 1900-01-01). Infractions to the Regulamento are
contra-ordenações punishable with coima; negligence and attempt are punishable (the RGCO adjustments of n.º 3 are
not encoded). -/
def punishable (_m : Mode) (o : Offender) (p : Provision) : Bool := (coimaFrame o p).isSome

/-- The lists of arts. 51–54 do not overlap: a provision in art. 51 is in none of the special lists, and each special
list belongs to a single article. -/
theorem lists_disjoint : ∀ p : Provision,
    (inArt51 p = true → art52Frame p = none ∧ art53Frame p = none ∧ art54Frame p = none) ∧
    ((art52Frame p).isSome → art53Frame p = none ∧ art54Frame p = none) ∧
    ((art53Frame p).isSome → art54Frame p = none) := by
  intro p; cases p <;> decide

/-- Every frame has min ≤ max, max = 10 × min, and the muito grave frames are 2,5 × the grave ones. -/
theorem frames_shape : ∀ f ∈ [frame51, frame52g, frame52mg, frame53, frame54g, frame54mg],
    f.min ≤ f.max ∧ f.max = 10 * f.min := by decide

/-- The same violation of art. 7 is muito grave for the armador (n.º 1) but art. 7 n.º 2 is only grave for the
operator; art. 38 n.º 1 c) is the only muito grave operator infraction. -/
example : coimaFrame .armador .a7n1 = some frame52mg ∧ coimaFrame .operador .a7n2 = some frame54g ∧
    coimaFrame .operador .a38n1c = some frame54mg := by decide

/-- Source: DL 190/1998 [anexo] art. 49 n.º 3 (vigor 2007-04-26). Share (in percent) of collected coimas:
State 60, authuating entity 15, instructing/deciding entity 25. -/
def revenueShare : Nat × Nat × Nat := (60, 15, 25)

/-- Source: DL 190/1998 [anexo] art. 49 n.º 3 (vigor 2007-04-26). Split of a collected amount (cents); the State
receives the rounding remainder. -/
def splitRevenue (amount : Nat) : Nat × Nat × Nat :=
  let autuante := amount * 15 / 100
  let instrucao := amount * 25 / 100
  (amount - autuante - instrucao, autuante, instrucao)

/-- The shares add up to 100 % and the split distributes the whole amount. -/
theorem revenue_complete (amount : Nat) :
    revenueShare.1 + revenueShare.2.1 + revenueShare.2.2 = 100 ∧
    let s := splitRevenue amount; s.1 + s.2.1 + s.2.2 = amount := by
  refine ⟨by decide, ?_⟩
  simp only [splitRevenue]
  omega

/-! ## Art. 55 — accessory sanctions -/

/-- Source: DL 190/1998 [anexo] art. 55 n.º 1 (vigor 2007-04-26). Forfeiture of the radio equipment is available
when its installation or placing on board was not made under art. 13. -/
def forfeitureAvailable (installedUnderArt13 : Bool) : Bool := !installedUnderArt13

/-- A recorded infraction: who committed it, what was violated, when. -/
structure Infraction where
  offender : Offender
  provision : Provision
  date : Date
  deriving DecidableEq, Repr

/-- Source: DL 190/1998 [anexo] art. 55 n.º 2 (vigor 2007-04-26). Counted infractions: grave or muito grave
infractions "previstas nos artigos 52.º e 53.º" (i.e. those with an art. 52 or art. 53 frame for that offender). -/
def countedFor55 (i : Infraction) : Bool :=
  match coimaFrame i.offender i.provision with
  | some f => f.article == 52 || f.article == 53
  | none => false

/-- Fifth anniversary of a date (end of the art. 55 n.º 2 window, exclusive). -/
def fiveYearsAfter (d : Date) : Date := ⟨d.y + 5, d.m, d.d⟩

/-- Source: DL 190/1998 [anexo] art. 55 n.º 2 (vigor 2007-04-26). Suspension of the operator is available when,
starting from some counted infraction, three or more counted infractions fall within five years of it. -/
def suspensionAvailable (record : List Infraction) : Bool :=
  let counted := record.filter countedFor55
  counted.any fun first =>
    decide ((counted.filter fun i => decide (first.date ≤ i.date) &&
      decide (i.date < fiveYearsAfter first.date)).length ≥ 3)

/-- Source: DL 190/1998 [anexo] art. 55 n.º 2 (vigor 2007-04-26). Suspension of activity: 30 days to one year
(365 days). -/
def suspensionDaysOk (days : Nat) : Bool := 30 ≤ days && days ≤ 365

/-- An infraction committed as operator is never counted by art. 55 n.º 2: it has an art. 51 or
art. 54 frame. -/
theorem operator_never_counted (p : Provision) (d : Date) :
    countedFor55 ⟨.operador, p, d⟩ = false := by
  cases p <;> rfl

/-- **Finding.** Art. 55 n.º 2 does not count the infractions of art. 54: a record with only
infractions committed as operator, however many and however grave, does not open the suspension of
the operator. Infractions of art. 53, committed as comandante or mestre, do count. -/
theorem suspensionAvailable_operator_only_eq_false (record : List Infraction)
    (h : ∀ i ∈ record, i.offender = .operador) : suspensionAvailable record = false := by
  have hnil : record.filter countedFor55 = [] := by
    rw [List.filter_eq_nil_iff]
    intro i hi
    have ho := h i hi
    cases i with
    | mk o p d =>
      simp only at ho; subst ho
      simp [operator_never_counted]
  simp [suspensionAvailable, hnil]

/-- By contrast, three grave armador infractions in a year do trigger the count, though art. 55 n.º 2 names only
operadores as the persons who can be suspended. -/
example : suspensionAvailable
    [⟨.armador, .a4, ⟨2020, 1, 1⟩⟩, ⟨.armador, .a6, ⟨2020, 3, 1⟩⟩, ⟨.armador, .a17, ⟨2020, 6, 1⟩⟩] = true := by
  decide

/-- Three grave operator infractions (art. 54 n.º 1) in a year: not counted. -/
example : suspensionAvailable
    [⟨.operador, .a7n2, ⟨2020, 1, 1⟩⟩, ⟨.operador, .a33n4, ⟨2020, 3, 1⟩⟩,
     ⟨.operador, .a35n1, ⟨2020, 6, 1⟩⟩] = false := by decide

end Law.Acts.DL_190_1998.P007
