import Law.Common

/-!
# DL 267/2007 (blood and blood components: quality and safety), arts. 6, 8, 11, 13, 14, 28–31, 33, 34

## Articles formalized
* 6 n.º 1: periodic inspections, interval not exceeding two years (`inspectionIntervalOk`).
* 8 n.ºs 2, 4, 6: qualifications of the person responsible for a blood service, the fallback when n.º 2
  cannot be met, and the qualifications of a delegate; n.ºs 3, 5 as `Bool` duties.
* 11 n.º 2: the DGS norm on good practice, due within 30 days of entry into force.
* 13 n.º 2: records kept for at least 15 years; 14 n.º 7: full-traceability data kept for at least 30 years.
* 28 n.º 2: annual report to the Commission by 30 June of the following year; n.º 3 triennial report.
* 29: classification of the contra-ordenações (leve / grave / muito grave) by breached provision,
  reincidence windows (6 months for leves, 5 years for graves); n.º 5 negligence and attempt halve the amounts.
* 30: the coima frames by class and type of person.
* 31: accessory sanctions, imposed with the coima, at most two years from the final decision.
* 33: split of the coima proceeds 60 / 30 / 10 %.
* 34: six-month adaptation period from publication (2007-07-24), i.e. until 2008-01-24 (spent).

## Modelling choices and readings
* Money in integer cents (`Nat`). A frame with no stated minimum ("até") has `lo = none`.
* 29 n.º 5: "os montantes das coimas … reduzidos a metade" is read as halving both limits of the frame
  (exact halving, admissible iff `lo ≤ 2c ≤ hi`).
* 30 b): "desde 500 a 1500, para pessoas singulares, e até 15 000, para pessoas colectivas" states no minimum for
  legal persons. Literal reading L: no minimum; reading S: the 500 € floor is shared. `grave_readings_differ`:
  they differ exactly for legal-person coimas below 500 €. Under L a legal person may get a lower grave coima than
  any natural person (`grave_legal_below_natural_L`). Treated as a drafting ellipsis, not a finding.
* 29 n.º 3 o) / n.º 4 r): "nos últimos seis meses" / "cinco anos" are read inclusively in whole months (≤ 6, ≤ 60).
* 8 n.º 6 applies "na impossibilidade de cumprimento do exigido no n.º 2", a `Bool` input. Experience in whole years.
* 11 n.º 2: the entry-into-force date is a parameter: the text in the DB is the amended one (vigor 2017-07-28) and
  says "após a entrada em vigor do presente decreto-lei"; art. 36 (read from the DB) puts the original entry into
  force on the day after publication, so for the original text the deadline is 2007-08-24 (`art11_original_deadline`).
* Judgment facts ("sempre que necessário", "gravidade da infracção e da culpa", "de imediato") are `Bool` inputs.

## FINDINGS
* `art26_double_class`: art. 29 classifies «O incumprimento do disposto no artigo 26.º» both as
  grave (n.º 3 j)) and as muito grave (n.º 4 c)), in identical words. The two frames are disjoint
  except at their shared boundary (`art26_frames_disjoint`), so the text gives no single coima frame
  for a breach of art. 26 (data protection, confidentiality), and whoever applies it has to choose.
  DL 185/2015, which amended art. 29, is not in the DB, so the origin of the repetition is not
  confirmed.

## Notes (not findings)
* Art. 8 n.º 4 requires a delegate to hold the n.º 2 qualifications even when the responsible person was chosen
  under the n.º 6 fallback (n.º 2 impossible): if no n.º 2-qualified person is available, no delegation is possible
  (`fallback_blocks_delegation`), and a delegate may need to be more qualified than the delegator.
* Art. 29 n.º 3 p) penalizes not sending the art. 28 n.º 1 activity report, but art. 28 n.º 1 sets no deadline.
* Art. 29 n.º 4 b) makes breach of "artigo 11.º" muito grave although its n.º 2 is a duty of the DGS itself.
* Art. 29 lists art. 17 in three classes, but each time with different paragraphs of anexo VI parte
  A; those paragraphs are modelled as numbers (n.º 1, 10, 11 leve; 2–6, 8, 9 grave; 7 muito grave);
  n.º 12+ unclassified. `only_art26_ambiguous` (art. 26 is the only breach with two classes) holds
  only with this reading of art. 17, so it is not part of the finding.
* Class boundaries touch: leve max = grave natural min (500 €), grave natural max = muito grave natural min (1 500 €),
  grave legal max = muito grave legal min (15 000 €).
* Arts. 6 n.ºs 3–5, 11 n.ºs 1 and 3, 14 n.ºs 1–6 are qualitative duties without a decidable parameter; they are
  covered only through the art. 29 classification of their breach.

## Left out
* The content of the annexes (II–XI); the RGCO general rules.
-/

namespace Law.Acts.DL_267_2007.P007

open Law

/-! ## Date helpers -/

/-- Same day `k` years later (29 February is not adjusted; the statute does not say). -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- Same day `k` months later (day not clamped). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  ⟨t.y + idx / 12, idx % 12 + 1, t.d⟩

/-! ## Art. 6: inspections -/

/-- Source: DL 267/2007 [decreto] art. 6 n.º 1 (vigor 2015-10-01). Periodic inspections "com um intervalo que não
deve exceder os dois anos": the next inspection is on time iff it is no later than two years after the last. -/
def inspectionIntervalOk (last next : Date) : Bool := decide (next ≤ addYears last 2)

/-! ## Art. 8: person responsible for the blood service -/

structure Person where
  physician : Bool
  immunoHaemSpecialist : Bool
  /-- whole years of experience in immuno-haemotherapy -/
  yearsImmunoHaem : Nat
  /-- licenciado em Medicina ou Ciências Farmacêuticas e Biológicas -/
  licMedPharmBio : Bool
  /-- whole years of experience in blood services or transfusion medicine services -/
  yearsBloodServices : Nat

/-- Source: DL 267/2007 [decreto] art. 8 n.º 2 (vigor 2015-10-01). Physician, specialist in imuno-hemoterapia,
at least two years of experience in that area. -/
def meetsN2 (p : Person) : Bool := p.physician && p.immunoHaemSpecialist && decide (2 ≤ p.yearsImmunoHaem)

/-- Source: DL 267/2007 [decreto] art. 8 n.º 6 (vigor 2015-10-01). When n.º 2 cannot be met, a graduate in
Medicine or Pharmaceutical and Biological Sciences with at least five years in blood / transfusion services. -/
def meetsN6 (p : Person) : Bool := p.licMedPharmBio && decide (5 ≤ p.yearsBloodServices)

/-- Source: DL 267/2007 [decreto] art. 8 n.ºs 2 and 6 (vigor 2015-10-01). Eligibility of the responsible person;
`n2Impossible` is the fact "impossibilidade de cumprimento do exigido no n.º 2". -/
def eligibleResponsible (n2Impossible : Bool) (p : Person) : Bool := meetsN2 p || (n2Impossible && meetsN6 p)

/-- Source: DL 267/2007 [decreto] art. 8 n.º 4 (vigor 2015-10-01). The n.º 1 functions may be delegated only to
someone with the n.º 2 qualifications (no fallback for delegates). -/
def eligibleDelegate (p : Person) : Bool := meetsN2 p

/-- Source: DL 267/2007 [decreto] art. 8 n.ºs 3 and 5 (vigor 2015-10-01). Identification before DGS and IPST
(n.º 3) and immediate communication of any substitute's name and start date to both (n.º 5); breaches are
contra-ordenações leves (art. 29 n.º 2 a)). -/
def art8FormalDutiesMet (identifiedDGS identifiedIPST : Bool) (substituted communicatedImmediately : Bool) : Bool :=
  identifiedDGS && identifiedIPST && (!substituted || communicatedImmediately)

/-- Note: whenever n.º 2 is impossible to meet in the available pool, no one in that pool can be a delegate,
although n.º 6 lets a responsible person be appointed. -/
theorem fallback_blocks_delegation (pool : List Person) (h : ∀ p ∈ pool, meetsN2 p = false) :
    ∀ p ∈ pool, eligibleDelegate p = false ∧ (eligibleResponsible true p = meetsN6 p) := by
  intro p hp
  have := h p hp
  simp [eligibleDelegate, eligibleResponsible, this]

/-! ## Art. 11: DGS norm on good practice -/

/-- Source: DL 267/2007 [decreto] art. 11 n.º 2 (vigor 2017-07-28). The DGS defines good practice by norm "no
prazo máximo de 30 dias após a entrada em vigor"; `entry` is that date (a parameter, see header). -/
def art11NormDeadline (entry : Date) : Date := entry.addDays 30

/-- Source: DL 267/2007 [decreto] art. 36 (vigor 1900-01-01). Entry into force the day after publication
(publication 2007-07-24, from the act's header in the DB). -/
def originalEntry : Date := (⟨2007, 7, 24⟩ : Date).addDays 1

theorem art11_original_deadline : art11NormDeadline originalEntry = ⟨2007, 8, 24⟩ := by decide +kernel

/-! ## Arts. 13 and 14: record retention -/

/-- Source: DL 267/2007 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Records of anexos IV–VII kept "por um período
mínimo de 15 anos". -/
def recordsRetentionOk (created discarded : Date) : Bool := decide (addYears created 15 ≤ discarded)

/-- Source: DL 267/2007 [decreto] art. 14 n.º 7 (vigor 2015-10-01). Full-traceability data (anexo IX) kept "pelo
prazo mínimo de 30 anos". -/
def traceabilityRetentionOk (created discarded : Date) : Bool := decide (addYears created 30 ≤ discarded)

/-- The 30-year rule is strictly stronger than the 15-year one. -/
theorem trace_retention_implies_records (c d : Date) (h : traceabilityRetentionOk c d = true) :
    recordsRetentionOk c d = true := by
  simp only [traceabilityRetentionOk, recordsRetentionOk, decide_eq_true_eq, addYears] at *
  show Date.key _ ≤ Date.key _
  have h' : Date.key _ ≤ Date.key _ := h
  simp only [Date.key] at *; omega

/-! ## Art. 28: reports -/

/-- Source: DL 267/2007 [decreto] art. 28 n.º 2 (vigor 2015-10-01). Annual report on serious adverse reactions
and events of year `refYear`, due to the Commission "até 30 de junho" of the following year. -/
def commissionReportDeadline (refYear : Nat) : Date := ⟨refYear + 1, 6, 30⟩

/-- Source: DL 267/2007 [decreto] art. 28 n.º 3 (vigor 2015-10-01). One activity report "em cada triénio":
a sequence of report years is compliant iff each three-year window `[s, s+2]` contains one. -/
def triennialOk (reportYears : List Nat) (s : Nat) : Bool := reportYears.any (fun y => s ≤ y && y ≤ s + 2)

/-! ## Art. 29: classification of contra-ordenações -/

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- The breached provision or conduct, as listed in art. 29 n.ºs 2–4. -/
inductive Breach
  | art5                          -- 3 a)
  | art5UnauthorisedContinued     -- 4 a)
  | art8 (n : Nat)                -- 2 a) n.ºs 3, 5; 3 b) n.ºs 1, 2, 4, 6
  | art9                          -- 3 c)
  | art10 (n : Nat)               -- 3 d) n.ºs 2, 3
  | art11                         -- 4 b)
  | art12                         -- 3 e)
  | art13                         -- 3 f)
  | traceabilityImpossible        -- 3 g) arts. 14–16
  | art17AnnexA (n : Nat)         -- 2 b) n.ºs 1, 10, 11; 3 h) 2–6, 8, 9; 4 d) 7
  | art18AnnexB                   -- 4 e)
  | art19 | art20 | art21 | art22 | art23 -- 4 f)–j)
  | art24                         -- 3 i)
  | art25                         -- 4 l)
  | art26                         -- 3 j) and 4 c)
  | art28n1ReportNotSent          -- 3 p)
  | instructionsDisregarded       -- 3 l)
  | instructionsReiterated        -- 4 p)
  | infoResistance                -- 3 m)
  | infoRefusal                   -- 4 q)
  | licenceMisuse                 -- 4 m)
  | qualityHarmGraveDanger        -- 4 n)
  | coverUpOf (g : Gravity)       -- 3 n) (leve), 4 o) (grave / muito grave)
  | reincidence (prior : Gravity) (monthsSincePrior : Nat) -- 3 o), 4 r)
  deriving Repr

/-- Source: DL 267/2007 [decreto] art. 29 n.ºs 2, 3 and 4 (vigor 2015-10-01). Every class the text assigns to a
breach (a list: the text may assign none or several). -/
def classes : Breach → List Gravity
  | .art5 => [.grave]
  | .art5UnauthorisedContinued => [.muitoGrave]
  | .art8 n => if n = 3 ∨ n = 5 then [.leve] else if n = 1 ∨ n = 2 ∨ n = 4 ∨ n = 6 then [.grave] else []
  | .art9 => [.grave]
  | .art10 n => if n = 2 ∨ n = 3 then [.grave] else []
  | .art11 => [.muitoGrave]
  | .art12 => [.grave]
  | .art13 => [.grave]
  | .traceabilityImpossible => [.grave]
  | .art17AnnexA n =>
      if n = 1 ∨ n = 10 ∨ n = 11 then [.leve]
      else if n = 2 ∨ n = 3 ∨ n = 4 ∨ n = 5 ∨ n = 6 ∨ n = 8 ∨ n = 9 then [.grave]
      else if n = 7 then [.muitoGrave] else []
  | .art18AnnexB => [.muitoGrave]
  | .art19 | .art20 | .art21 | .art22 | .art23 => [.muitoGrave]
  | .art24 => [.grave]
  | .art25 => [.muitoGrave]
  | .art26 => [.grave, .muitoGrave]
  | .art28n1ReportNotSent => [.grave]
  | .instructionsDisregarded => [.grave]
  | .instructionsReiterated => [.muitoGrave]
  | .infoResistance => [.grave]
  | .infoRefusal => [.muitoGrave]
  | .licenceMisuse => [.muitoGrave]
  | .qualityHarmGraveDanger => [.muitoGrave]
  | .coverUpOf .leve => [.grave]
  | .coverUpOf _ => [.muitoGrave]
  | .reincidence .leve m => if m ≤ 6 then [.grave] else []
  | .reincidence .grave m => if m ≤ 60 then [.muitoGrave] else []
  | .reincidence .muitoGrave _ => []

/-- **Finding.** Breach of art. 26 is classified both grave (n.º 3 j)) and muito grave (n.º 4 c)). -/
theorem art26_double_class : Gravity.grave ∈ classes .art26 ∧ Gravity.muitoGrave ∈ classes .art26 := by decide

/-- With art. 17 read by the paragraph numbers of anexo VI, as modelled in `classes`, art. 26 is the
only listed breach with more than one class. -/
theorem only_art26_ambiguous (b : Breach) (h : 1 < (classes b).length) : b = .art26 := by
  cases b with
  | art26 => rfl
  | art8 n => simp only [classes] at h; split at h <;> (try split at h) <;> simp at h
  | art10 n => simp only [classes] at h; split at h <;> simp at h
  | art17AnnexA n =>
      simp only [classes] at h; split at h <;> (try split at h) <;> (try split at h) <;> simp at h
  | coverUpOf g => cases g <;> simp [classes] at h
  | reincidence g m => cases g <;> simp only [classes] at h <;> (try split at h) <;> simp at h
  | _ => simp [classes] at h

/-- Reincidence escalates one class up: leves within six months become graves, graves within five years
muito graves; outside the window, or for a prior muito grave, n.ºs 3 o) / 4 r) do not apply. -/
theorem reincidence_window (m : Nat) :
    (classes (.reincidence .leve m) = [.grave] ↔ m ≤ 6) ∧
    (classes (.reincidence .grave m) = [.muitoGrave] ↔ m ≤ 60) := by
  simp only [classes]; constructor <;> constructor <;> intro h <;> (try split at h) <;> (try split) <;> simp_all

/-! ## Art. 30: coima frames; art. 29 n.º 5: negligence and attempt -/

inductive PersonKind | natural | legal
  deriving DecidableEq, Repr

structure Frame where
  lo : Option Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Reading of art. 30 b) for legal persons: `literal` (no minimum) or `sharedFloor` (the 500 € floor). -/
inductive GraveLegalReading | literal | sharedFloor
  deriving DecidableEq, Repr

/-- Source: DL 267/2007 [decreto] art. 30 (vigor 1900-01-01). Frames in cents: leve "até 500"; grave 500–1 500
(natural), "até 15 000" (legal); muito grave 1 500–3 500 (natural), 15 000–44 000 (legal). -/
def frame (r : GraveLegalReading) : Gravity → PersonKind → Frame
  | .leve, _ => ⟨none, 50000⟩
  | .grave, .natural => ⟨some 50000, 150000⟩
  | .grave, .legal => ⟨if r = .sharedFloor then some 50000 else none, 1500000⟩
  | .muitoGrave, .natural => ⟨some 150000, 350000⟩
  | .muitoGrave, .legal => ⟨some 1500000, 4400000⟩

/-- Source: DL 267/2007 [decreto] art. 29 n.º 5 (vigor 2015-10-01). Coima `c` admissible in frame `f`; if the
offence is negligent or attempted ("puníveis a negligência e a tentativa"), both limits are halved. -/
def admissible (f : Frame) (reduced : Bool) (c : Nat) : Bool :=
  let k := if reduced then 2 else 1
  decide (k * c ≤ f.hi) && (match f.lo with | none => true | some l => decide (l ≤ k * c))

theorem grave_readings_differ (c : Nat) (red : Bool) :
    (admissible (frame .literal .grave .legal) red c ≠ admissible (frame .sharedFloor .grave .legal) red c) ↔
    ((if red then 2 else 1) * c < 50000) := by
  cases red <;> simp [admissible, frame] <;> omega

/-- Under the literal reading a legal person can receive a grave coima below every natural person's. -/
theorem grave_legal_below_natural_L :
    admissible (frame .literal .grave .legal) false 10000 = true ∧
    ∀ c, admissible (frame .literal .grave .natural) false c = true → 10000 < c := by
  refine ⟨by decide, ?_⟩
  intro c h; simp [admissible, frame] at h; omega

/-- **Finding (support).** The grave and muito grave frames for art. 26 overlap only at the boundary amount, so
the double classification yields incompatible frames for every other amount. -/
theorem art26_frames_disjoint (r : GraveLegalReading) (p : PersonKind) (c : Nat) :
    admissible (frame r .grave p) false c = true → admissible (frame r .muitoGrave p) false c = true →
    c = (frame r .grave p).hi := by
  cases p <;> cases r <;> simp [admissible, frame] <;> omega

/-- Negligent / attempted coimas never exceed half the intentional maximum. -/
theorem reduced_le_half (r : GraveLegalReading) (g : Gravity) (p : PersonKind) (c : Nat)
    (h : admissible (frame r g p) true c = true) : 2 * c ≤ (frame r g p).hi := by
  simp only [admissible, Bool.and_eq_true, decide_eq_true_eq] at h
  simpa using h.1

/-! ## Art. 31: accessory sanctions -/

inductive Accessory | suspensionOrPartialRevocation | closure
  deriving DecidableEq, Repr

/-- Source: DL 267/2007 [decreto] art. 31 n.ºs 1–2 (vigor 1900-01-01). An accessory sanction may be imposed only
together with a coima, when justified by gravity and guilt (`justified`), for at most two years counted from the
final conviction: `ends` must be no later than `finalDecision` + 2 years. -/
def accessoryOk (_s : Accessory) (withCoima justified : Bool) (finalDecision ends : Date) : Bool :=
  withCoima && justified && decide (ends ≤ addYears finalDecision 2)

/-! ## Art. 33: destination of the proceeds -/

/-- Source: DL 267/2007 [decreto] art. 33 (vigor 2015-10-01). Shares of the proceeds `x` (cents), in tenths of a
cent: 60 % State, 30 % authority that opened the proceedings, 10 % IGAS. -/
def proceedsTenths (x : Nat) : Nat × Nat × Nat := (6 * x, 3 * x, x)

theorem proceeds_exhaust (x : Nat) :
    (proceedsTenths x).1 + (proceedsTenths x).2.1 + (proceedsTenths x).2.2 = 10 * x := by
  simp [proceedsTenths]; omega

/-! ## Art. 34: transitional period -/

/-- Source: DL 267/2007 [decreto] art. 34 (vigor 1900-01-01). Six months from publication (2007-07-24) to adapt
to the requirements; a service is in breach only after this date. Spent since 2008-01-24. -/
def adaptationEnd : Date := addMonths ⟨2007, 7, 24⟩ 6

def adaptationApplies (today : Date) : Bool := decide (adaptationEnd < today)

theorem adaptation_end_value : adaptationEnd = ⟨2008, 1, 24⟩ := by decide

end Law.Acts.DL_267_2007.P007
