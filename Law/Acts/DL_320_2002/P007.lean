import Law.Common

/-!
# DL 320/2002 — maintenance and inspection of lifts, goods lifts, escalators and moving walks, batch 007

## Articles formalized (all, [decreto])
1 (scope, exclusion of goods lifts < 100 kg), 3 (maintenance duty, joint liability, 48-hour notice of
immobilisation), 8 (inspection periodicity table, access-level shops ignored, biennial after two inspections,
reinspection, extraordinary inspection), 9 (accident reporting: 3 days / immediate, sealing), 13 (coima frames,
natural-person cap), 15 (distribution of coima proceeds, with art. 14 authority and art. 28 n.º 3 regions),
16 (ECE/AIE recognition kept, extended to one year after entry into force), 17 (doorless cabins: 5 years,
exceptions, notice; load control: 3 years), 19 (transitional municipal contracts), 22 (listing deadlines),
28 (coima revenue in the Autonomous Regions), 29 (entry into force 90 days after publication).

## Modelling choices and readings
* Money in cents; shares in milli-percent (`Law.Common`); distributions exact with `Law.scaled`.
* Publication date 2002-12-28 is taken from the DRE header shown for every article (DR n.º 300/2002).
* Art. 8 n.º 2: shops/services at the level of the main access are "not considered": a mixed building whose only
  commercial part is at access level is treated as residential, a commercial building whose only commercial
  part is at access level falls to the residual case vi). This is our reading of a short provision.
* Art. 8 n.º 3: after two periodic inspections the period is `min base 2`; since the shortest period in n.º 1
  is 2 years, every installation becomes biennial (`period_after_two_is_two`).
* Art. 9 n.º 1 "comunicação imediata" is encoded as a 0-day deadline. "ferimentos graves" and "prejuízos
  materiais importantes" are Bool inputs.
* Art. 13 n.º 2 (negligence and attempt punishable) is reflected by applying the same frame; any effect of negligence on the frame
  is not stated in the article and is not modelled.
* Art. 16 n.º 3 / 17 n.º 5: dates computed from art. 29. Art. 17 n.º 5 ("no prazo máximo de três anos") gives no
  start; both readings (publication / entry into force) are encoded, `load_control_readings_differ`.
* Art. 19 n.º 2 "cinco anos" measured in months (≤ 60).
* Art. 22 n.º 1: an installation put into service on day t must be on the first list due on or after t
  (31 January or 31 July); "nos seis meses anteriores" read as the half-year ending on the deadline.

## Notes (not findings)
* The DB marks Anexo I (EMA statute) and art. 6 as revoked (vigor 2013-09-26) while art. 13 e)–g), which point to
  them, are shown in their 1900-01-01 (original) state. We formalize the text as shown.
* Art. 8 n.º 1 a) i) requires commercial buildings to be "abertos ao público": a commercial building not open
  to the public falls to vi) (6 years), longer than a mixed building (4 years) (`closed_commercial_longer`).
  Probably intended; noted only.
* Art. 8 n.º 1 a) iii): cliff at 32 dwellings / 8 floors (`dwellings_cliff`), intended.
* Art. 13 e) for a natural person: minimum 3 750 € equals the n.º 4 cap, so the frame collapses to one value
  (`frame_e_natural_point`). Anexo I n.º 2.2 a) presupposes a company, so e) and f) will rarely reach natural
  persons; g) (activity without registration) can (see Findings).
* Art. 3 n.º 3: the presumption that contracts include the art. 5 minimum is encoded by evaluating liability
  with the minimum content regardless of the actual contract (`liability_ignores_contract_gaps`).

## Findings
* `frame_g_natural_empty`, `frame_f_natural_empty`: depends on the reading. Art. 13 n.º 1 f) and g)
  have coimas «De (euro) 7500 a (euro) 37500»; n.º 4 says that «No caso de pessoa singular, o
  montante máximo da coima a aplicar é de (euro) 3750», and does not say what happens to the
  minimum. The duties that the two alíneas punish are in art. 6 and in anexo I, which the database
  marks as revoked by Lei 65/2013 (art. 40) since 2013-09-26. That law is not in the database, so
  its own coimas were not checked.
  - n.º 4 lowers only the maximum, and a natural person can commit the offence: the minimum exceeds
    the maximum and no coima is lawful;
  - the maximum of n.º 4 prevails over the minimum and the coima is 3 750 €, or only a company can
    commit the offence. No defect.

## Left out
Art. 1 n.º 2 list of DL 295/98 art. 2 n.º 2 exclusions (an input), art. 13 n.º 3 / 5 (references to RGEU
art. 162 and RGCO art. 21), art. 22 n.º 4–5 (list format, municipal controls), art. 19 n.º 4 (publicity),
art. 28 n.º 1–2 (regional competence), the contents of the annexes.
-/

namespace Law.Acts.DL_320_2002.P007

open Law

/-! ## Dates (art. 29) -/

/-- Publication date of DL 320/2002 (DR n.º 300/2002, Série I-A, 2002-12-28, header of every article). -/
def publication : Date := ⟨2002, 12, 28⟩

/-- Source: DL 320/2002 [decreto] art. 29 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def entryIntoForce : Date := publication.addDays 90

theorem entryIntoForce_eq : entryIntoForce = ⟨2003, 3, 28⟩ := by decide +kernel

/-! ## Art. 1 — scope -/

inductive Kind | ascensor | montaCargas | escadaMecanica | tapeteRolante
  deriving DecidableEq, Repr

/-- Source: DL 320/2002 [decreto] art. 1 n.º 1-2 (vigor 1900-01-01). An installation in service is covered
unless listed in DL 295/98 art. 2 n.º 2 (input) or it is a goods lift with nominal load below 100 kg. -/
def inScope (k : Kind) (inService : Bool) (excludedBy295_98 : Bool) (nominalLoadKg : Nat) : Bool :=
  inService && !excludedBy295_98 && !(k == .montaCargas && nominalLoadKg < 100)

theorem goods_lift_100kg_in : inScope .montaCargas true false 100 = true := rfl
theorem goods_lift_99kg_out : inScope .montaCargas true false 99 = false := rfl

/-! ## Art. 3 — maintenance duty and liability -/

structure Accident where
  deficientMaintenance : Bool
  breachOfRules : Bool
  /-- actual contract content falls short of the art. 5 minimum -/
  contractBelowMinimum : Bool
  deriving Repr

/-- Source: DL 320/2002 [decreto] art. 3 n.º 1-3 (vigor 1900-01-01). The EMA is liable (criminal and civil) for
accidents caused by deficient maintenance or breach of the rules; the owner is jointly liable (insurer transfer
possible); contracts are presumed to include the art. 5 minimum, so a short contract does not exonerate. -/
def emaLiable (a : Accident) : Bool := a.deficientMaintenance || a.breachOfRules

/-- Source: DL 320/2002 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Owner jointly liable whenever the EMA is;
the liability may have been transferred to an insurer. -/
def ownerJointlyLiable (a : Accident) (transferredToInsurer : Bool) : Bool :=
  emaLiable a && !transferredToInsurer

theorem liability_ignores_contract_gaps (a : Accident) :
    emaLiable { a with contractBelowMinimum := true } = emaLiable { a with contractBelowMinimum := false } := rfl

/-- Source: DL 320/2002 [decreto] art. 3 n.º 4-5 (vigor 1900-01-01). On a serious risk the EMA must immobilise
the installation at once and notify owner and câmara in writing within 48 hours. -/
def gravRiskCompliant (seriousRisk immobilised : Bool) (hoursToNoticeOwner hoursToNoticeCamara : Nat) : Bool :=
  !seriousRisk || (immobilised && hoursToNoticeOwner ≤ 48 && hoursToNoticeCamara ≤ 48)

/-! ## Art. 8 — inspection periodicity -/

inductive Use
  | comercial (abertoAoPublico : Bool)
  | misto
  | habitacional (fogos pisos : Nat)
  | industrial
  | outro
  deriving Repr

/-- Source: DL 320/2002 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Shops/services at main-access level are not
considered: a mixed building with only such shops counts as residential; a commercial one falls to the residual
case. -/
def effectiveUse (u : Use) (onlyAccessLevelCommerce : Bool) (fogos pisos : Nat) : Use :=
  if onlyAccessLevelCommerce then
    match u with
    | .misto => .habitacional fogos pisos
    | .comercial _ => .outro
    | other => other
  else u

/-- Source: DL 320/2002 [decreto] art. 8 n.º 1 a) (vigor 1900-01-01). Lift inspection period in years by
building use: i) open commercial 2, ii) mixed 4, iii) residential > 32 dwellings or > 8 floors 4, iv) other
residential 6, v) industrial 6, vi) other 6. -/
def liftPeriod : Use → Nat
  | .comercial aberto => if aberto then 2 else 6
  | .misto => 4
  | .habitacional f p => if f > 32 || p > 8 then 4 else 6
  | .industrial => 6
  | .outro => 6

/-- Source: DL 320/2002 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Base inspection period in years: lifts by
use, escalators and moving walks 2, goods lifts 6. -/
def basePeriod (k : Kind) (u : Use) : Nat :=
  match k with
  | .ascensor => liftPeriod u
  | .escadaMecanica | .tapeteRolante => 2
  | .montaCargas => 6

/-- Source: DL 320/2002 [decreto] art. 8 n.º 3 (vigor 1900-01-01). After two periodic inspections the period
becomes biennial, unless n.º 1 already gives a shorter one. -/
def period (k : Kind) (u : Use) (completedPeriodic : Nat) : Nat :=
  if completedPeriodic ≥ 2 then min (basePeriod k u) 2 else basePeriod k u

theorem basePeriod_values (k : Kind) (u : Use) :
    basePeriod k u = 2 ∨ basePeriod k u = 4 ∨ basePeriod k u = 6 := by
  cases k <;> simp only [basePeriod] <;> try (cases u <;> simp only [liftPeriod] <;> (try split) <;> simp)
  all_goals simp

theorem period_after_two_is_two (k : Kind) (u : Use) (n : Nat) (h : n ≥ 2) : period k u n = 2 := by
  unfold period; rcases basePeriod_values k u with h1 | h1 | h1 <;> simp [h, h1]

theorem dwellings_cliff :
    basePeriod .ascensor (.habitacional 32 8) = 6 ∧ basePeriod .ascensor (.habitacional 33 8) = 4 := by decide

theorem closed_commercial_longer :
    basePeriod .ascensor (.comercial false) > basePeriod .ascensor .misto := by decide

/-- Source: DL 320/2002 [decreto] art. 8 n.º 5-6 (vigor 1900-01-01). A reinspection is due when safety clauses
were imposed; an extraordinary inspection happens only if the câmara so decides on a user complaint. -/
def furtherInspection (safetyClausesImposed userComplaint camaraDecides : Bool) : Bool × Bool :=
  (safetyClausesImposed, userComplaint && camaraDecides)

/-! ## Art. 9 — accidents -/

/-- Source: DL 320/2002 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Deadline (days) to report an accident to the
câmara: 3 days, immediate (0) with fatalities. -/
def reportDeadlineDays (fatalities : Bool) : Nat := if fatalities then 0 else 3

/-- Source: DL 320/2002 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Report on time. -/
def reportOnTime (fatalities : Bool) (daysElapsed : Nat) : Bool := daysElapsed ≤ reportDeadlineDays fatalities

/-- Source: DL 320/2002 [decreto] art. 9 n.º 2-3 (vigor 1900-01-01). Immobilise and seal until the inspection
and technical report (which must instruct the inquiry). -/
def mustSeal (deaths seriousInjuries importantDamage : Bool) : Bool :=
  deaths || seriousInjuries || importantDamage

theorem death_immediate_and_sealed (s d : Bool) :
    reportDeadlineDays true = 0 ∧ mustSeal true s d = true := by simp [reportDeadlineDays, mustSeal]

/-! ## Art. 13 — coimas -/

inductive Offence | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: DL 320/2002 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Coima frame (min, max) in cents. -/
def frame : Offence → Cents × Cents
  | .a => (25000, 100000)
  | .b => (25000, 500000)
  | .c => (100000, 500000)
  | .d => (250000, 750000)
  | .e => (375000, 3000000)
  | .f => (750000, 3750000)
  | .g => (750000, 3750000)

/-- Source: DL 320/2002 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Natural persons: maximum 3 750 €. -/
def naturalPersonCap : Cents := 375000

/-- Source: DL 320/2002 [decreto] art. 13 n.º 1-2, 4 (vigor 1900-01-01). Applicable frame, also for negligence
and attempt (n.º 2: both punishable; no reduction stated). -/
def applicableFrame (o : Offence) (naturalPerson : Bool) : Cents × Cents :=
  ((frame o).1, if naturalPerson then min (frame o).2 naturalPersonCap else (frame o).2)

def lawfulCoima (o : Offence) (naturalPerson : Bool) (x : Cents) : Prop :=
  (applicableFrame o naturalPerson).1 ≤ x ∧ x ≤ (applicableFrame o naturalPerson).2

/-- Finding that depends on the reading: if art. 13 n.º 4 lowers only the maximum and a natural
person can commit g), the frame is empty. No defect if n.º 4 prevails over the minimum, or if only a
company can commit g). -/
theorem frame_g_natural_empty (x : Cents) : ¬ lawfulCoima .g true x := by
  unfold lawfulCoima applicableFrame frame naturalPersonCap; simp only [if_true]
  intro ⟨h1, h2⟩; unfold Cents at *; omega

/-- The same for f), on the same reading. -/
theorem frame_f_natural_empty (x : Cents) : ¬ lawfulCoima .f true x := by
  unfold lawfulCoima applicableFrame frame naturalPersonCap; simp only [if_true]
  intro ⟨h1, h2⟩; unfold Cents at *; omega

theorem frame_e_natural_point (x : Cents) : lawfulCoima .e true x ↔ x = 375000 := by
  unfold lawfulCoima applicableFrame frame naturalPersonCap; simp only [if_true]
  unfold Cents at *; constructor
  · intro ⟨h1, h2⟩; omega
  · intro h; omega

theorem frames_nonempty_legal (o : Offence) : (frame o).1 ≤ (frame o).2 := by
  cases o <;> decide

/-! ## Art. 14 / 15 / 28 — who fines and where the money goes -/

inductive Authority | presidenteCamara | diretorGeralEnergia
  deriving DecidableEq, Repr

/-- Source: DL 320/2002 [decreto] art. 14 (vigor 1900-01-01). Câmara president for a)–c), DG Energia otherwise. -/
def authority : Offence → Authority
  | .a | .b | .c => .presidenteCamara
  | _ => .diretorGeralEnergia

structure Shares where
  camara : Int
  estado : Int
  dge : Int
  direcaoRegional : Int
  regiaoAutonoma : Int
  deriving Repr

/-- Source: DL 320/2002 [decreto] art. 15 n.º 1-2 (vigor 1900-01-01); DL 320/2002 [decreto] art. 28 n.º 3
(vigor 1900-01-01). Split of a coima `x` (units of 10⁻⁵ cent): all to the câmara when fined by its president;
60/25/15 % State/DGE/regional directorate when fined by the DG; all to the Region when applied there. -/
def distribute (o : Offence) (inRegiaoAutonoma : Bool) (x : Cents) : Shares :=
  if inRegiaoAutonoma then ⟨0, 0, 0, 0, scaled x 100000⟩
  else match authority o with
    | .presidenteCamara => ⟨scaled x 100000, 0, 0, 0, 0⟩
    | .diretorGeralEnergia => ⟨0, scaled x 60000, scaled x 25000, scaled x 15000, 0⟩

theorem distribute_total (o : Offence) (r : Bool) (x : Cents) :
    let s := distribute o r x
    s.camara + s.estado + s.dge + s.direcaoRegional + s.regiaoAutonoma = scaled x 100000 := by
  unfold distribute; cases r <;> cases o <;> simp [authority, scaled] <;> omega

/-! ## Art. 16 — former ECE / AIE -/

/-- Date one year after entry into force (2003-03-28 + 1 year). -/
def oneYearAfterEntry : Date := ⟨2004, 3, 28⟩

/-- Source: DL 320/2002 [decreto] art. 16 n.º 1-3 (vigor 1900-01-01). Former ECE/AIE keep acting as EMA/EI until
their certificate/recognition ends, extended to one year after entry into force if it ends earlier. -/
def recognitionEnd (certEnd : Date) : Date :=
  if certEnd < oneYearAfterEntry then oneYearAfterEntry else certEnd

theorem oneYearAfterEntry_consistent : entryIntoForce = ⟨oneYearAfterEntry.y - 1, 3, 28⟩ := by decide +kernel

theorem recognition_at_least_one_year (c : Date) : oneYearAfterEntry ≤ recognitionEnd c := by
  unfold recognitionEnd; split
  · exact Nat.le_refl _
  · rename_i h; exact Nat.le_of_not_lt h

/-! ## Art. 17 — doorless cabins, load control -/

/-- Source: DL 320/2002 [decreto] art. 17 n.º 1-3 (vigor 1900-01-01). Doorless cabins must be fitted with doors
within five years of publication (by 2007-12-28) unless the building is exclusively residential or a dispensation
/ alternative was granted. Returns the deadline, if any. -/
def doorDeadline (exclusivelyResidential dispensed : Bool) : Option Date :=
  if exclusivelyResidential || dispensed then none else some ⟨publication.y + 5, 12, 28⟩

/-- Source: DL 320/2002 [decreto] art. 17 n.º 4 (vigor 1900-01-01). A usage notice is required in the residential
and dispensed cases. -/
def noticeRequired (doorless exclusivelyResidential dispensed : Bool) : Bool :=
  doorless && (exclusivelyResidential || dispensed)

theorem no_deadline_iff_notice (r d : Bool) :
    (doorDeadline r d).isNone = noticeRequired true r d := by
  cases r <;> cases d <;> rfl

/-- Source: DL 320/2002 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Load control within three years; start not
stated: from publication (`fromEntry = false`) or entry into force. -/
def loadControlDeadline (fromEntry : Bool) : Date :=
  if fromEntry then ⟨2006, 3, 28⟩ else ⟨2005, 12, 28⟩

theorem load_control_readings_differ : loadControlDeadline false < loadControlDeadline true := by decide

/-! ## Art. 19 — transitional municipal contracts -/

/-- Source: DL 320/2002 [decreto] art. 19 n.º 1-3 (vigor 1900-01-01). A municipality lacking conditions at entry
into force may contract with central services; the contract must be signed by entry into force and last at most
five years. -/
def transitionalContractValid (lacksConditions : Bool) (signed : Date) (durationMonths : Nat) : Bool :=
  lacksConditions && decide (signed ≤ entryIntoForce) && decide (durationMonths ≤ 60)

/-! ## Art. 22 — listing deadlines -/

/-- Source: DL 320/2002 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Installer list deadline covering an
installation put into service on `t`: the next 31 January or 31 July. -/
def installerDeadline (t : Date) : Date :=
  if t.m ≤ 1 then ⟨t.y, 1, 31⟩ else if t.m ≤ 7 then ⟨t.y, 7, 31⟩ else ⟨t.y + 1, 1, 31⟩

/-- Source: DL 320/2002 [decreto] art. 22 n.º 3 (vigor 1900-01-01). EMA annual list of maintained installations,
due by 31 October of year `y`. -/
def emaDeadline (y : Nat) : Date := ⟨y, 10, 31⟩

theorem installerDeadline_after (t : Date) (hm : t.m ≤ 12) (hd : t.d ≤ 31) : t ≤ installerDeadline t := by
  show t.key ≤ (installerDeadline t).key
  unfold installerDeadline Date.key
  split
  · simp; omega
  · split <;> simp <;> omega

end Law.Acts.DL_320_2002.P007
