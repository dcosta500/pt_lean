import Law.Common
import Law.Coimas.Ambiente

/-!
# DL 150/2015 (Seveso III: prevention of major accidents with dangerous substances), batch 014

## Articles formalized ([decreto])
* art. 41 n.ºs 1–3: the classification of every listed infraction (muito grave / grave / leve,
  Lei 50/2006 classes, frames from `Law.Coimas.Ambiente`); n.º 5: publicity of the conviction
  for muito grave and grave infractions when the coima exceeds half of the abstract maximum.
* art. 45 n.ºs 1, 2, 4: which acts carry fees, and the TAU exemption for APA fees; n.º 3: the
  60-day period for the portaria.
* art. 50 n.ºs 1–5: transitional validity of documents of existing establishments, the one-year
  update period, the possible prohibition after an unfavourable APA decision, the 18-month period
  for the simplified internal emergency plan (PEIS).
* art. 51 n.ºs 1–2: duties of existing establishments that had not started operating.

## Modelling choices and readings
* Entry into force: art. 54 ("no dia seguinte ao da sua publicação"), publication 2015-08-05 (DR
  header shown by the DB) → 2015-08-06.  Periods in months/years end on the corresponding day
  (CC art. 279 c)); days counted from the day after (CC art. 279 b)).  Holidays and the
  Sunday rule of CC art. 279 e) are ignored (both computed ends are weekdays or Saturday).
* Art. 41 n.º 5 "montante máximo da coima abstratamente aplicável": reading T = the art. 22
  table maximum, reading M = the maximum after the Lei 50/2006 modifications (arts. 23, 26,
  23-B; `eff`).  `pub_readings_incomparable` shows neither reading includes the other.
  "Pode ser objeto de publicidade" is discretionary: we encode only eligibility.
* "Previamente" (art. 51) is read as "on or before" the start of operation.
* Art. 51 n.º 2 "no prazo de 18 meses … ou previamente à entrada em funcionamento": reading
  "whichever is earlier" vs "either suffices"; `art51_2_readings_differ_iff` gives the exact cases.
* Judgment of APA / IGAMAOT (unfavourable decision, "pode proibir", documents "não tiver sofrido
  alterações") are Bool inputs.

## Notes (not findings)
* Art. 41 n.º 3 f) cites "n.º 3 do artigo 49.º", but art. 49 has a single paragraph (transitional
  rule for pending procedures).  The other provisions cited in f) (art. 18) carry the duty, so the
  slip changes nothing.
* Art. 41 n.º 2 i) and k) both cite art. 21 n.º 5 (update before a substantial alteration);
  consistent (both grave).
* Art. 50 n.º 3 is sanctioned per document: comunicação and política → leve (n.º 3 b), d)),
  relatório de segurança, PEI and info for the PEE → grave (n.º 2 f), i), l)) (`art50_3_class`).
* Art. 51 n.º 1 c): a report on the year in which operation started (condition "tenha entrado em
  funcionamento até 1 de julho do ano") cannot be presented "previamente à entrada em
  funcionamento" (`art51c_after_start`); the audit duty is still timed by art. 20 n.º 1
  (30 April of the following year), so no rule is lost.
* Every art. 18 trigger for the safety report is sanctioned: 18 n.º 1 a) and 2 a) through 41 n.º 1 f)
  (works started in breach of art. 19 n.º 10 a)), the others through 41 n.º 2 e)–g) / 3 e)
  (`art18_covered`).
* No minimum coima of any frame (with any art. 23/26/23-B modification) is above half the maximum
  (`min_never_publishable`): publicity always requires a coima above the minimum.

## Findings
None.

## Left out
Art. 41 n.º 4 (tentativa / negligência: reference to Lei 50/2006), art. 45 n.º 5 (payment by DUC,
treasury unity: procedural), art. 44 (triaged, reference only).
-/

namespace Law.Acts.DL_150_2015.P014

open Law
open Law.Coimas.Ambiente (Grav Who Cul Mods eff t15 allMods mem_allMods)

/-! ## Art. 41: classification of infractions -/

/-- Source: DL 150/2015 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Muito grave infractions a)–i). -/
inductive MG
  | measures5_1 | apaConditions8_3 | worksNoOpinion8_4 | extraMeasures13 | srConditions19_2
  | worksBreach19_10a | noPEI22_51 | noInfoPEE24_51 | prohibition39
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Grave infractions a)–o). -/
inductive GR
  | proveMeasures5_2 | zones12_abd | notify14_1 | policy16_1 | srDraft18_1b | srUpdAccident18_2c_50_3
  | srUpdRequest18_2d | audit20_51 | peiUpd21_5_50_3 | peisDraft23_50_5_51_2 | peisUpd21_5
  | infoPEEUpd24_3a_50_3 | domino26_3 | exercises27_1 | accidentProc28_1
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Leve infractions a)–k). -/
inductive LV
  | zones12_c | notifyUpd14_2_50_3 | closure14_3 | policyRev16_4_50_3 | srUpdPeriodic18_2b
  | srSend18 | srNoNeedReason18_3 | planUpd3y21_4 | infoPEEUpd24_3b | exerciseNotice27_3
  | publicInfo30
  deriving DecidableEq, Repr

inductive Infr
  | mg (x : MG) | gr (x : GR) | lv (x : LV)
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 41 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Class of each
infraction in the sense of Lei 50/2006. -/
def cls : Infr → Grav
  | .mg _ => .mg
  | .gr _ => .grave
  | .lv _ => .leve

/-- Source: DL 150/2015 [decreto] art. 41 n.º 5 (vigor 1900-01-01). Conviction may be published
("pode") for n.ºs 1 and 2 infractions when the concrete coima `c` (cents) "ultrapasse metade do
montante máximo da coima abstratamente aplicável". Reading T: table maximum (art. 22 Lei 50/2006). -/
def publishableT (i : Infr) (w : Who) (cu : Cul) (c : Nat) : Bool :=
  cls i != .leve && decide ((t15 (cls i) w cu).hi < 2 * c)

/-- Source: DL 150/2015 [decreto] art. 41 n.º 5 (vigor 1900-01-01). Reading M: maximum after the
Lei 50/2006 modifications (`eff`, sixths of a cent). -/
def publishableM (i : Infr) (w : Who) (cu : Cul) (m : Mods) (c : Nat) : Bool :=
  cls i != .leve && decide ((eff (cls i) w cu m).hi < 12 * c)

/-- Leve infractions are never published, whatever the coima. -/
theorem leve_never_published (x : LV) (w : Who) (cu : Cul) (m : Mods) (c : Nat) :
    publishableT (.lv x) w cu c = false ∧ publishableM (.lv x) w cu m c = false := by
  simp [publishableT, publishableM, cls]

/-- In every frame, with every modification, the minimum is at most half the maximum: the minimum
coima is never publishable under either reading. -/
theorem min_never_publishable (g : Grav) (w : Who) (cu : Cul) (m : Mods) :
    2 * (t15 g w cu).lo ≤ (t15 g w cu).hi ∧ 2 * (eff g w cu m).lo ≤ (eff g w cu m).hi := by
  have hm := mem_allMods m
  cases g <;> cases w <;> cases cu <;>
    simp only [allMods, List.mem_cons, List.mem_nil_iff, or_false] at hm <;>
    rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide

/-- The two readings of n.º 5 are incomparable: with the art. 23 doubling a 2 600 000 € coima is
publishable under T only; with the art. 23-B halving a 2 000 000 € coima under M only. -/
theorem pub_readings_incomparable :
    publishableT (.mg .prohibition39) .col .dolo 260000000 = true ∧
    publishableM (.mg .prohibition39) .col .dolo ⟨true, false, false⟩ 260000000 = false ∧
    publishableT (.mg .prohibition39) .col .dolo 200000000 = false ∧
    publishableM (.mg .prohibition39) .col .dolo ⟨false, false, true⟩ 200000000 = true := by
  decide

/-! ## Coverage of the safety-report triggers (art. 18) -/

/-- Triggers of art. 18 (outside the batch, read from the DB). Source: DL 150/2015 [decreto] art. 18
n.º 1 a), b), n.º 2 a)–d) (vigor 1900-01-01): elaborate (new / other establishment), update before a
substantial alteration, every five years, after a major accident, at APA's request. -/
inductive SRTrigger | new1a | other1b | subst2a | periodic2b | accident2c | request2d
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 41 n.º 1 f), n.º 2 e), f), g), n.º 3 e) (vigor 1900-01-01).
The infraction that sanctions a failure on each art. 18 trigger (1 a) and 2 a) through the ban on
works of art. 19 n.º 10 a)). -/
def art18Sanction : SRTrigger → Infr
  | .new1a => .mg .worksBreach19_10a
  | .subst2a => .mg .worksBreach19_10a
  | .other1b => .gr .srDraft18_1b
  | .accident2c => .gr .srUpdAccident18_2c_50_3
  | .request2d => .gr .srUpdRequest18_2d
  | .periodic2b => .lv .srUpdPeriodic18_2b

/-- Every trigger is sanctioned; only the periodic review is leve, and the two triggers that come
before works are muito grave. -/
theorem art18_covered (t : SRTrigger) :
    (cls (art18Sanction t) = .leve ↔ t = .periodic2b) ∧
    (cls (art18Sanction t) = .mg ↔ (t = .new1a ∨ t = .subst2a)) := by
  cases t <;> decide

/-! ## Art. 50: existing establishments -/

/-- Source: DL 150/2015 [decreto] art. 54 (vigor 1900-01-01): "entra em vigor no dia seguinte ao da
sua publicação"; published 2015-08-05. -/
def inForce : Date := ⟨2015, 8, 6⟩

/-- Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01): month periods end on the
corresponding day, or on the last day of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Documents kept from DL 254/2007. -/
inductive Doc | comunicacao | politica | relatorio | pei | infoPEE
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 50 n.º 1, n.º 2 (vigor 1900-01-01). An old document stays
valid until replaced, only if its information is unchanged and integrates the new requirements. -/
def oldDocValid (unchanged integrates replaced : Bool) : Bool := unchanged && integrates && !replaced

/-- Source: DL 150/2015 [decreto] art. 50 n.º 3 (vigor 1900-01-01). Otherwise the operator updates
and presents it "no prazo de um ano após a sua entrada em vigor". -/
def art50_3_deadline : Date := addMonths inForce 12

def art50_3_ok (unchanged integrates : Bool) (submitted : Option Date) : Bool :=
  (unchanged && integrates) ||
    match submitted with
    | some d => decide (d ≤ art50_3_deadline)
    | none => false

/-- Source: DL 150/2015 [decreto] art. 41 n.º 2 f), i), l), n.º 3 b), d) (vigor 1900-01-01). The
infraction for a failed art. 50 n.º 3 update, per document. -/
def art50_3_infr : Doc → Infr
  | .comunicacao => .lv .notifyUpd14_2_50_3
  | .politica => .lv .policyRev16_4_50_3
  | .relatorio => .gr .srUpdAccident18_2c_50_3
  | .pei => .gr .peiUpd21_5_50_3
  | .infoPEE => .gr .infoPEEUpd24_3a_50_3

theorem art50_3_class (d : Doc) :
    cls (art50_3_infr d) = .grave ↔ (d = .relatorio ∨ d = .pei ∨ d = .infoPEE) := by
  cases d <;> decide

/-- Source: DL 150/2015 [decreto] art. 50 n.º 4 (vigor 1900-01-01). IGAMAOT "pode proibir" the
operation when the safety report presented under n.ºs 1–3 gets an unfavourable APA decision. -/
def art50_4_mayProhibit (srPresented apaUnfavourable : Bool) : Bool := srPresented && apaUnfavourable

/-- Source: DL 150/2015 [decreto] art. 50 n.º 5 (vigor 1900-01-01). Existing nível inferior: PEIS
"no prazo de 18 meses após a entrada em vigor". -/
def art50_5_deadline : Date := addMonths inForce 18

theorem art50_deadlines :
    art50_3_deadline = ⟨2016, 8, 6⟩ ∧ art50_5_deadline = ⟨2017, 2, 6⟩ := by decide

/-- An unchanged, conforming document needs no update; otherwise a submission on 2016-08-07 is late. -/
theorem art50_3_late : art50_3_ok true true none = true ∧
    art50_3_ok false true (some ⟨2016, 8, 6⟩) = true ∧
    art50_3_ok false true (some ⟨2016, 8, 7⟩) = false := by decide

/-! ## Art. 51: existing establishments not yet operating -/

/-- Source: DL 150/2015 [decreto] art. 51 n.º 1 c) (vigor 1900-01-01). The audit report is due for
year `y` only if operation started "até 1 de julho do ano civil a que se reporta a auditoria". -/
def auditDue (start : Date) (y : Nat) : Bool := decide (start ≤ ⟨y, 7, 1⟩)

/-- Source: DL 150/2015 [decreto] art. 51 n.º 1 a), b), c) (vigor 1900-01-01). Existing nível superior
not operating at entry into force: before operation, PEI and info for the PEE; the audit report
(for year `y`, if due) — `submitted` dates. -/
def art51_1_ok (start : Date) (pei info : Option Date) (y : Nat) (audit : Option Date) : Bool :=
  let before : Option Date → Bool := fun o => match o with
    | some d => decide (d ≤ start) | none => false
  before pei && before info && (!auditDue start y || before audit)

/-- Source: DL 150/2015 [decreto] art. 20 n.º 1 (vigor 1900-01-01): the audit report is "relativo ao
ano anterior", so a report on year `y` exists only from 1 January of `y + 1`. -/
def reportPossible (y : Nat) (d : Date) : Prop := (⟨y + 1, 1, 1⟩ : Date) ≤ d

/-- Note: when the audit is due, its report cannot precede the start of operation, so 51 n.º 1 c)
can never be met "previamente". -/
theorem art51c_after_start (start d : Date) (y : Nat)
    (hdue : auditDue start y = true) (hr : reportPossible y d) : start < d := by
  simp only [auditDue, decide_eq_true_eq] at hdue
  show start.key < d.key
  have h1 : start.key ≤ y * 10000 + 7 * 100 + 1 := hdue
  have h2 : (y + 1) * 10000 + 1 * 100 + 1 ≤ d.key := hr
  omega

/-- Source: DL 150/2015 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Existing nível inferior not yet
operating: PEIS "no prazo de 18 meses após a entrada em vigor … ou previamente à entrada em
funcionamento". Reading E: whichever comes first; reading A: either suffices. -/
def art51_2_okE (start d : Date) : Bool := decide (d ≤ art50_5_deadline) && decide (d ≤ start)
def art51_2_okA (start d : Date) : Bool := decide (d ≤ art50_5_deadline) || decide (d ≤ start)

/-- The readings differ for some submission date exactly when the start of operation is not the
18-month date itself. -/
theorem art51_2_readings_differ_iff (start : Date) :
    (∃ d, art51_2_okE start d ≠ art51_2_okA start d) ↔ start.key ≠ art50_5_deadline.key := by
  have hk : art50_5_deadline.key = 20170206 := by decide
  constructor
  · rintro ⟨d, hd⟩ heq
    apply hd
    simp only [art51_2_okE, art51_2_okA]
    have : (d ≤ art50_5_deadline) ↔ (d ≤ start) := by
      show d.key ≤ _ ↔ d.key ≤ _
      omega
    by_cases h : d ≤ start <;> simp_all
  · intro hne
    rw [hk] at hne
    rcases Nat.lt_or_gt_of_ne hne with h | h
    · refine ⟨art50_5_deadline, ?_⟩
      simp only [art51_2_okE, art51_2_okA]
      have h1 : ¬ (art50_5_deadline ≤ start) := by
        show ¬ (art50_5_deadline.key ≤ start.key); omega
      simp [h1]
      show art50_5_deadline.key ≤ art50_5_deadline.key; omega
    · refine ⟨start, ?_⟩
      simp only [art51_2_okE, art51_2_okA]
      have h1 : ¬ (start ≤ art50_5_deadline) := by
        show ¬ (start.key ≤ art50_5_deadline.key); omega
      simp [h1]
      show start.key ≤ start.key; omega

/-! ## Art. 45: fees -/

inductive Payee | apa | anpc | camara | pee
  deriving DecidableEq, Repr

/-- Source: DL 150/2015 [decreto] art. 45 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Acts of APA and
ANPC, of the câmaras municipais and the elaboration of PEEs carry fees; no fee is paid to APA when
the act is charged through the taxa ambiental única (licenciamento único ambiental). -/
def feeDue (p : Payee) (chargedByTAU : Bool) : Bool :=
  match p with
  | .apa => !chargedByTAU
  | _ => true

/-- The TAU exemption only relieves APA fees. -/
theorem tau_only_apa (p : Payee) : feeDue p true = false ↔ p = .apa := by
  cases p <;> decide

/-- Source: DL 150/2015 [decreto] art. 45 n.º 3 (vigor 1900-01-01). The portaria fixing the fees is
to be approved "no prazo de 60 dias após a entrada em vigor". -/
def art45_3_deadline : Date := inForce.addDays 60

theorem art45_3_deadline_val : art45_3_deadline = ⟨2015, 10, 5⟩ := by decide +kernel

end Law.Acts.DL_150_2015.P014
