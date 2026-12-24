import Law.Common

/-!
# DL 169/2001 (protection of cork oak and holm oak), batch 007

## Articles formalized
art. 1 q) (definition of povoamento: area, width, minimum density by mean perimeter), 1-A (small nuclei and narrow
linear structures of high ecological value), 3 (authorization regime for cutting: prior communication for desbaste
under a PGF, exemptions of n.º 3, authorizable cases of n.º 4, competence of n.º 5, n.º 6 outside povoamentos, area cap
of n.º 7, 25-year agricultural lock of n.º 8), 4 (25-year ban on land-use change after conversion), 5 (25-year
prohibitions after an illegal cut), 6 (signers, 45-day deadline and dossier of the declarations), 9 (filing, prior
marking of trees, 45/60-day decision deadline, tacit approval, counting from entry, 5-day forwarding), 11 (desbóia
floor of 70 cm), 12 (debarking height multiples, 70 cm upper perimeter, timing of height increases), 13 (nine-year
minimum and its exceptions, meças banned from 2030, year digit marking, 30-day tacit refusal), 14 (manifesto by 31
December of the extraction year), 15 (pruning: authorization, season 1 November-31 March, pau batido blackout, 30-day
tacit approval), 16 (prohibited soil mobilizations), 18 (15-day mutual information), 21 (coima frames, in escudos), 22
(accessory sanctions, aid ban of at most two years), 23 (reforestation within at most two years, execution in lieu),
24 (n.º 4 split of the coima proceeds; n.ºs 1-3 competences), 25 (competences in protected areas, 20-day ICNF opinion
that suspends the art. 9 n.º 3 deadlines and is favourable on silence).

Triaged: none.

## Modelling choices and readings
* Lengths are natural numbers in an explicit unit: areas in m² (0,50 ha = 5000 m², 20 ha = 200000 m²), widths in m,
  the mean perimeter of art. 1 q) in whole cm (the unit in which the bands are written), perimeters and heights of
  arts. 11-12 in mm, slopes in milli-percent (`Rate`, 25 % = 25000).
* Art. 1 q) i) speaks of trees "que não atingem 30 cm"; it is applied when the mean perimeter is below 30 cm, and the
  density input counts only trees taller than 1 m in that band.
* Administrative deadlines (arts. 6, 9, 13, 15, 18, 25) are day offsets (`Nat`) from their trigger; the statute does
  not say whether days are calendar or business days, so the model is agnostic. Art. 9 n.º 6 makes the entry of the
  request at the competent service the trigger; arts. 13 n.º 7 and 15 n.º 6 extend this.
* Art. 25 n.º 4: the suspension lasts until the ICNF opinion is issued, and at most the 20 days after which silence
  counts as favourable.
* Art. 15 n.º 3: the pruning season starting in November of year `s` ends in March of `s+1`. The "duas épocas que
  antecedem o ano de descortiçamento" `Y` are those starting in `Y-2` and `Y-1` (the latter ends before the summer
  extraction of `Y`); the two following start in `Y` and `Y+1`.
* Art. 13 n.º 3: "supressão de meças até 2030" is read as the first year without meças being at most 2030, which
  matches the n.º 4 ban "a partir do ano 2030".
* Art. 4 does not say from when the 25 years run (art. 5 says "a contar da data do corte"); the start is a parameter.
* Coima amounts of art. 21 are kept in escudos as written in the DB text; no euro conversion is applied.

## Findings
* `minDensity_none_iff`: the density bands of art. 1 q) leave out a mean perimeter of exactly
  130 cm. Band iii) is «entre 80 cm e 129 cm» and band iv) «superior a 130 cm», so no minimum
  density is defined at 130 cm. DL 254/2009 (anexo, lll) iv)), since revoked, had «igual ou superior
  a 130 cm». Only the gap is claimed: whether such a stand is a povoamento, and which authorization
  its cutting needs, depends on how the gap is filled (see the notes).
* `art16_steeper_more_permissive`: depends on the reading. Art. 16 b) bans «Mobilizações mecânicas
  em declives superiores a 25%», and c) «Mobilizações não efectuadas segundo as curvas de nível, em
  declives compreendidos entre 10% e 25%». Alíneas a) and d) apply at any slope, but only to what
  they describe, d) to «Intervenções que desloquem ou removam a camada superficial do solo».
  - only b) and c) deal with the slope, and a non-mechanical mobilization across the contour lines
    is outside a) and d): it is forbidden at 25 % and allowed above;
  - d) covers it, or c) presupposes that above 25 % the soil is not worked at all: it is forbidden
    there too. No defect.

## Notes (not findings)
* The consequences of the gap of art. 1 q) at 130 cm depend on the reading of the missing minimum,
  so they are not claimed. With 1 000 trees/ha the stand is not a povoamento if an undefined minimum
  is unmet, and with 1 tree/ha it is one if the condition is vacuous (`q_readings_differ`). Under
  the first reading a dense stand falls outside the art. 2 conversion ban and needs only a DRA
  authorization (art. 3 n.º 6, `n6_dense_130cm_stand`). If band iv) is read as starting at 130 cm,
  none of this happens. With sub-cm measurements, means in (79, 80) and (129, 130) cm are also
  uncovered.
* Art. 21: cutting without asking for authorization fits both a) ("infracções ao disposto no n.º 1 do artigo 3.º",
  up to 30 000 000$00 for sobreiro) and f) ("falta do pedido de autorização ... no artigo 3.º", up to 300 000$00), a
  hundredfold difference (`art21_a_f_overlap`); the same holds for art. 10 (b vs f) and art. 13 n.ºs 1/2 (c vs f). This
  is a concurso question left to the general regime, so it is not claimed as a finding.
* Art. 21 lists no frame for art. 5 (prohibitions after an illegal cut) or for art. 3 n.º 8; arts. 19-20 (embargo,
  seizure) still apply to them. Whether a default frame applies is outside this batch.
* Art. 21 h) gives azinheira half the sobreiro maximum, as in a), b), d), e) (`art21_azinheira_half`).
* Art. 9 n.º 3 sets deadlines (and n.º 4 tacit approval) only for the n.º 4 requests of art. 3; authorizations under
  art. 3 n.º 6 have no deadline in this act. Art. 9 n.º 3 a) reads "ao abriga" (typo for "ao abrigo").
* Silence means approval for cutting (art. 9 n.º 4) and pruning (art. 15 n.º 5), refusal for early cork extraction
  (art. 13 n.º 6).
* Art. 3 n.º 4 d) caps natural-regeneration stands at a mean perimeter of 130 cm ("nem ultrapassem"), consistent with
  band iv of art. 1 q) starting above 130 cm.

## Left out
Art. 1 definitions other than q) (used as named inputs), art. 3 n.º 9 (reasoned change of cutting criteria), art. 9
n.º 1 places of filing, art. 14 n.ºs 2 and 4 (confidentiality, compilation), art. 24 n.ºs 1-3 (who supervises,
instructs and applies, only encoded as named roles), art. 25 n.º 2 (communication duty).
-/

namespace Law.Acts.DL_169_2001.P007

open Law

/-- Calendar anniversary `k` years later (day number kept). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 1 q) and art. 1-A: what is a povoamento -/

/-- Source: DL 169/2001 [corpo] art. 1 q) (vigor 2012-03-14). Minimum density (trees/ha) by mean perimeter at breast
height in whole cm: i) below 30 cm: 50; ii) 30-79 cm: 30; iii) 80-129 cm: 20; iv) above 130 cm: 10; `none` when no
band applies. -/
def minDensity (meanPapCm : Nat) : Option Nat :=
  if meanPapCm < 30 then some 50
  else if meanPapCm ≤ 79 then some 30
  else if meanPapCm ≤ 129 then some 20
  else if 130 < meanPapCm then some 10
  else none

/-- A vegetal formation with cork or holm oaks. -/
structure Formation where
  areaM2 : Nat
  linear : Bool
  widthM : Nat
  /-- trees per hectare of the species concerned -/
  density : Nat
  meanPapCm : Nat
  hasQuercus : Bool

/-- Source: DL 169/2001 [corpo] art. 1 q) (vigor 2012-03-14). Density condition; `vacuous` selects the reading when no
band applies (true: no minimum to meet; false: an undefined minimum is not met). -/
def densityOk (vacuous : Bool) (f : Formation) : Bool :=
  match minDensity f.meanPapCm with
  | some m => decide (m ≤ f.density)
  | none => vacuous

/-- Source: DL 169/2001 [corpo] art. 1 q) (vigor 2012-03-14). Povoamento: presence of sobreiros/azinheiras, area
above 0,50 ha, width above 20 m for structures, and the minimum density. -/
def isPovoamento (vacuous : Bool) (f : Formation) : Bool :=
  f.hasQuercus && decide (5000 < f.areaM2) && (!f.linear || decide (20 < f.widthM)) && densityOk vacuous f

/-- Source: DL 169/2001 [corpo] art. 1-A (vigor 2012-03-14). Small nuclei (area ≤ 0,50 ha) and linear structures
with area > 0,50 ha and width ≤ 20 m meeting the q) density, if of high ecological value (judgement input). -/
def isSmallNucleus (vacuous highEcoValue : Bool) (f : Formation) : Bool :=
  f.hasQuercus && densityOk vacuous f && highEcoValue &&
    (decide (f.areaM2 ≤ 5000) || (f.linear && decide (5000 < f.areaM2) && decide (f.widthM ≤ 20)))

/-- Formations to which the regime for povoamentos applies (art. 1 q) or art. 1-A). -/
def protectedAsPovoamento (vacuous eco : Bool) (f : Formation) : Bool :=
  isPovoamento vacuous f || isSmallNucleus vacuous eco f

/-- Art. 1 q) and 1-A together cover every formation of high ecological value that meets the density. -/
theorem q_1A_cover (v : Bool) (f : Formation) (hq : f.hasQuercus = true) (hd : densityOk v f = true) :
    protectedAsPovoamento v true f = true := by
  unfold protectedAsPovoamento isPovoamento isSmallNucleus
  rw [hq, hd]
  cases f.linear <;> by_cases h1 : 5000 < f.areaM2 <;> by_cases h2 : 20 < f.widthM <;>
    simp [h1, h2] <;> omega

/-- … and they never overlap. -/
theorem q_1A_disjoint (v eco : Bool) (f : Formation) :
    ¬ (isPovoamento v f = true ∧ isSmallNucleus v eco f = true) := by
  unfold isPovoamento isSmallNucleus
  cases f.linear <;> by_cases h1 : 5000 < f.areaM2 <;> by_cases h2 : 20 < f.widthM <;>
    simp [h1, h2] <;> omega

/-- **Finding.** The only whole-cm mean perimeter without a minimum density is 130 cm. -/
theorem minDensity_none_iff (n : Nat) : minDensity n = none ↔ n = 130 := by
  unfold minDensity
  by_cases a : n < 30 <;> by_cases b : n ≤ 79 <;> by_cases c : n ≤ 129 <;> by_cases d : 130 < n <;>
    simp [a, b, c, d] <;> omega

/-- A dense stand of 130 cm trees (1 ha, non-linear). -/
def stand130 (density : Nat) : Formation := ⟨10000, false, 0, density, 130, true⟩

/-- Not a finding: what the gap at 130 cm means for the status of the stand depends on the reading,
and these two readings of the missing minimum disagree in both directions. -/
theorem q_readings_differ :
    isPovoamento false (stand130 1000) = false ∧ isPovoamento true (stand130 1) = true := by decide

/-! ## Art. 3: cutting or uprooting -/

inductive Authority | dra | icnf | dgf | environmentMinistry
  deriving DecidableEq, Repr

inductive Regime
  /-- n.º 3 a), b): no authorization nor communication -/
  | exempt
  /-- prior communication at least `daysBefore` days before the works, to `to` -/
  | priorNotice (daysBefore : Nat) (to : Authority)
  | authorization (by_ : Authority)
  | notAuthorizable
  deriving DecidableEq, Repr

/-- Facts of a cutting case; judgement elements are `Bool` inputs. -/
structure CutCase where
  /-- art. 1 q) or art. 1-A applies -/
  inPovoamento : Bool
  desbaste : Bool
  approvedPGF : Bool
  /-- n.º 3 a)/b): foreseen in the EIA/RECAPE with a favourable ICNF opinion (and trees identifiable for b)) -/
  eiaCovered : Bool
  /-- n.º 3 c): rail/road safety or imminent danger, recorded in an auto -/
  infraSafety : Bool
  /-- n.º 4 a): aims at productive improvement -/
  productiveImprovement : Bool
  /-- n.º 4 b): conversion admitted by art. 2 n.º 2 -/
  admittedConversion : Bool
  /-- n.º 4 c) -/
  phytosanitary : Bool
  /-- n.º 4 d): natural regeneration in forest-production areas -/
  naturalRegeneration : Bool
  dominantSpecies : Bool
  meanPapCm : Nat

/-- Source: DL 169/2001 [corpo] art. 3 n.º 1 (vigor 2023-02-11). Regime for a cut: n.º 3 exemptions (a/b exempt,
c 5-day notice to ICNF), n.º 2 desbaste under an approved PGF (30-day notice to the DRA), n.º 6 outside povoamentos
(DRA), n.º 4 a) with n.º 5 b) (DRA), n.º 4 b)-d) with n.º 5 a) (ICNF), otherwise not authorizable. -/
def regime (c : CutCase) : Regime :=
  if c.eiaCovered then .exempt
  else if c.infraSafety then .priorNotice 5 .icnf
  else if c.desbaste && c.approvedPGF then .priorNotice 30 .dra
  else if !c.inPovoamento then .authorization .dra
  else if c.desbaste && c.productiveImprovement then .authorization .dra
  else if c.admittedConversion || c.phytosanitary ||
      (c.naturalRegeneration && !c.dominantSpecies && decide (c.meanPapCm ≤ 130)) then .authorization .icnf
  else .notAuthorizable

/-- Source: DL 169/2001 [corpo] art. 3 n.º 2 (vigor 2023-02-11). A prior notice is timely if given at least the
required days before the start (30 days for n.º 2, 5 days for n.º 3 c)). -/
def noticeTimely (daysBefore noticeDay startDay : Nat) : Bool := decide (noticeDay + daysBefore ≤ startDay)

/-- Source: DL 169/2001 [corpo] art. 3 n.º 2 (vigor 2023-02-11). The DRA notifies the environment services within 5
days, only for areas classified. -/
def envNotificationDeadline (classified : Bool) (receivedDay : Nat) : Option Nat :=
  if classified then some (receivedDay + 5) else none

/-- Outside povoamentos a cut is always possible with at most a DRA authorization. -/
theorem n6_always_authorizable (c : CutCase) (h : c.inPovoamento = false) :
    regime c ≠ .notAuthorizable := by
  unfold regime; rw [h]; repeat (first | split | simp_all)

/-- Not a finding, since it depends on the reading: if an undefined minimum is unmet, a dense 130 cm
stand (not of high ecological value) is no povoamento, so a plain cut needs only a DRA authorization
(n.º 6). -/
theorem n6_dense_130cm_stand (c : CutCase) (h : c.inPovoamento = protectedAsPovoamento false false (stand130 1000))
    (h1 : c.eiaCovered = false) (h2 : c.infraSafety = false) (h3 : c.desbaste = false) :
    regime c = .authorization .dra := by
  have : c.inPovoamento = false := by rw [h]; decide
  simp [regime, h1, h2, h3, this]

/-- n.º 4 d) cliff: a non-dominant regeneration stand is authorizable at a mean of 130 cm, not at 131 cm. -/
theorem n4d_cliff (c : CutCase) (hp : c.inPovoamento = true) (h1 : c.eiaCovered = false)
    (h2 : c.infraSafety = false) (h3 : c.desbaste = false) (h4 : c.admittedConversion = false)
    (h5 : c.phytosanitary = false) (h6 : c.naturalRegeneration = true) (h7 : c.dominantSpecies = false) :
    (c.meanPapCm = 130 → regime c = .authorization .icnf) ∧
    (c.meanPapCm = 131 → regime c = .notAuthorizable) := by
  constructor <;> intro hm <;> simp [regime, hp, h1, h2, h3, h4, h5, h6, h7, hm]

/-- Source: DL 169/2001 [corpo] art. 3 n.º 7 (vigor 2023-02-11). Agricultural cuts (art. 2 n.º 2 b)): the cut area,
added to cuts since January 1997, must not exceed the lesser of 10 % of the area of the holding under the species and
20 ha (areas in m²), and the rest must be well managed and healthy. -/
def n7_authorizable (speciesAreaM2 priorCutsM2 cutM2 : Nat) (goodState : Bool) : Bool :=
  decide (10 * (priorCutsM2 + cutM2) ≤ speciesAreaM2) && decide (priorCutsM2 + cutM2 ≤ 200000) && goodState

/-- The 20 ha cap binds exactly for holdings of at least 200 ha of the species; below, the 10 % share binds. -/
theorem n7_cap_switch (a p x : Nat) :
    (2000000 ≤ a → (n7_authorizable a p x true = true ↔ p + x ≤ 200000)) ∧
    (a ≤ 2000000 → (n7_authorizable a p x true = true ↔ 10 * (p + x) ≤ a)) := by
  unfold n7_authorizable
  constructor <;> intro h <;> simp <;> omega

/-- Source: DL 169/2001 [corpo] art. 3 n.º 8 (vigor 2023-02-11). Areas cut under n.º 7 stay in agricultural use for
25 years (start given as a parameter); disaffectation before this date is forbidden. -/
def n8_disaffectationAllowed (start d : Date) : Bool := decide (plusYears start 25 ≤ d)

/-! ## Arts. 4 and 5: 25-year bans -/

inductive ConversionCause | fire | unauthorizedCut | abnormalMortality
  deriving DecidableEq, Repr

/-- Source: DL 169/2001 [corpo] art. 4 (vigor 2012-03-14). Any land-use change of a povoamento area converted by fire,
unauthorized cut or abnormal mortality/depreciation is barred for 25 years (start not stated: parameter). -/
def art4_landUseChangeAllowed (_cause : ConversionCause) (start d : Date) : Bool :=
  decide (plusYears start 25 ≤ d)

inductive Art5Act
  | conversion (imprescindivelUtilidadePublica : Bool)
  /-- b): edificação, construção, urbanização, loteamentos, remodelação (RJUE art. 2 a), b), h), i), l)) -/
  | building
  /-- c): changes to soil morphology or vegetation cover -/
  | soilOrCoverChange
  /-- d): new activities (agricultural, industrial, touristic …) -/
  | newActivity
  | other
  deriving DecidableEq, Repr

/-- Source: DL 169/2001 [corpo] art. 5 (vigor 2012-03-14). After an illegal cut of a povoamento, for 25 years from the
date of the cut: conversions (unless of imprescindível utilidade pública), building operations, soil/cover changes and
new activities are prohibited. -/
def art5_prohibited (cutDate d : Date) : Art5Act → Bool
  | .conversion pu => decide (d < plusYears cutDate 25) && !pu
  | .building | .soilOrCoverChange | .newActivity => decide (d < plusYears cutDate 25)
  | .other => false

/-! ## Art. 6: declarations of public utility / local economic interest -/

/-- Members of the Government who must issue the art. 6 declaration. -/
structure Signers where
  agriculture : Bool
  sectoral : Bool
  environment : Bool
  deriving DecidableEq, Repr

/-- Source: DL 169/2001 [corpo] art. 6 n.º 1 (vigor 2023-02-11). Signers of the declaration (agriculture always,
sectoral minister if not an agricultural project, environment if there is no AIA); issued within 45 days. -/
def art6_requiredSigners (agriculturalProject aiaRequired : Bool) : Signers :=
  ⟨true, !agriculturalProject, !aiaRequired⟩

/-- Source: DL 169/2001 [corpo] art. 6 n.º 1 (vigor 2023-02-11). Maximum deadline of 45 days. -/
def art6_deadline (start : Nat) : Nat := start + 45

/-- Source: DL 169/2001 [corpo] art. 6 n.º 3 (vigor 2023-02-11). The proponent's dossier: the justificatory report
(economic and social interest, sustainability, no alternative location) and the DIA when required. -/
def art6_dossierComplete (memoria diaRequired diaPresent : Bool) : Bool := memoria && (!diaRequired || diaPresent)

/-! ## Arts. 9, 13, 15, 25: decision deadlines and silence -/

inductive Outcome | pending | decided | tacitApproval | tacitRefusal
  deriving DecidableEq, Repr

/-- Status at day `today` (offset from the entry of the request at the competent service) of a request with
decision deadline `deadline`; `notified` is the day the decision was notified, if any. -/
def tacitStatus (deadline : Nat) (approveOnSilence : Bool) (notified : Option Nat) (today : Nat) : Outcome :=
  match notified with
  | some n => if n ≤ deadline ∧ n ≤ today then .decided
              else if today ≤ deadline then .pending
              else if approveOnSilence then .tacitApproval else .tacitRefusal
  | none => if today ≤ deadline then .pending
            else if approveOnSilence then .tacitApproval else .tacitRefusal

/-- Grounds of art. 3 n.º 4. -/
inductive N4Ground | desbaste | conversao | fitossanitario | regeneracao
  deriving DecidableEq, Repr

/-- Source: DL 169/2001 [corpo] art. 9 n.º 3 (vigor 2023-02-11). Decision deadline: 45 days for c) (phytosanitary),
60 days for a), b), d). -/
def art9_days : N4Ground → Nat
  | .fitossanitario => 45
  | _ => 60

/-- Source: DL 169/2001 [corpo] art. 25 n.º 4 (vigor 2023-02-11). In Natura sites the ICNF opinion (n.º 3) is due in
20 days and suspends the art. 9 n.º 3 deadline until issued, at most 20 days. -/
def art25_suspension (naturaSite : Bool) (opinionDay : Option Nat) : Nat :=
  if naturaSite then min (opinionDay.getD 20) 20 else 0

/-- Source: DL 169/2001 [corpo] art. 25 n.º 4 (vigor 2023-02-11). The opinion counts as favourable if not issued
within 20 days; otherwise its content decides. -/
def art25_opinionFavourable (opinion : Option (Nat × Bool)) : Bool :=
  match opinion with
  | some (d, fav) => if d ≤ 20 then fav else true
  | none => true

/-- Source: DL 169/2001 [corpo] art. 9 n.º 4 (vigor 2023-02-11). Status of an art. 3 n.º 4 request: tacit approval
when no final decision is notified by the deadline (n.º 3, extended by the art. 25 n.º 4 suspension), counted from the
entry at the competent service (n.º 6). -/
def art9_status (g : N4Ground) (suspension : Nat) (notified : Option Nat) (today : Nat) : Outcome :=
  tacitStatus (art9_days g + suspension) true notified today

/-- Source: DL 169/2001 [corpo] art. 9 n.º 7 (vigor 2023-02-11). A request filed at a non-competent
service must be forwarded within 5 days, and cannot be forwarded before it is filed («remessa do
requerimento»); the deadline runs only from entry at the competent service (n.º 6). -/
def art9ForwardingTimely (filedDay forwardedDay : Nat) : Bool :=
  decide (filedDay ≤ forwardedDay) && decide (forwardedDay ≤ filedDay + 5)

/-- Filed on day 10: forwarded on that day it is in time, on day 9 it is not. -/
example : art9ForwardingTimely 10 10 = true ∧ art9ForwardingTimely 10 9 = false := by decide

/-- Source: DL 169/2001 [corpo] art. 9 n.º 2 (vigor 2023-02-11). Every cut requires prior marking of the trees with
indelible visible paint, whatever the regime (including the exemptions of art. 3 n.º 3). -/
def art9_cutLawful (r : Regime) (authorizedOrNotified marked : Bool) : Bool :=
  marked && match r with
    | .exempt => true
    | .notAuthorizable => false
    | _ => authorizedOrNotified

/-- With a timely forwarding and the longest ICNF suspension, an art. 3 n.º 4 request is tacitly approved at the
latest 85 days after filing at the wrong service (5 + 60 + 20). -/
theorem art9_latest_tacit (g : N4Ground) (nat : Bool) (op : Option Nat) (today : Nat)
    (h : 60 + art25_suspension nat op < today) : art9_status g (art25_suspension nat op) none today = .tacitApproval := by
  have hs : art25_suspension nat op ≤ 20 := by
    unfold art25_suspension; split <;> omega
  have hd : art9_days g ≤ 60 := by cases g <;> simp [art9_days]
  simp [art9_status, tacitStatus]; omega

/-- Source: DL 169/2001 [corpo] art. 13 n.º 6 (vigor 2012-03-14). Requests for early extraction (n.º 2) are decided in
30 days; silence is a tacit refusal (counting per art. 9 n.ºs 6-7, n.º 7). -/
def art13_status (notified : Option Nat) (today : Nat) : Outcome := tacitStatus 30 false notified today

/-- Source: DL 169/2001 [corpo] art. 15 n.º 5 (vigor 2012-03-14). Pruning requests are decided in 30 days; silence is a
tacit approval (counting per art. 9 n.ºs 6-7, n.º 6). -/
def art15_status (notified : Option Nat) (today : Nat) : Outcome := tacitStatus 30 true notified today

/-- Same silence, opposite effects: day 31 without decision. -/
theorem art13_art15_silence : art13_status none 31 = .tacitRefusal ∧ art15_status none 31 = .tacitApproval := by
  decide

/-! ## Arts. 11-14: cork extraction -/

/-- Source: DL 169/2001 [corpo] art. 11 (vigor 2012-03-14). Desbóia only if the trunk perimeter over the cork at
1,30 m is at least 70 cm (700 mm), except talhadia cases authorized under art. 10 and immediately followed by a cut. -/
def art11_desboiaAllowed (perimMm : Nat) (art10AuthorizedThenCut : Bool) : Bool :=
  decide (700 ≤ perimMm) || art10AuthorizedThenCut

inductive CorkStage | virgemOnly | secundeira | amadia
  deriving DecidableEq, Repr

/-- Source: DL 169/2001 [corpo] art. 12 n.º 1 (vigor 2012-03-14). Maximum debarking height as a multiple of the
perimeter, in halves: 2× (virgin only), 2,5× (secundeira, not yet amadia), 3× (amadia). -/
def art12_halfMultiple : CorkStage → Nat
  | .virgemOnly => 4
  | .secundeira => 5
  | .amadia => 6

/-- Source: DL 169/2001 [corpo] art. 12 n.º 3 (vigor 2012-03-14). Debarking allowed: height (measured along fuste and
pernadas, n.º 2) within the multiple of the perimeter at 1,30 m, and perimeter at the upper limit at least 70 cm. -/
def art12_debarkingOk (s : CorkStage) (heightMm perimMm upperPerimMm : Nat) : Bool :=
  decide (2 * heightMm ≤ art12_halfMultiple s * perimMm) && decide (700 ≤ upperPerimMm)

/-- Source: DL 169/2001 [corpo] art. 12 n.º 4 (vigor 2012-03-14). Height increases only in the year of the nearest
secundeira/amadia extraction or the year before. -/
def art12_increaseYearOk (increaseYear nextExtractionYear : Nat) : Bool :=
  decide (increaseYear = nextExtractionYear ∨ increaseYear + 1 = nextExtractionYear)

/-- The admissible height grows with the stage of the tree. -/
theorem art12_monotone (h p u : Nat) :
    (art12_debarkingOk .virgemOnly h p u → art12_debarkingOk .secundeira h p u) ∧
    (art12_debarkingOk .secundeira h p u → art12_debarkingOk .amadia h p u) := by
  simp [art12_debarkingOk, art12_halfMultiple]; constructor <;> intro a b <;> exact ⟨by omega, b⟩

inductive Art13Exception
  | none
  /-- n.º 2 a): ordering of the exploitation, 8 years -/
  | ordering
  /-- n.º 2 b): technical norm conditions with laboratory proof, 8 or 7 years -/
  | technicalNorm
  /-- n.º 2 c): trees affected by fire, after recovery, any age -/
  | fire
  deriving DecidableEq, Repr

/-- Source: DL 169/2001 [corpo] art. 13 n.º 1 (vigor 2012-03-14). Minimum years of growth of amadia/secundeira cork:
9, or 8 / 7 / 0 under an authorized exception of n.º 2. -/
def art13_minYears : Art13Exception → Nat
  | .none => 9
  | .ordering => 8
  | .technicalNorm => 7
  | .fire => 0

/-- Source: DL 169/2001 [corpo] art. 13 n.º 2 (vigor 2012-03-14). Extraction allowed by age: virgin cork is outside
n.º 1; otherwise the years of growth must reach the minimum of the (authorized) exception. -/
def art13_ageOk (virgin : Bool) (e : Art13Exception) (years : Nat) : Bool :=
  virgin || decide (art13_minYears e ≤ years)

/-- Source: DL 169/2001 [corpo] art. 13 n.º 4 (vigor 2012-03-14). Exploitation in meças forbidden from 2030. -/
def art13_mecasAllowed (year : Nat) : Bool := decide (year < 2030)

/-- Source: DL 169/2001 [corpo] art. 13 n.º 3 (vigor 2012-03-14). Partial extraction per tree only for fire cases,
with an approved plan whose first year without meças is at most 2030. -/
def art13_partialAllowed (e : Art13Exception) (planApproved : Bool) (firstYearWithoutMecas : Nat) : Bool :=
  decide (e = .fire) && planApproved && decide (firstYearWithoutMecas ≤ 2030)

/-- Source: DL 169/2001 [corpo] art. 13 n.º 5 (vigor 2012-03-14). Mark painted on the debarked surface: the units
digit of the extraction year; in patches only the boundary trees must be marked. -/
def art13_mark (year : Nat) : Nat := year % 10

/-- Source: DL 169/2001 [corpo] art. 13 n.º 5 (vigor 2012-03-14). Whether a tree must carry the mark. -/
def art13_markRequired (inPatches boundaryTree : Bool) : Bool := !inPatches || boundaryTree

/-- Source: DL 169/2001 [corpo] art. 14 n.º 3 (vigor 2012-03-14). The manifesto of cork production is due by 31
December of the extraction year. -/
def art14_timely (extractionYear : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨extractionYear, 12, 31⟩)

/-! ## Art. 15: pruning -/

/-- Source: DL 169/2001 [corpo] art. 15 n.º 2 (vigor 2012-03-14). Pruning season 1 November - 31 March. -/
def inPruningSeason (d : Date) : Bool := decide (11 ≤ d.m) || decide (d.m ≤ 3)

/-- Year in which the season containing `d` started. -/
def seasonStart (d : Date) : Nat := if 11 ≤ d.m then d.y else d.y - 1

/-- Source: DL 169/2001 [corpo] art. 15 n.º 3 (vigor 2012-03-14). Pau batido: no pruning in the two seasons before the
debarking year `Y` (starting `Y-2`, `Y-1`) nor in the two after (starting `Y`, `Y+1`). -/
def art15_pauBatidoOk (s Y : Nat) : Bool := decide (s + 2 < Y ∨ Y + 1 < s)

/-- Source: DL 169/2001 [corpo] art. 15 n.º 1 (vigor 2012-03-14). Pruning lawful: DRA authorization (or tacit
approval), aim of improving production, inside the season, and the pau batido blackout for every debarking year. -/
def art15_pruningAllowed (authorized improvesProduction pauBatido : Bool) (debarkYears : List Nat) (d : Date) :
    Bool :=
  authorized && improvesProduction && inPruningSeason d &&
    (!pauBatido || debarkYears.all (art15_pauBatidoOk (seasonStart d)))

/-- Between two extractions nine years apart (art. 13 n.º 1 minimum) a pau batido tree can be pruned only in the
seasons starting 2 to 6 years after the first: five seasons. -/
theorem art15_window_nine (Y s : Nat) (h1 : Y < s) (h2 : s < Y + 9) :
    (art15_pauBatidoOk s Y && art15_pauBatidoOk s (Y + 9)) = true ↔ Y + 2 ≤ s ∧ s ≤ Y + 6 := by
  simp [art15_pauBatidoOk]; omega

/-- With the seven-year exception of art. 13 n.º 2 b) only three seasons remain. -/
theorem art15_window_seven (Y s : Nat) (h1 : Y < s) (h2 : s < Y + 7) :
    (art15_pauBatidoOk s Y && art15_pauBatidoOk s (Y + 7)) = true ↔ Y + 2 ≤ s ∧ s ≤ Y + 4 := by
  simp [art15_pauBatidoOk]; omega

/-! ## Art. 16: soil mobilizations -/

structure Mobilization where
  deepAffectsRoots : Bool
  destroysRegeneration : Bool
  mechanical : Bool
  followsContours : Bool
  /-- slope in milli-percent -/
  slope : Rate
  removesTopsoil : Bool

/-- Source: DL 169/2001 [corpo] art. 16 (vigor 2012-03-14). Allowed in povoamentos unless: a) deep and harming roots or
destroying regeneration; b) mechanical above 25 %; c) not along contour lines between 10 % and 25 %; d) moving or
removing the topsoil. -/
def art16_allowed (m : Mobilization) : Bool :=
  !m.deepAffectsRoots && !m.destroysRegeneration &&
  !(m.mechanical && decide (25000 < m.slope)) &&
  !(!m.followsContours && decide (10000 ≤ m.slope) && decide (m.slope ≤ 25000)) &&
  !m.removesTopsoil

/-- A shallow, non-mechanical mobilization across the contour lines. -/
def manualAcross (slope : Rate) : Mobilization := ⟨false, false, false, false, slope, false⟩

/-- Finding that depends on the reading: if a) and d) of art. 16 do not cover it, the same
non-mechanical mobilization across the contour lines is forbidden at 25 % and allowed at any steeper
slope. No defect if d) covers it. -/
theorem art16_steeper_more_permissive (s : Rate) (h : 25000 < s) :
    art16_allowed (manualAcross 25000) = false ∧ art16_allowed (manualAcross s) = true := by
  unfold Rate at *
  simp [art16_allowed, manualAcross]; omega

/-! ## Art. 18 -/

/-- Source: DL 169/2001 [corpo] art. 18 (vigor 2012-03-14). DGF and DRAs inform each other of final decisions within
15 days after the end of the procedure. -/
def art18_deadline (concludedDay : Nat) : Nat := concludedDay + 15

/-! ## Arts. 21-24: sanctions -/

inductive Species | sobreiro | azinheira
  deriving DecidableEq, Repr

inductive Offence
  /-- a) art. 3 n.º 1 -/
  | cutWithoutAuthorization
  /-- b) art. 10 -/
  | talhadia
  /-- c) arts. 11, 12, 13 n.ºs 1 and 3 -/
  | corkExtraction
  /-- d) arts. 2, 4, 15, 17 and deep mobilizations of 16 a), with death of the trees -/
  | perecimento
  /-- e) same, with depreciation only -/
  | depreciacao
  /-- f) missing request/communication (arts. 2, 3, 10, 13 n.º 2, 15 n.º 1), arts. 9 n.º 2 and 13 n.º 4 -/
  | missingRequest
  /-- g) art. 14 -/
  | manifesto
  /-- h) destruction of regeneration (16 a)) and 16 b), c), d) -/
  | mobilization
  deriving DecidableEq, Repr

/-- Source: DL 169/2001 [corpo] art. 21 n.º 1 (vigor 2012-03-14). Coima frame (min, max) in escudos by offence and
species; n.º 2: attempt and negligence are punishable, with no separate frame. -/
def art21_frame : Offence → Species → Nat × Nat
  | .cutWithoutAuthorization, .sobreiro => (10000, 30000000)
  | .cutWithoutAuthorization, .azinheira => (10000, 15000000)
  | .talhadia, .sobreiro => (5000, 15000000)
  | .talhadia, .azinheira => (5000, 7500000)
  | .corkExtraction, _ => (5000, 15000000)
  | .perecimento, .sobreiro => (10000, 30000000)
  | .perecimento, .azinheira => (10000, 15000000)
  | .depreciacao, .sobreiro => (5000, 15000000)
  | .depreciacao, .azinheira => (5000, 7500000)
  | .missingRequest, _ => (5000, 300000)
  | .manifesto, _ => (15000, 500000)
  | .mobilization, .sobreiro => (10000, 15000000)
  | .mobilization, .azinheira => (10000, 7500000)

def allOffences : List Offence :=
  [.cutWithoutAuthorization, .talhadia, .corkExtraction, .perecimento, .depreciacao, .missingRequest, .manifesto,
   .mobilization]

/-- Every frame is well formed. -/
theorem art21_frames_ordered :
    ∀ o ∈ allOffences, ∀ s ∈ [Species.sobreiro, .azinheira], (art21_frame o s).1 ≤ (art21_frame o s).2 := by
  decide

/-- Wherever the species matters, the azinheira maximum is half the sobreiro maximum and the minimum is equal. -/
theorem art21_azinheira_half :
    ∀ o ∈ allOffences, (art21_frame o .azinheira).1 = (art21_frame o .sobreiro).1 ∧
      (art21_frame o .azinheira = art21_frame o .sobreiro ∨
        2 * (art21_frame o .azinheira).2 = (art21_frame o .sobreiro).2) := by
  decide

/-- Note: cutting a sobreiro without asking for authorization fits a) and f), whose maxima differ a hundredfold. -/
theorem art21_a_f_overlap :
    (art21_frame .cutWithoutAuthorization .sobreiro).2 = 100 * (art21_frame .missingRequest .sobreiro).2 := by
  decide

inductive Accessory
  | lossOfMeans
  | lossOfProducts
  | aidBan (years : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 169/2001 [corpo] art. 22 (vigor 2012-03-14). Accessory sanctions only when gravity of the offence or
guilt justifies it (judgement); the ban from public aid lasts at most two years. -/
def art22_admissible (gravityJustifies : Bool) : Accessory → Bool
  | .aidBan y => gravityJustifies && decide (y ≤ 2)
  | _ => gravityJustifies

/-- Source: DL 169/2001 [corpo] art. 23 n.º 2 (vigor 2012-03-14). After an illegal cut, reforestation must be ordered
(n.º 1) with a deadline of at most two years (24 months); the services may execute in lieu once the owner misses the
deadline or conditions, at the owner's expense (n.º 3). -/
def art23_deadlineOk (months : Nat) : Bool := decide (months ≤ 24)

/-- Source: DL 169/2001 [corpo] art. 23 n.º 2 (vigor 2012-03-14). Execution in lieu allowed. -/
def art23_mayExecuteInLieu (deadlinePassed complied : Bool) : Bool := deadlinePassed && !complied

inductive Recipient | autuante | instrutora | aplicadora | estado
  deriving DecidableEq, Repr

/-- Source: DL 169/2001 [corpo] art. 24 n.º 4 (vigor 2012-03-14). Share of the coima proceeds (milli-percent): 10 %
to the entity that drew up the auto, 10 % instructing, 20 % applying, 60 % State, even if fixed in court. -/
def art24_share : Recipient → Rate
  | .autuante => 10000
  | .instrutora => 10000
  | .aplicadora => 20000
  | .estado => 60000

/-- Source: DL 169/2001 [corpo] art. 24 n.º 3 (vigor 2012-03-14). Instruction by the DRA (n.º 2); application by DGF
or DRA according to competence; when one DRA instructs and applies, it takes 30 %. -/
def art24_received (instructorIsApplier : Bool) : Rate :=
  if instructorIsApplier then art24_share .instrutora + art24_share .aplicadora else art24_share .aplicadora

theorem art24_shares_total :
    art24_share .autuante + art24_share .instrutora + art24_share .aplicadora + art24_share .estado = 100000 := by
  decide

/-! ## Art. 25: protected areas -/

/-- Source: DL 169/2001 [corpo] art. 25 n.º 1 (vigor 2023-02-11). In protected areas the agriculture competences pass
to the environment ministry (minister) and the ICN (services). -/
def art25_competentServices (protectedArea : Bool) (default : Authority) : Authority :=
  if protectedArea then .icnf else default

/-- Source: DL 169/2001 [corpo] art. 25 n.º 3 (vigor 2023-02-11). In Natura 2000 sites the art. 3 n.º 5 and art. 23
competences need a favourable ICNF opinion (silence for 20 days counts as favourable, n.º 4). -/
def art25_mayAuthorize (naturaSite : Bool) (opinion : Option (Nat × Bool)) : Bool :=
  !naturaSite || art25_opinionFavourable opinion

end Law.Acts.DL_169_2001.P007
