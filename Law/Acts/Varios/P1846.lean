import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Varios batch 1846: small acts (gas concession, fishing vessels, bluetongue, social security financing,
# intra-EU veterinary controls, plant-protection training, gaming inspection, electronic notifications)

## Articles formalized
* DL 232/1990 art. 9 (accident report to the DGE within 15 days), 11 (three coima frames in escudos, negligence
  punishable, up to half of the maximum), 12 (distribution of coima proceeds 60/20/20).
* DL 116/1997 art. 1 (scope by length and new/existing status), 2 (definitions of new and existing fishing vessel,
  including the 50 t / 1 % assembly threshold), 9 (newness for the accommodation annex), 13 (entry into force 90 days
  after publication: 1997-08-10).
* DL 146/2002 art. 8 (protection zone radius ≥ 100 km, surveillance zone ≥ 50 km beyond, no live
  attenuated vaccination in the last 12 months), 15 (coima frame 25 € to 3 740,98 € / 44 891,81 €,
  reduced for negligence and attempt), 16 (accessory sanctions, interdiction ≤ 2 years), 17 (auto de
  notícia sent within 10 days), 18 (distribution 10/10/20/60).
* DL 367/2007 art. 11 n.º 4 (employment-stimulus revenue loss financed 50 % by the State), 16 (FEFSS
  reserve of at least two years of pensions), 19 (QCA III counterpart split 50/50, the European
  Social Fund one on the State Budget).
* DL 37/2009 art. 6 (registration 15 working days before activity, retention periods 6 months / 2 years, registration
  obligations), 14 (accessory sanctions, b) to f) ≤ 2 years).
* DL 256/2009 art. 14-A (10-day communication of certification, 5-year records, 30-day communication of trainees,
  n.º 8: training counts only if certified and communicated in advance).
* DL 129/2012 art. 13 (casino weights 9 / 4 / 1,8 / 0,6, machine rooms 50 %, payment by the 10th,
  ASAE transfer of the amount needed, ≤ 50 %, early start for Porto Santo and Açores-Faial), 17 (pay
  percentages of intermediate directors).
* DL 93/2017 art. 5 (retention 2 / 15 years), 6 (no opt-out, 10-day postal window, 24-hour effect), 21 (entry into
  force 2017-07-01, system by end of 2017).

## Modelling choices and readings
* Periods for an act exclude the day of the trigger, and an end on a Sunday or holiday passes to the
  next working day (CC art. 279 e)). None of these articles says how to count the days:
  - DL 232/1990 art. 9 n.º 4: 15 consecutive days, to the letter (art. 3-A n.º 5 says «três dias
    úteis» where it means working days). By CC art. 279 d) «quinze dias» would be two weeks: 14 and
    not 16 March 2026 for an accident of 28 February.
  - DL 146/2002 art. 17 n.º 3: 10 consecutive days, the auto being part of a contraordenação
    process, where criminal procedure applies (DL 433/1982 art. 41 n.º 1). Other reading: working
    days of the CPA.
  - DL 256/2009 art. 14-A n.º 3: 10 working days (CPA art. 87), the authority acting in an
    administrative procedure. Other reading: consecutive days.
  - DL 256/2009 art. 14-A n.º 6 b): 30 consecutive days, a reporting duty of the training entity.
    Other reading: working days.
  - DL 129/2012 art. 13 n.º 7: the 10th of the month, passed in the same way.
* The registration notice of DL 37/2009 art. 6 n.º 7 uses `Law.Prazos.addC` with a
  working-day predicate supplied by the caller and is counted back: the request is timely if there
  are at least 15 working days from its day, which counts, to the eve of the start of activity.
* Coimas: DL 232/1990 and DL 146/2002 give one maximum for intent and negligence, so negligence goes
  up to half of it (DL 433/1982 art. 17 n.º 4). Attempt is punished only where the decree says so
  (art. 13 n.º 1), here DL 146/2002, with both limits halved (arts. 13 n.º 2 and 18 n.º 3). Halves
  are rounded down: the only odd limit is a maximum, for which this admits the same whole amounts.
* Escudo amounts (DL 232/1990) are kept in escudos; no conversion is stated in the article.
* Years and months follow CC art. 279 c) (`addMonths`, and `mesesAntes` counted back). Durations,
  retention periods and windows are not moved to a working day.
* DL 37/2009 art. 6 n.º 6 d) and 11 say how long to keep: the item may be discarded only after that
  last day.
* DL 129/2012 art. 13 n.º 8: the transfer is the amount needed, or half of the running costs of the
  SRIJ when that is less (rounded down to the cent).
* DL 367/2007 art. 19: «Sem prejuízo do disposto no n.º 2 do artigo 4.º» keeps the counterpart of
  the European Social Fund wholly on the State Budget. Other reading: art. 19 splits the whole QCA
  III counterpart in half.
* DL 93/2017 art. 6 n.º 5: «no prazo de 24 horas» is read as exactly 24 hours later. Other reading:
  at most 24 hours later.
* DL 116/1997 art. 2 c): the "50 t ... ou 1 % desse total, quando esta quantidade for inferior à primeira" threshold is
  `min (50 t, 1 %)`; art. 9 n.º 3 c) iii) uses the same rule ("consoante o valor que for mais baixo"):
  `assembly_threshold_iff`.
* DL 116/1997 art. 1 n.º 2 leaves out existing (non-new) vessels between 15 m and 18 m; this follows definition 2 d)
  (existing means ≥ 18 m) and is a deliberate scope choice, not a finding (`scope_gap_15_18`).
* DL 146/2002 art. 8 n.º 4 ("poderá ser alterada") is a judgment input; whether an altered delimitation may go below the
  100 km / 50 km minima is not decided.
* DL 129/2012 art. 13: weights in tenths (9 = 90). Contributions are exact numerators over the total weight; the statute
  does not say how to round.

## Notes (not findings)
* DL 146/2002 art. 18 still names the "DGV" while art. 17 (vigor 2012-10-16) names the DGAV: an unupdated name.
* DL 256/2009 art. 14-A n.º 8 says «em produção integrada, em produção integrada ou em modo de
  produção biológico», and so drops the «proteção integrada» of n.º 1.
* DL 116/1997 art. 2 c) (reference date: the portaria of art. 9) and art. 9 n.º 3 (reference date: the annex / the
  diploma) define "novo" for different purposes ("Para efeitos do número anterior"), so they may differ.
* DL 232/1990 art. 11 n.º 5 and DL 116/1997 art. 9 n.º 1 only point to other instruments.

## Findings
1. DL 116/1997 art. 2 c) i) and iii): the chapeau and items i) and iii) carry no reference date («relativamente ao
   qual: i) Seja celebrado um contrato de construção ou de transformação ...»); only ii) mentions the date of the
   portaria. Read literally, every vessel ≥ 15 m built under a contract, or whose keel was laid, is "novo", so ii) is
   redundant and the class "navio de pesca existente" (d) contains only vessels that were never contracted nor started,
   emptying art. 1 n.º 2 c). `literal_existing_only_unstarted`, `art2_readings_differ`. Depends on reading i) and
   iii) literally (no implied "na data de entrada em vigor da portaria ou após essa data").
2. DL 116/1997 art. 9 n.º 3: a) uses the entry into force of the annex (2020-12-08), but b) and c) use the entry into
   force of «o presente diploma» (DL 116/97 itself: 1997-08-10). A vessel contracted between 1997-08-10 and 2020-12-07
   is never "new" for the annex, whatever its delivery date, while a vessel built without contract whose keel was laid
   in the same period is "new". `art9_contract_window_never_new`, `art9_literal_asymmetry`. Depends on reading
   «presente diploma» as DL 116/97 rather than the amending DL 101-F/2020.
3. DL 93/2017 art. 21 n.º 1: «entra em vigor no dia 1 de julho de 2017», but the act was published on 2017-08-01 (DR
   n.º 147/2017): the fixed entry-into-force date precedes publication by a month. `entry_into_force_precedes_publication`.
   Depends on taking the date literally.
4. DL 129/2012 art. 17 n.º 5 places school directors at a level of «alíneas g) e h) do número
   anterior», but n.º 4 has no alíneas. `remissao_17n5_sem_destino`. The levels g) and h) are in
   n.º 3, which is how the module reads it. Depends on the text of n.º 4 in the database.

## Left out
Pure competence and procedure (DL 232/1990 art. 12 n.º 1; DL 146/2002 art. 17 n.º 1, 2, 4; DL
37/2009 art. 6 n.º 1-5, 10), the list of solidarity expenses in DL 367/2007 art. 11 n.º 1-3
(classification, no computation), the content of the notifications system guarantees (DL 93/2017
art. 5 n.º 3-6).
-/

namespace Law.Acts.Varios.P1846

open Law
open Law.Prazos (addMonths mesesAntes passaFim fimDoPrazo fimDiasUteis emFalta)

/-! ## Coima frames by form of conduct -/

/-- A coima frame (minimum, maximum). -/
structure Frame where
  lo : Int
  hi : Int
  deriving DecidableEq, Repr

/-- The form of the conduct: an intentional or a negligent infraction, or an attempt. -/
inductive Conduta | dolo | negligencia | tentativa
  deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01).
Source: DL 433/1982 [corpo] art. 13 n.º 2 (vigor 1995-10-01).
Source: DL 433/1982 [corpo] art. 18 n.º 3 (vigor 1995-10-01). Frame by conduct: negligence has half
the maximum, a punishable attempt half of both limits. -/
def frameByConduct (f : Frame) : Conduta → Frame
  | .dolo => f
  | .negligencia => ⟨f.lo, f.hi / 2⟩
  | .tentativa => ⟨f.lo / 2, f.hi / 2⟩

/-! ## DL 232/1990 -/

/-- Source: DL 232/1990 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Last day of the «prazo máximo de
15 dias» to send the DGE a detailed report of an accident. -/
def accidentReportDeadline (accident : Date) : Date := passaFim (Date.addDays accident 15)

/-- Source: DL 232/1990 [corpo] art. 9 n.º 4 (vigor 1900-01-01). The concessionária sent the report
of the accident in time. -/
def accidentReportTimely (accident report : Date) : Bool :=
  decide (accident ≤ report) && decide (report ≤ accidentReportDeadline accident)

/-- Saturday, 28 February 2026: day 15 is Sunday, 15 March, so Monday the 16th is in time. -/
example : accidentReportTimely ⟨2026, 2, 28⟩ ⟨2026, 3, 16⟩ = true ∧
    accidentReportTimely ⟨2026, 2, 28⟩ ⟨2026, 3, 17⟩ = false := by decide +kernel

/-- Infractions sanctioned by DL 232/1990 art. 11. -/
inductive Inf232
  | art2n1          -- n.º 1: infraction to art. 2 n.º 1
  | art9n1or4       -- n.º 2: violation of art. 9 n.º 1 (maintenance) or n.º 4 (accident report)
  | art7n4orArt8    -- n.º 3: art. 7 n.º 4, or wrong / incomplete / refused data under art. 8
  deriving DecidableEq, Repr

/-- Source: DL 232/1990 [corpo] art. 11 n.º 1 a 3 (vigor 1900-01-01). Coima frames in escudos:
2 000 000$ to 6 000 000$; 1 500 000$ to 5 000 000$; 1 000 000$ to 4 000 000$. -/
def frame232 : Inf232 → Frame
  | .art2n1 => ⟨2000000, 6000000⟩
  | .art9n1or4 => ⟨1500000, 5000000⟩
  | .art7n4orArt8 => ⟨1000000, 4000000⟩

/-- Source: DL 232/1990 [corpo] art. 11 n.º 4 (vigor 1900-01-01). «A negligência é punível»; the
attempt is not mentioned, so it has no frame. -/
def frame232For (i : Inf232) : Conduta → Option Frame
  | .tentativa => none
  | c => some (frameByConduct (frame232 i) c)

/-- Source: DL 232/1990 [corpo] art. 11 n.º 4 (vigor 1900-01-01). The coima is within the frame of
the infraction and of the form of conduct. -/
def coima232Lawful (i : Inf232) (c : Conduta) (amount : Int) : Bool :=
  (frame232For i c).any fun f => decide (f.lo ≤ amount) && decide (amount ≤ f.hi)

/-- Negligence does not reach the intentional maximum: 3 000 000$ is the most under n.º 1. -/
example : coima232Lawful .art2n1 .dolo 6000000 = true ∧
    coima232Lawful .art2n1 .negligencia 6000000 = false ∧
    coima232Lawful .art2n1 .negligencia 3000000 = true ∧
    [Inf232.art9n1or4, .art7n4orArt8].map (frame232For · .negligencia) =
      [some ⟨1500000, 2500000⟩, some ⟨1000000, 2000000⟩] := by decide

/-- The coima frame for the accident report on the day `hoje`: none until the last day has passed,
and none if the report was sent by then (art. 9 n.º 4 and art. 11 n.º 2). -/
def lateReportFrame (c : Conduta) (accident : Date) (report : Option Date) (hoje : Date) :
    Option Frame :=
  if emFalta (accidentReportDeadline accident) hoje report then frame232For .art9n1or4 c else none

/-- A report of 16 March 2026 is in time; one never sent is missing from the 17th on. -/
example : lateReportFrame .dolo ⟨2026, 2, 28⟩ (some ⟨2026, 3, 16⟩) ⟨2026, 4, 1⟩ = none ∧
    lateReportFrame .dolo ⟨2026, 2, 28⟩ none ⟨2026, 3, 16⟩ = none ∧
    lateReportFrame .dolo ⟨2026, 2, 28⟩ none ⟨2026, 3, 17⟩ = some ⟨1500000, 5000000⟩ := by
  decide +kernel

/-- The three frames are strictly ordered in gravity: both bounds fall from n.º 1 to n.º 3, and the frames overlap. -/
theorem frames232_ordered :
    (frame232 .art7n4orArt8).lo < (frame232 .art9n1or4).lo ∧ (frame232 .art9n1or4).lo < (frame232 .art2n1).lo ∧
    (frame232 .art7n4orArt8).hi < (frame232 .art9n1or4).hi ∧ (frame232 .art9n1or4).hi < (frame232 .art2n1).hi ∧
    (frame232 .art2n1).lo ≤ (frame232 .art7n4orArt8).hi := by decide

/-- Beneficiaries of coima proceeds under DL 232/1990 art. 12 n.º 2. -/
inductive Benef232 | estado | dge | delegacoes
  deriving DecidableEq, Repr

/-- Source: DL 232/1990 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Distribution of the proceeds in percent: 60 % State,
20 % DGE, 20 % regional delegations of the Ministério da Indústria e Energia. -/
def pct232 : Benef232 → Nat
  | .estado => 60 | .dge => 20 | .delegacoes => 20

/-- The distribution exhausts the proceeds. -/
theorem pct232_total : pct232 .estado + pct232 .dge + pct232 .delegacoes = 100 := by decide

/-! ## DL 116/1997 -/

/-- Source: DL 116/1997 [decreto] art. 13 (vigor 1900-01-01). Publication 1997-05-12 (DR n.º 109/1997). -/
def pub116 : Date := ⟨1997, 5, 12⟩

/-- Source: DL 116/1997 [decreto] art. 13 (vigor 1900-01-01). "entra em vigor 90 dias após a sua publicação". -/
def entry116 : Date := Date.addDays pub116 90

theorem entry116_eq : entry116 = ⟨1997, 8, 10⟩ := by decide +kernel

/-- A fishing vessel, for the definitions of art. 2. Lengths in cm. -/
structure Vessel where
  lengthCm : Nat
  /-- construction or transformation contract altering the main dimensions, if any -/
  contract : Option Date
  delivery : Option Date
  /-- date of keel laying / identifiable construction / start of assembly, if no contract -/
  start : Option Date
  keelLaid : Bool
  identifiableConstruction : Bool
  assembledKg : Nat
  totalStructureKg : Nat
  deriving Repr

/-- Source: DL 116/1997 [decreto] art. 2 c) iii) (vigor 2020-12-08). An assembly operation started
with at least 50 t of the planned structural material, or 1 % of it when that is less. -/
def assemblyThreshold (assembledKg totalKg : Nat) : Bool :=
  decide (0 < assembledKg) && decide (100 * assembledKg ≥ min 5000000 totalKg)

theorem assembly_threshold_iff (a t : Nat) :
    assemblyThreshold a t = true ↔ 0 < a ∧ (a ≥ 50000 ∨ 100 * a ≥ t) := by
  unfold assemblyThreshold; simp only [Bool.and_eq_true, decide_eq_true_eq]; omega

/-- Source: DL 116/1997 [decreto] art. 2 c) iii) (vigor 2020-12-08). Building started without a contract. -/
def startedNoContract (v : Vessel) : Bool :=
  v.keelLaid || v.identifiableConstruction || assemblyThreshold v.assembledKg v.totalStructureKg

/-- With nothing assembled no operation has started, even if nothing is planned. -/
example : startedNoContract ⟨2000, none, none, none, false, false, 0, 0⟩ = false := by decide

/-- Reading of art. 2 c) i) and iii): literally (no reference date) or with the portaria date implied. -/
inductive Art2Reading | literal | dated
  deriving DecidableEq, Repr

/-- Source: DL 116/1997 [decreto] art. 2 c) (vigor 2020-12-08). "Navio de pesca novo": length ≥ 15 m and i) a
contract (literal: any date; dated: on/after the portaria date), or ii) a contract before the portaria date with
delivery at least three years after it, or iii) without contract, building started (dated: on/after that date).
The portaria date (art. 9) is a parameter. -/
def isNew116 (r : Art2Reading) (portaria : Date) (v : Vessel) : Bool :=
  decide (v.lengthCm ≥ 1500) &&
  match v.contract with
  | some c =>
      (match r with | .literal => true | .dated => decide (portaria ≤ c)) ||
      (decide (c < portaria) &&
        match v.delivery with
        | some d => decide (addMonths portaria 36 ≤ d)
        | none => false)
  | none =>
      startedNoContract v &&
      (match r with
       | .literal => true
       | .dated => match v.start with | some s => decide (portaria ≤ s) | none => false)

/-- Source: DL 116/1997 [decreto] art. 2 d) (vigor 2020-12-08). "Navio de pesca existente": length ≥ 18 m and not
new. -/
def isExisting116 (r : Art2Reading) (portaria : Date) (v : Vessel) : Bool :=
  decide (v.lengthCm ≥ 1800) && !isNew116 r portaria v

/-- Source: DL 116/1997 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Scope: a) vessels under 15 m (with adaptations),
b) new vessels ≥ 15 m, c) existing vessels ≥ 18 m. -/
def inScope116 (lengthCm : Nat) (isNew isExisting : Bool) : Bool :=
  decide (lengthCm < 1500) || (isNew && decide (lengthCm ≥ 1500)) || (isExisting && decide (lengthCm ≥ 1800))

/-- A vessel between 15 m and 18 m that is not new is outside the scope (by definition 2 d), it is not "existing"). -/
theorem scope_gap_15_18 (r : Art2Reading) (p : Date) (v : Vessel)
    (h1 : 1500 ≤ v.lengthCm) (h2 : v.lengthCm < 1800) (hn : isNew116 r p v = false) :
    inScope116 v.lengthCm (isNew116 r p v) (isExisting116 r p v) = false := by
  unfold inScope116 isExisting116
  rw [hn]
  have a : decide (v.lengthCm < 1500) = false := by simp; omega
  have b : decide (v.lengthCm ≥ 1800) = false := by simp; omega
  simp [a, b]

/-- Finding 1: under the literal reading, a vessel is "existing" only if it had no contract and was never started. -/
theorem literal_existing_only_unstarted (p : Date) (v : Vessel)
    (h : isExisting116 .literal p v = true) : v.contract = none ∧ startedNoContract v = false := by
  unfold isExisting116 isNew116 at h
  have hl : v.lengthCm ≥ 1500 := by
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h; omega
  cases hc : v.contract with
  | some c => simp [hc, hl] at h
  | none =>
    refine ⟨rfl, ?_⟩
    cases hs : startedNoContract v <;> simp_all

/-- Finding 1: the two readings differ on every 18 m+ vessel contracted before the portaria date and delivered less
than three years after it: literally new, existing when the date is implied. -/
theorem art2_readings_differ (p c d : Date) (h1 : c.key < p.key) (h2 : d.key < (addMonths p 36).key)
    (v : Vessel) (hl : v.lengthCm = 2000) (hc : v.contract = some c) (hd : v.delivery = some d) :
    isExisting116 .literal p v = false ∧ isExisting116 .dated p v = true := by
  have n1 : ¬ (p ≤ c) := fun h => by have hh : p.key ≤ c.key := h; omega
  have n2 : ¬ (addMonths p 36 ≤ d) := fun h => by
    have hh : (addMonths p 36).key ≤ d.key := h
    omega
  have n3 : (c < p) := (h1 : c.key < p.key)
  unfold isExisting116 isNew116
  simp [hl, hc, hd, n1, n2, n3]

/-- Source: DL 116/1997 [decreto] art. 9 n.º 2 e 3 (vigor 2020-12-08). Entry into force of the accommodation annex
(added by DL 101-F/2020, in force 2020-12-08). -/
def annexDate : Date := ⟨2020, 12, 8⟩

/-- A decked vessel for art. 9 n.º 3. -/
structure DeckVessel where
  hasDeck : Bool
  /-- construction or major transformation contract, if any -/
  contract : Option Date
  delivery : Option Date
  /-- date of keel laying / identifiable construction / assembly start (absent a contract) -/
  start : Option Date
  /-- keel laid, identifiable construction, or assembly ≥ min(50 t, 1 %) (see `assemblyThreshold`) -/
  startQualifies : Bool
  deriving Repr

/-- Reading of «o presente diploma» in art. 9 n.º 3 b) and c): DL 116/97 itself, or the annex date throughout. -/
inductive Art9Reading | literal | uniformAnnexDate
  deriving DecidableEq, Repr

/-- Reference date of art. 9 n.º 3 b) and c) under each reading. -/
def refBC : Art9Reading → Date
  | .literal => entry116
  | .uniformAnnexDate => annexDate

/-- Source: DL 116/1997 [decreto] art. 9 n.º 2 e 3 (vigor 2020-12-08). New decked vessel for the annex: a) contract on
or after the annex date; b) contract before the diploma date and delivery three years or more after it; c) without
contract, building started on or after the diploma date. Applies whatever the length. -/
def isNewArt9 (r : Art9Reading) (v : DeckVessel) : Bool :=
  v.hasDeck &&
  match v.contract with
  | some c =>
      decide (annexDate ≤ c) ||
      (decide (c < refBC r) &&
        match v.delivery with
        | some d => decide (addMonths (refBC r) 36 ≤ d)
        | none => false)
  | none =>
      v.startQualifies && match v.start with | some s => decide (refBC r ≤ s) | none => false

/-- Finding 2: literally, a vessel contracted between 1997-08-10 and 2020-12-07 is never new for the annex. -/
theorem art9_contract_window_never_new (v : DeckVessel) (c : Date) (hc : v.contract = some c)
    (h1 : (⟨1997, 8, 10⟩ : Date).key ≤ c.key) (h2 : c.key < annexDate.key) :
    isNewArt9 .literal v = false := by
  have e : refBC .literal = ⟨1997, 8, 10⟩ := entry116_eq
  have n1 : ¬ (annexDate ≤ c) := fun h => by have hh : annexDate.key ≤ c.key := h; omega
  have n2 : ¬ (c < (⟨1997, 8, 10⟩ : Date)) := fun h => by have hh : c.key < (⟨1997, 8, 10⟩ : Date).key := h; omega
  unfold isNewArt9
  rw [e]
  simp [hc, n1, n2]

/-- Finding 2: same decade, opposite outcomes: contracted in 2005 → not new; keel laid in 2005 without contract →
new. Under the uniform reading neither is new. -/
theorem art9_literal_asymmetry :
    let contracted : DeckVessel := ⟨true, some ⟨2005, 1, 1⟩, some ⟨2009, 1, 1⟩, none, false⟩
    let keelOnly : DeckVessel := ⟨true, none, none, some ⟨2005, 1, 1⟩, true⟩
    isNewArt9 .literal contracted = false ∧ isNewArt9 .literal keelOnly = true ∧
    isNewArt9 .uniformAnnexDate contracted = false ∧ isNewArt9 .uniformAnnexDate keelOnly = false := by
  decide +kernel

/-! ## DL 146/2002 -/

/-- Source: DL 146/2002 [decreto] art. 8 n.º 3 (vigor 2012-10-16). Vaccination with live attenuated vaccine at date
`v` falls "no decurso dos últimos 12 meses" before date `t`. -/
def vaccinatedWithin12m (v t : Date) : Bool :=
  decide (mesesAntes t 12 ≤ v) && decide (v ≤ t)

/-- A vaccination exactly 12 months earlier is still within them; one a day older is not. -/
example : vaccinatedWithin12m ⟨2025, 3, 10⟩ ⟨2026, 3, 10⟩ = true ∧
    vaccinatedWithin12m ⟨2025, 3, 9⟩ ⟨2026, 3, 10⟩ = false := by decide

/-- Source: DL 146/2002 [decreto] art. 8 n.º 2 e 3 (vigor 2012-10-16). Zone delimitation is lawful when the
protection zone has a radius of at least 100 km around every infected holding and the surveillance zone extends at
least 50 km beyond it with no live attenuated vaccination in the last 12 months. -/
def zonesLawful (protectionRadiusKm surveillanceWidthKm : Nat) (lastLiveVaccination : Option Date) (t : Date) : Bool :=
  decide (protectionRadiusKm ≥ 100) && decide (surveillanceWidthKm ≥ 50) &&
  match lastLiveVaccination with
  | some v => !vaccinatedWithin12m v t
  | none => true

/-- A delimitation of 10 March 2026 is not lawful after a vaccination of 10 March 2025. -/
example : zonesLawful 100 50 (some ⟨2025, 3, 10⟩) ⟨2026, 3, 10⟩ = false := by decide

/-- The restricted area reaches at least 150 km from every infected holding. -/
theorem zones_reach_150 (r w : Nat) (lv : Option Date) (t : Date) (h : zonesLawful r w lv t = true) :
    r + w ≥ 150 := by
  unfold zonesLawful at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Kind of offender. -/
inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 146/2002 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Coima frame in cents for breach
of arts. 3, 4, 5, 6 and 9: 25 € to 3 740,98 € (natural persons) or 44 891,81 € (legal persons). -/
def frame146 : Person → Frame
  | .singular => ⟨2500, 374098⟩
  | .colectiva => ⟨2500, 4489181⟩

/-- Source: DL 146/2002 [decreto] art. 15 n.º 2 (vigor 1900-01-01). «A negligência e a tentativa
serão sempre punidas», each with the frame of its form of conduct. -/
def frame146For (p : Person) (c : Conduta) : Frame := frameByConduct (frame146 p) c

/-- Half of 44 891,81 € is 22 445,905 €: in whole cents, up to 22 445,90 €. -/
example : frame146For .singular .negligencia = ⟨2500, 187049⟩ ∧
    frame146For .colectiva .negligencia = ⟨2500, 2244590⟩ ∧
    frame146For .singular .tentativa = ⟨1250, 187049⟩ ∧
    frame146For .colectiva .tentativa = ⟨1250, 2244590⟩ := by decide

/-- Accessory sanctions of DL 146/2002 art. 16. -/
inductive Acc146 | perdaAnimais | interdicao
  deriving DecidableEq, Repr

/-- Source: DL 146/2002 [decreto] art. 16 n.º 1 e 2 (vigor 2012-10-16). Accessory sanction applied together with the
coima (never alone); the interdiction b) lasts at most two years from the final conviction; a) has no duration. -/
def acc146Lawful (s : Acc146) (withCoima : Bool) (finalDecision endDate : Option Date) : Bool :=
  withCoima &&
  match s, finalDecision, endDate with
  | .perdaAnimais, _, _ => true
  | .interdicao, some f, some e => decide (e ≤ addMonths f 24)
  | .interdicao, _, _ => false

/-- Source: DL 146/2002 [decreto] art. 17 n.º 3 (vigor 2012-10-16). The auto de notícia is sent to
the DGAV regional unit within 10 days, counted as consecutive days. -/
def autoRemittedOnTime (auto sent : Date) : Bool :=
  decide (auto ≤ sent) && decide (sent ≤ fimDoPrazo auto 10)

/-- Day 10 after 5 March 2026 is Sunday the 15th, so Monday the 16th is in time. -/
example : autoRemittedOnTime ⟨2026, 3, 5⟩ ⟨2026, 3, 16⟩ = true ∧
    autoRemittedOnTime ⟨2026, 3, 5⟩ ⟨2026, 3, 17⟩ = false := by decide +kernel

/-- Beneficiaries under DL 146/2002 art. 18. -/
inductive Benef146 | dgv | autuante | instrutora | estado
  deriving DecidableEq, Repr

/-- Source: DL 146/2002 [decreto] art. 18 (vigor 1900-01-01). Distribution of coimas of art. 15 in percent:
10 % DGV, 10 % entity that issued the auto, 20 % entity that instructed, 60 % State. -/
def pct146 : Benef146 → Nat
  | .dgv => 10 | .autuante => 10 | .instrutora => 20 | .estado => 60

theorem pct146_total : pct146 .dgv + pct146 .autuante + pct146 .instrutora + pct146 .estado = 100 := by decide

/-! ## DL 367/2007 -/

/-- Source: DL 367/2007 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Revenue loss from employment-stimulus measures:
financed 50 % by State transfers (exact, units of 10⁻⁵ cent). Other favourable-rate losses (n.º 3) are State
financed in an amount not fixed by the article. -/
def stateShareEmployment (loss : Cents) : Int := scaled loss 50000

/-- Source: DL 367/2007 [corpo] art. 16 n.º 2 (vigor 1900-01-01). FEFSS reserves must cover pensions for at least
two years; `annualPensions` is a parameter. -/
def reserveSufficient (reserves annualPensions : Cents) : Bool := reserves ≥ 2 * annualPensions

/-- Source: DL 367/2007 [corpo] art. 19 (vigor 1900-01-01).
Source: DL 367/2007 [corpo] art. 4 n.º 2 (vigor 1900-01-01). National counterpart of QCA III as
(State Budget, previdencial system): half each, but all on the Budget for the European Social Fund
(`fse`). Exact units of 10⁻⁵ cent. -/
def qca3Split (fse : Bool) (expense : Cents) : Int × Int :=
  if fse then (scaled expense 100000, 0) else (scaled expense 50000, scaled expense 50000)

theorem qca3_split_exhaustive (fse : Bool) (x : Cents) :
    (qca3Split fse x).1 + (qca3Split fse x).2 = scaled x 100000 := by
  cases fse <;> simp only [qca3Split, scaled, Bool.false_eq_true, if_true, if_false] <;> omega

/-- The counterpart of the European Social Fund takes nothing from the previdencial system. -/
example : qca3Split true 1000 = (100000000, 0) ∧ qca3Split false 1000 = (50000000, 50000000) := by
  decide

/-! ## DL 37/2009 -/

/-- Registration as operador/receptor must be requested 15 working days before the start of
activity, counted back from it; `isWorkday` is supplied by the caller.

Source: DL 37/2009 [decreto] art. 6 n.º 7 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def registrationTimely (isWorkday : Nat → Bool) (requestDay startDay : Nat) : Bool :=
  Law.Prazos.addC isWorkday (requestDay - 1) 15 < startDay

/-- For a start on Friday 20 March 2026, Sunday the 1st is too late and Friday 27 February is in
time. -/
example :
    let requested := fun day : Date =>
      registrationTimely Law.Prazos.pt.biz day.toDays (Date.toDays ⟨2026, 3, 20⟩)
    requested ⟨2026, 3, 1⟩ = false ∧ requested ⟨2026, 2, 27⟩ = true := by decide +kernel

/-- With every day a working day, the notice is exactly 15 days. -/
theorem registration_all_workdays (r s : Nat) (hr : 1 ≤ r) :
    registrationTimely (fun _ => true) r s = true ↔ r + 15 ≤ s := by
  unfold registrationTimely
  rw [Law.Prazos.addC_all, decide_eq_true_eq]
  omega

/-- Source: DL 37/2009 [decreto] art. 6 n.º 6, 8 e 9 (vigor 1900-01-01). An operator receiving goods
from another Member State: registered, keeps record and documents, informs of arrivals, unloads at
authorised and hygienic places, with the owners' authorisation when the place is not its own. -/
def operatorCompliant (registered keepsRecord informsArrival keepsDocs ownUnloading
    hasAuthorization sitesAuthorised sitesHygienic : Bool) : Bool :=
  registered && keepsRecord && informsArrival && keepsDocs && (ownUnloading || hasAuthorization) &&
    sitesAuthorised && sitesHygienic

/-- An unloading place without authorisation or without hygiene conditions breaks n.º 8. -/
example : operatorCompliant true true true true true false false true = false ∧
    operatorCompliant true true true true true false true false = false ∧
    operatorCompliant true true true true true false true true = true := by decide

/-- Retained items of DL 37/2009 art. 6. -/
inductive Kept37 | certificados | registoFornecimentos | avisosPrevios
  deriving DecidableEq, Repr

/-- Source: DL 37/2009 [decreto] art. 6 n.º 6 d), 11 e 12 (vigor 1900-01-01). Conservar até: last
day of the minimum period. Six months for certificates, documents and sent notices (the operator);
two years for the supply record and for the notices held by the authority. -/
def keepUntil37 (k : Kept37) (d : Date) : Date :=
  match k with
  | .certificados => addMonths d 6
  | .registoFornecimentos => addMonths d 24
  | .avisosPrevios => addMonths d 24

/-- Source: DL 37/2009 [decreto] art. 6 n.º 6 d), 11 e 12 (vigor 1900-01-01). The item may be
discarded only after the last day on which it must be kept. -/
def mayDiscard37 (k : Kept37) (d hoje : Date) : Bool := decide (keepUntil37 k d < hoje)

/-- A certificate of 10 January 2026 is still kept on 10 July; one of 31 August 2025, until the last
day of February. -/
example : keepUntil37 .certificados ⟨2026, 1, 10⟩ = ⟨2026, 7, 10⟩ ∧
    mayDiscard37 .certificados ⟨2026, 1, 10⟩ ⟨2026, 7, 10⟩ = false ∧
    mayDiscard37 .certificados ⟨2026, 1, 10⟩ ⟨2026, 7, 11⟩ = true ∧
    keepUntil37 .certificados ⟨2025, 8, 31⟩ = ⟨2026, 2, 28⟩ := by decide

/-- Accessory sanctions of DL 37/2009 art. 14 n.º 1. -/
inductive Acc37 | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: DL 37/2009 [decreto] art. 14 n.º 1 e 2 (vigor 1900-01-01). Applied with the coima; b) to f) last at most
two years from the res judicata of the conviction; a) (seizure) has no duration. -/
def acc37Lawful (s : Acc37) (withCoima : Bool) (resJudicata endDate : Option Date) : Bool :=
  withCoima &&
  match s, resJudicata, endDate with
  | .a, _, _ => true
  | _, some f, some e => decide (e ≤ addMonths f 24)
  | _, _, _ => false

/-! ## DL 256/2009 -/

/-- Source: DL 256/2009 [corpo] art. 14-A n.º 3 (vigor 2013-03-18). Certification (express or tacit)
communicated to the vocational-training service within 10 days, counted as working days. -/
def certificationCommunicatedOnTime (cert comm : Date) : Bool :=
  decide (cert ≤ comm) && decide (comm ≤ fimDiasUteis cert 10)

/-- Ten working days after Thursday, 5 March 2026, end on the 19th. -/
example : certificationCommunicatedOnTime ⟨2026, 3, 5⟩ ⟨2026, 3, 16⟩ = true ∧
    certificationCommunicatedOnTime ⟨2026, 3, 5⟩ ⟨2026, 3, 19⟩ = true ∧
    certificationCommunicatedOnTime ⟨2026, 3, 5⟩ ⟨2026, 3, 20⟩ = false := by decide +kernel

/-- Source: DL 256/2009 [corpo] art. 14-A n.º 6 b) (vigor 2013-03-18). Trainees who passed
communicated within 30 days of the end of the course. -/
def traineesCommunicatedOnTime (courseEnd comm : Date) : Bool :=
  decide (courseEnd ≤ comm) && decide (comm ≤ fimDoPrazo courseEnd 30)

/-- Day 30 after 6 February 2026 is Sunday, 8 March, so Monday the 9th is in time. -/
example : traineesCommunicatedOnTime ⟨2026, 2, 6⟩ ⟨2026, 3, 9⟩ = true ∧
    traineesCommunicatedOnTime ⟨2026, 2, 6⟩ ⟨2026, 3, 10⟩ = false := by decide +kernel

/-- Source: DL 256/2009 [corpo] art. 14-A n.º 6 a) (vigor 2013-03-18). Records of courses kept for
five years. -/
def recordsKeptUntil (courseDate : Date) : Date := addMonths courseDate 60

/-- Source: DL 256/2009 [corpo] art. 14-A n.º 5, 7 e 8 (vigor 2013-03-18). A course counts as regulated training
only if the entity is certified and the course was communicated in advance (n.º 5); n.º 7 extends n.º 5-6 to EEA
entities acting occasionally, whose own certification status is not addressed (`certified` input). -/
def regulatedTraining (certified communicatedBefore : Bool) : Bool := certified && communicatedBefore

/-! ## DL 129/2012 -/

/-- Gaming zones listed in DL 129/2012 art. 13 n.º 4. -/
inductive Zone
  | estoril | espinho | povoa | figueira | algarve | funchal | portoSanto | acores | troia | vidago
  deriving DecidableEq, Repr

/-- Source: DL 129/2012 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Weight per casino, in tenths: Estoril 9,
Espinho and Póvoa 4, Figueira da Foz 1,8, the others 0,6. -/
def casinoWeight : Zone → Nat
  | .estoril => 90 | .espinho => 40 | .povoa => 40 | .figueira => 18
  | .algarve => 6 | .funchal => 6 | .portoSanto => 6 | .acores => 6 | .troia => 6 | .vidago => 6

/-- Source: DL 129/2012 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Weight per machine room: 50 % of the casino
weight. -/
def roomWeight (z : Zone) : Nat := casinoWeight z / 2

/-- The halving is exact for every zone. -/
theorem roomWeight_exact : ∀ z : Zone, 2 * roomWeight z = casinoWeight z := by
  intro z; cases z <;> decide

/-- A concessionaire's establishments. -/
structure Holding where
  zone : Zone
  casinos : Nat
  rooms : Nat

/-- Source: DL 129/2012 [corpo] art. 13 n.º 4 e 5 (vigor 1900-01-01). Weight of a concessionaire. -/
def holdingWeight (h : Holding) : Nat := h.casinos * casinoWeight h.zone + h.rooms * roomWeight h.zone

/-- Source: DL 129/2012 [corpo] art. 13 n.º 2 e 4 (vigor 1900-01-01). Concessionaires' total = expense × annual
factor (despacho, a parameter in milli-percent); each pays in proportion to its weight. Returns the exact pair
(numerator, denominator) since the statute fixes no rounding. -/
def contribution (expense : Cents) (factor : Rate) (all : List Holding) (h : Holding) : Int × Nat :=
  (scaled expense factor * holdingWeight h, 100000 * (all.map holdingWeight).sum)

/-- Source: DL 129/2012 [corpo] art. 13 n.º 7 (vigor 1900-01-01). Payment to Turismo de Portugal
«até ao dia 10 de cada mês»: `y` and `m` name the month whose tenth day closes the payment. -/
def paidOnTime (y m : Nat) (paid : Date) : Bool := decide (paid ≤ passaFim ⟨y, m, 10⟩)

/-- 10 May 2026 is a Sunday and 10 June a holiday: the next day is in time. -/
example : paidOnTime 2026 5 ⟨2026, 5, 11⟩ = true ∧ paidOnTime 2026 5 ⟨2026, 5, 12⟩ = false ∧
    paidOnTime 2026 6 ⟨2026, 6, 11⟩ = true ∧ paidOnTime 2026 6 ⟨2026, 6, 12⟩ = false := by
  decide +kernel

/-- Source: DL 129/2012 [corpo] art. 13 n.º 8 (vigor 1900-01-01). Annual transfer to ASAE: the
amount needed, which cannot exceed 50 % of the SRIJ running costs, so the lesser of the two. -/
def asaeTransferLawful (t needed srijCosts : Cents) : Bool :=
  decide (t = min needed (srijCosts / 2))

/-- A lawful transfer is within both the need and half of the costs. -/
theorem asaeTransfer_bounds (t needed srijCosts : Cents)
    (h : asaeTransferLawful t needed srijCosts = true) : t ≤ needed ∧ 2 * t ≤ srijCosts := by
  simp only [asaeTransferLawful, decide_eq_true_eq] at h
  simp only [Cents] at *
  omega

/-- 100 000 € are needed out of costs of 1 000 000 €: transferring nothing is not lawful. When
600 000 € are needed, the cap of 500 000 € is due. -/
example : asaeTransferLawful 0 10000000 100000000 = false ∧
    asaeTransferLawful 10000000 10000000 100000000 = true ∧
    asaeTransferLawful 50000000 60000000 100000000 = true := by decide

/-- Source: DL 129/2012 [corpo] art. 13 n.º 6 (vigor 1900-01-01). Porto Santo, and the Açores concession for the Faial
machine room, start paying one year before exploitation begins; for the others the article fixes no start
(`none`). -/
def obligationStart (z : Zone) (faialRoom : Bool) (exploitationStart : Date) : Option Date :=
  if z = .portoSanto ∨ (z = .acores ∧ faialRoom) then
    some (mesesAntes exploitationStart 12)
  else none

/-- One year before 29 February 2028 is the last day of February 2027. -/
example : obligationStart .portoSanto false ⟨2028, 2, 29⟩ = some ⟨2027, 2, 28⟩ := by decide

/-- Levels of intermediate directors of Turismo de Portugal. -/
inductive Level | dc1 | dc2 | dc3 | d1 | d2 | d3 | d4 | d5
  deriving DecidableEq, Repr

/-- Source: DL 129/2012 [corpo] art. 17 n.º 3 e 4 (vigor 1900-01-01). Base pay (and representation expenses) as a
percentage of the vogal of the conselho diretivo, in milli-percent: 76, 73, 68, 66, 63, 57, 51, 35 %. -/
def levelPct : Level → Rate
  | .dc1 => 76000 | .dc2 => 73000 | .dc3 => 68000 | .d1 => 66000
  | .d2 => 63000 | .d3 => 57000 | .d4 => 51000 | .d5 => 35000

/-- Source: DL 129/2012 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Base pay in units of 10⁻⁵ cent. -/
def basePay (vogalPay : Cents) (l : Level) : Int := scaled vogalPay (levelPct l)

/-- Source: DL 129/2012 [corpo] art. 17 n.º 5 (vigor 1900-01-01). Directors of hotel and tourism schools are placed at
Diretor nível iv or v (the "alíneas g) e h)" are those of n.º 3). -/
def schoolDirectorLevelOk (l : Level) : Bool := l = .d4 || l = .d5

/-- Source: DL 129/2012 [corpo] art. 17 n.º 3 e 4 (vigor 1900-01-01). The levels listed by alíneas
in each número: eight in n.º 3, from a) to h), and none in n.º 4. -/
def alineas17 : Nat → List Level
  | 3 => [.dc1, .dc2, .dc3, .d1, .d2, .d3, .d4, .d5]
  | _ => []

/-- **Finding 4.** The «número anterior» of n.º 5 is n.º 4, which has no alíneas g) and h); those of
n.º 3 are the two levels that the module accepts. -/
theorem remissao_17n5_sem_destino :
    (alineas17 (5 - 1)).drop 6 = [] ∧ (alineas17 3).drop 6 = [.d4, .d5] ∧
    ((alineas17 3).drop 6).all schoolDirectorLevelOk = true := by decide

/-- The scale is strictly decreasing from level dc1 to d5; the last step (16 points) is the largest. -/
theorem levelPct_decreasing :
    [Level.dc1, .dc2, .dc3, .d1, .d2, .d3, .d4, .d5].map levelPct = [76000, 73000, 68000, 66000, 63000, 57000, 51000, 35000] ∧
    levelPct .d4 - levelPct .d5 = 16000 := by decide

/-! ## DL 93/2017 -/

/-- Source: DL 93/2017 [corpo] art. 5 n.º 2 a) (vigor 1900-01-01). The signed notification stays
available for two years. -/
def notificationAvailable (sent now : Date) : Bool :=
  decide (sent ≤ now) && decide (now ≤ addMonths sent 24)

/-- Source: DL 93/2017 [corpo] art. 5 n.º 2 c) (vigor 1900-01-01). Activity record kept 15 years. -/
def logAvailable (sent now : Date) : Bool :=
  decide (sent ≤ now) && decide (now ≤ addMonths sent 180)

/-- Source: DL 93/2017 [corpo] art. 6 n.º 1 (vigor 1900-01-01). An adhesion cannot opt out of any
notification sent by an entidade aderente. -/
def adhesionAllowed (excludesSome : Bool) : Bool := !excludesSome

/-- Source: DL 93/2017 [corpo] art. 6 n.º 3 (vigor 1900-01-01). For 10 days after adhesion, notifications already
dispatched (e.g. by post) may still be received. -/
def postalStillReceivable (adhesionDay day : Nat) : Bool := adhesionDay ≤ day && day ≤ adhesionDay + 10

/-- Source: DL 93/2017 [corpo] art. 6 n.º 4 e 5 (vigor 1900-01-01). Change of e-mail or cancellation, possible at any
time, takes effect 24 hours later (hours). -/
def changeEffectiveAt (requestHour : Nat) : Nat := requestHour + 24

/-- Source: DL 93/2017 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Fixed entry into force: 2017-07-01. -/
def entry93 : Date := ⟨2017, 7, 1⟩

/-- Source: DL 93/2017 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Publication in DR n.º 147/2017 of 2017-08-01. -/
def pub93 : Date := ⟨2017, 8, 1⟩

/-- Source: DL 93/2017 [corpo] art. 21 n.º 2 (vigor 1900-01-01). The supporting system must be available by the end
of 2017. -/
def systemDeadline93 : Date := ⟨2017, 12, 31⟩

/-- Finding 3: the entry-into-force date precedes the publication by 31 days. -/
theorem entry_into_force_precedes_publication :
    entry93 < pub93 ∧ Date.toDays pub93 - Date.toDays entry93 = 31 ∧ pub93 < systemDeadline93 := by decide

end Law.Acts.Varios.P1846
