import Law.Common

/-!
# DLR 18/2017/M (Madeira): land-use management system, articles 28 to 101 (batch 013)

## Articles formalized
* 28: failure to update a plan by the deadline (art. 27 n.º 1): suspension of the norms, ban on land operations,
  hearing / declaration / publication timetable, suspension of municipal funding applications (n.os 4 to 6).
* 34, 35: regional programme: concertation meeting (20 days), public discussion (15 days' notice, ≥ 30 days).
* 41: special programmes: nullity of soil classification / qualification norms, management regulation (30 days).
* 44, 45, 46, 47: sectoral / special programmes: opinions within 20 days (disregarded, or deemed "nada a opor" for
  45 n.º 1), when the AA opinions of 45 n.º 2 / 46 n.º 3 are required, maritime representation, concertation,
  public discussion (5 days' notice, ≥ 20 days).
* 52: reclassification of rústico into urbano: admissibility, which procedure, caducidade of n.º 10, the adaptation
  of n.º 9 and the 60-day duty of n.º 11.
* 62, 63, 66, 68, 69, 70, 71, 73, 74: municipal plans: suggestion period (≥ 15 days), when AA is required, commission
  set-up (15 days), commission opinion (15 days), concertation (20 days), optional follow-up of PU/PP (10 + 20 days),
  public discussion (5 days' notice; ≥ 30 / ≥ 20 days) and reasoned replies, ratification (opinion in 15 days,
  effects, form), conclusion and maximum time to publication (60 / 30 / 30 days, suspended during ratification).
* 78: PDM content (n.º 1, as a checklist of 18 items) and the direct application of reference indices (n.º 2).
* 94, 95, 98, 99, 101: alteração por adaptação (60 days), alteração simplificada (60 / ≥ 10 / 15 days), AA of
  alterations (20 days), revision (three-year bar), suspension of municipal plans (20-day opinion, silence =
  favourable, ratification and preventive measures).

## Modelling choices and readings
* Periods are counted by the caller: inputs are elapsed days (or a day index, e.g. `Date.toDays`). The statute
  does not say here whether the days are working days (except "20.º dia útil" in 28 n.º 2), so no calendar rule is
  imposed. Year-based bars (78 n.º 2, 99 n.º 4) use `Date`s and the same day/month `n` years later.
* Judgment facts ("imputável", "efeitos significativos", "excecional", "comprovadamente necessárias", whether a
  consensus was reached, whether an entity "discordado fundamentadamente") are `Bool` inputs.
* 28 n.º 3: the suspension runs "desde o fim do prazo ... até à atualização": in force on every day after the last
  day of the period and before the update day. The declaration of n.º 2 is due the day after the term; it is not a
  condition of the suspension (`art28_suspension_not_declaration_dependent`).
* 28 n.º 5 asks for proof that the delay is not imputable "àquela entidade"; read as the municipality (n.º 4 speaks
  of facts imputable to the municipalities). Note: n.º 6 triggers the communication only "na falta de apresentação
  dos documentos"; a municipality that sends documents on time which do not exonerate it is under n.º 4 but outside
  the communication duty of n.º 6 (`art28_n6_gap`). Read as procedural (n.º 4 operates by itself), so a note.
* 47 n.º 1 "com a antecedência de 5 dias" (no "mínima") is read as a minimum, like 35 n.º 3 and 71 n.º 2.
* 52 n.º 10: caducidade is total if no planned operation was carried out and partial if only some were.
* 71 n.º 3 lists the grounds requiring a reasoned reply with "designadamente": an open list, so `otherGround` is an
  input.
* 74 n.º 3: the 60 / 30 / 30-day periods are extended by the days the ratification of art. 73 is pending.

## Comparisons with DL 80/2015 (national RJIGT, read from the DB)
* 71 n.º 2 has exactly the national periods of art. 89 n.º 2 (`art71_equals_national`).
* 99 n.º 4 has the national three-year bar of art. 124 n.º 3 (`art99_equals_national`).
* 101 n.º 1 b): the regional suspension by the assembleia municipal is "sujeita a ratificação do Governo Regional";
  national art. 126 n.º 1 b) needs no ratification (`art101_stricter_than_national`).
* 94 n.º 1 c) keeps the ground "Do disposto no n.º 9 do artigo 52.º"; national art. 121 n.º 1 c) reads "(Revogada.)"
  (vigor 2025-01-29). The 60-day declaration period is the same.

## Notes (not findings)
* 45 n.º 1 treats silence after 20 days as "nada terem a opor", while 44 n.º 3, 45 n.º 2, 46 n.º 3, 63 n.º 6 and
  98 n.º 4 say late opinions "não serem considerados" (`late_opinion_effects_differ`).
* 52 n.º 6: reclassification for infrastructure and collective equipment must meet n.os 1 and 3 only, not the
  contract of n.º 2 (`art52_infra_no_contract`).
* Article 27 n.º 4 (outside this batch, read from the DB) sends updates "que não implique uma decisão autónoma de
  planeamento" to art. 95 (alteração simplificada), while it is art. 94 n.º 2 that describes that case.

## Findings
none.

## Left out
* Composition of the commissions (34 n.os 1–2, 46 n.º 1, 66 n.os 2–3, 7), contents of opinions and the publicity
  channels (JORAM, Internet, plataforma regional) beyond the periods.
-/

namespace Law.Acts.DLR_18_2017_M.P013

open Law

/-! ## Generic helpers -/

/-- How an opinion is treated, depending on whether it arrived in time. -/
inductive OpinionEffect
  | considered
  | disregarded          -- "sob pena de não serem considerados"
  | deemedNoObjection    -- "considera-se nada terem a opor"
  deriving DecidableEq, Repr

/-- Opinion that must be issued within `k` days "sob pena de não serem considerados"; `issued` = elapsed days at
issue, `none` if never issued. -/
def opinionOrDisregard (k : Nat) (issued : Option Nat) : OpinionEffect :=
  match issued with
  | some d => if d ≤ k then .considered else .disregarded
  | none => .disregarded

/-- Public-discussion notice and duration (both in days). -/
structure Discussion where
  noticeDays : Nat
  durationDays : Nat
  deriving Repr

/-- Same day/month `n` years later (for year-based bars). -/
def yearsAfter (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-! ## Art. 28 — failure to update a plan -/

/-- Update case: `termEnd` is the last day of the update period fixed under art. 27 n.º 1 (day index);
`updatedOn` the day the update took effect, if any. -/
structure UpdateCase where
  termEnd : Nat
  updatedOn : Option Nat
  deriving Repr

/-- Source: DLR 18/2017/M [corpo] art. 28 n.º 3 (vigor 2023-08-02). The suspension of the norms that should have been
altered is in force on day `t` iff `t` is after the end of the update period and the plan has not yet been updated
(n.º 1: suspension caused by "a não atualização ... no prazo"). -/
def art28_suspended (c : UpdateCase) (t : Nat) : Bool :=
  c.termEnd < t &&
    match c.updatedOn with
    | some u => c.termEnd < u && t < u
    | none => true

/-- Source: DLR 18/2017/M [corpo] art. 28 n.º 1 (vigor 2023-08-02). While suspended, no act or operation implying
occupation, use or transformation of the soil may take place in the area covered. -/
def art28_landOperationAllowed (c : UpdateCase) (t : Nat) : Bool := !art28_suspended c t

/-- Timetable of the direção regional under art. 28 n.º 2. -/
structure DeclarationTimetable where
  /-- working days between the hearing of the câmara and the end of the update period -/
  hearingWorkingDaysBeforeTerm : Nat
  /-- day the declaration was issued (day index) -/
  declarationDay : Nat
  /-- days between the declaration and its publication (JORAM and plataforma) -/
  publicationDays : Nat
  deriving Repr

/-- Source: DLR 18/2017/M [corpo] art. 28 n.º 2 (vigor 2023-08-02). Hearing "até ao 20.º dia útil anterior ao termo",
declaration "no dia seguinte a esse termo", publication "no prazo de 10 dias". -/
def art28_timetableOk (c : UpdateCase) (d : DeclarationTimetable) : Bool :=
  20 ≤ d.hearingWorkingDaysBeforeTerm && d.declarationDay == c.termEnd + 1 && d.publicationDays ≤ 10

/-- Municipality conduct relevant to art. 28 n.os 4–6. -/
structure MunicipalConduct where
  tookInitiative : Bool
  /-- the delay is due to a fact imputable to the municipality (judgment) -/
  delayImputable : Bool
  /-- days after the request of n.º 5 when supporting documents were presented, if ever -/
  docsPresentedAfter : Option Nat
  deriving Repr

/-- Source: DLR 18/2017/M [corpo] art. 28 n.º 4 (vigor 2023-08-02). Lack of initiative or delay imputable to the
municipality suspends its right to apply for regional, national and EU funding and bars contratos-programa,
until the update is concluded (`concluded`). -/
def art28_fundingSuspended (m : MunicipalConduct) (concluded : Bool) : Bool :=
  !concluded && (!m.tookInitiative || m.delayImputable)

/-- Source: DLR 18/2017/M [corpo] art. 28 n.º 5 (vigor 2023-08-02). Documents must be presented within 15 days of
the request. -/
def art28_docsOnTime (m : MunicipalConduct) : Bool :=
  match m.docsPresentedAfter with
  | some d => d ≤ 15
  | none => false

/-- Source: DLR 18/2017/M [corpo] art. 28 n.º 6 (vigor 2023-08-02). Without the documents, the suspension is
communicated to the municipality and to the funding managers. -/
def art28_communicate (m : MunicipalConduct) : Bool := !art28_docsOnTime m

/-- The suspension begins the day after the term whether or not the declaration (due that same day) was issued. -/
theorem art28_suspension_not_declaration_dependent (c : UpdateCase)
    (h : ∀ u, c.updatedOn = some u → c.termEnd + 1 < u) :
    art28_suspended c (c.termEnd + 1) = true := by
  unfold art28_suspended
  cases hu : c.updatedOn with
  | none => simp
  | some u => have := h u hu; simp; omega

/-- An update on or before the end of the period means no suspension at all. -/
theorem art28_timely_update_no_suspension (c : UpdateCase) (u t : Nat)
    (hu : c.updatedOn = some u) (hle : u ≤ c.termEnd) : art28_suspended c t = false := by
  unfold art28_suspended; rw [hu]; simp; omega

/-- Once updated, land operations are allowed again. -/
theorem art28_after_update_allowed (c : UpdateCase) (u t : Nat)
    (hu : c.updatedOn = some u) (ht : u ≤ t) : art28_landOperationAllowed c t = true := by
  unfold art28_landOperationAllowed art28_suspended; rw [hu]; simp; omega

/-- Note: documents sent on time that do not exonerate leave the municipality under n.º 4 but outside n.º 6. -/
theorem art28_n6_gap :
    let m : MunicipalConduct := ⟨true, true, some 10⟩
    art28_fundingSuspended m false = true ∧ art28_communicate m = false := by decide

/-! ## Arts. 34–35 — regional programme -/

/-- Source: DLR 18/2017/M [corpo] art. 34 n.º 7 (vigor 1900-01-01). A concertation meeting is due, within 20 days of
the commission's opinion, iff some entity formally and reasonedly disagreed; `meetingDay` = days after the opinion. -/
def art34_concertationOk (dissenters : Nat) (meetingDay : Option Nat) : Bool :=
  if dissenters = 0 then true
  else match meetingDay with
    | some d => d ≤ 20
    | none => false

/-- Source: DLR 18/2017/M [corpo] art. 34 n.º 8 (vigor 1900-01-01). Without consensus the Governo Regional chooses the
solutions and presents the version for public discussion (it is not blocked). -/
def art34_proceedsToDiscussion (concertationHeld : Bool) (_consensus : Bool) : Bool := concertationHeld

/-- Source: DLR 18/2017/M [corpo] art. 35 n.º 3 (vigor 1900-01-01). Public discussion of the regional programme:
announced at least 15 days in advance, lasting at least 30 days. -/
def art35_ok (p : Discussion) : Bool := 15 ≤ p.noticeDays && 30 ≤ p.durationDays

/-- Source: DLR 18/2017/M [corpo] art. 35 n.º 1 (vigor 1900-01-01). Discussion opens only after the commission's
opinion and, where concertation applies, after it has ended. -/
def art35_mayOpen (opinionIssued concertationRequired concertationEnded : Bool) : Bool :=
  opinionIssued && (!concertationRequired || concertationEnded)

/-! ## Art. 41 — special programmes -/

/-- Kinds of norm in a special programme. -/
inductive SpecialNorm
  | soilActions        -- permitted / conditioned / forbidden actions on occupation, use, transformation of soil
  | management         -- circulation, sport, behaviour affecting natural values
  | soilClassification
  | soilQualification
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 41 n.º 6 (vigor 1900-01-01). Norms that classify or qualify the use of soil are
null. -/
def art41_null : SpecialNorm → Bool
  | .soilClassification | .soilQualification => true
  | _ => false

/-- Source: DLR 18/2017/M [corpo] art. 41 n.º 2 (vigor 1900-01-01). Soil-action norms must be integrated in the
territorial plans; n.º 3: management norms may go into a regulation, if the programme allows it. -/
def art41_vehicle (n : SpecialNorm) (programmeAllowsRegulation : Bool) : String :=
  match n with
  | .soilActions => "plano territorial"
  | .management => if programmeAllowsRegulation then "regulamento próprio" else "programa"
  | _ => "nula"

/-- Source: DLR 18/2017/M [corpo] art. 41 n.º 4 (vigor 1900-01-01). The management regulation needs public
discussion and approval within 30 days of the programme's publication. -/
def art41_regulationOk (publicDiscussion : Bool) (approvedAfterDays : Nat) : Bool :=
  publicDiscussion && approvedAfterDays ≤ 30

/-! ## Arts. 44–47 — sectoral and special programmes -/

/-- Source: DLR 18/2017/M [corpo] art. 44 n.º 3 (vigor 1900-01-01). Opinions on the scope of the environmental
assessment: 20 days, otherwise not considered. -/
def art44_effect (issued : Option Nat) : OpinionEffect := opinionOrDisregard 20 issued

/-- Source: DLR 18/2017/M [corpo] art. 45 n.º 1 (vigor 1900-01-01). Opinions on a sectoral programme: 20 days, after
which the entity is deemed to have no objection. -/
def art45_n1_effect (issued : Option Nat) : OpinionEffect :=
  match issued with
  | some d => if d ≤ 20 then .considered else .deemedNoObjection
  | none => .deemedNoObjection

/-- Source: DLR 18/2017/M [corpo] art. 45 n.º 2 (vigor 1900-01-01). For a programme subject to AA, the scope and
proposal opinions are required iff the art. 44 n.º 1 consultation was not held. -/
def art45_n2_required (subjectToAA consultedUnder44 : Bool) : Bool := subjectToAA && !consultedUnder44

/-- Source: DLR 18/2017/M [corpo] art. 45 n.º 2 (vigor 1900-01-01). Those opinions: 20 days, otherwise not
considered. -/
def art45_n2_effect (issued : Option Nat) : OpinionEffect := opinionOrDisregard 20 issued

/-- Source: DLR 18/2017/M [corpo] art. 45 n.º 4 (vigor 1900-01-01). Special duty to give reasons when an opinion
invokes non-conformity with law or with programmes / plans. -/
def art45_specialReasons (invokesLaw invokesPlans : Bool) : Bool := invokesLaw || invokesPlans

/-- Source: DLR 18/2017/M [corpo] art. 46 n.º 2 (vigor 1900-01-01). The special-programme commission must include
maritime-space and port administration representatives when land-sea coordination is needed. -/
def art46_maritimeReps (needsLandSeaCoordination : Bool) : Bool := needsLandSeaCoordination

/-- Source: DLR 18/2017/M [corpo] art. 46 n.º 3 (vigor 1900-01-01). AA opinions required iff subject to AA and no
art. 44 n.º 1 consultation; 20 days, otherwise not considered. -/
def art46_n3_required (subjectToAA consultedUnder44 : Bool) : Bool := subjectToAA && !consultedUnder44

/-- Source: DLR 18/2017/M [corpo] art. 46 n.º 3 (vigor 1900-01-01). Effect of the timing of those opinions. -/
def art46_n3_effect (issued : Option Nat) : OpinionEffect := opinionOrDisregard 20 issued

/-- Source: DLR 18/2017/M [corpo] art. 46 n.º 9 (vigor 1900-01-01). Concertation meeting within 20 days of the
opinion, with the dissenting entities. -/
def art46_concertationOk (dissenters : Nat) (meetingDay : Option Nat) : Bool :=
  art34_concertationOk dissenters meetingDay

/-- Source: DLR 18/2017/M [corpo] art. 47 n.os 1-2 (vigor 1900-01-01). Public discussion of a sectoral or special
programme: notice 5 days in advance, at least 20 days. -/
def art47_ok (p : Discussion) : Bool := 5 ≤ p.noticeDays && 20 ≤ p.durationDays

/-- Source: DLR 18/2017/M [corpo] art. 47 n.º 1 (vigor 1900-01-01). Discussion opens once the opinions are issued
or the periods for them have run out. -/
def art47_mayOpen (elaborationDone opinionsIssued periodsRunOut : Bool) : Bool :=
  elaborationDone && (opinionsIssued || periodsRunOut)

/-- 45 n.º 1 and 45 n.º 2 treat the same late opinion differently. -/
theorem late_opinion_effects_differ :
    art45_n1_effect (some 25) = .deemedNoObjection ∧ art45_n2_effect (some 25) = .disregarded := by decide

/-- The regional programme needs three times the notice of sectoral/special programmes and a longer discussion:
a discussion valid for the regional programme is valid for them, not conversely. -/
theorem art35_stricter_than_art47 (p : Discussion) : art35_ok p = true → art47_ok p = true := by
  unfold art35_ok art47_ok; simp; omega

/-! ## Art. 52 — reclassification of rústico into urbano -/

/-- Inputs for a reclassification. -/
structure Reclassification where
  noAvailableUrbanArea : Bool
  provenNecessary : Bool
  urbanQualificationIndispensable : Bool
  /-- n.º 3 a) b) c) demonstrations present -/
  demoUnavailability : Bool
  demoInfrastructureImpact : Bool
  demoFinancialViability : Bool
  /-- n.º 2: contract fixing charges, deadline and redistribution -/
  contract : Bool
  deriving Repr

/-- Purpose of the reclassification (n.os 4, 6, 7). -/
inductive ReclassPurpose
  | general
  | infrastructureOnly             -- n.º 6
  | industrialContiguous           -- n.º 7 (contiguous to urban soil)
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 52 n.º 1 (vigor 2023-08-02). Exceptional: no available urban areas, proven
necessity, indispensability of urban qualification. -/
def art52_n1 (r : Reclassification) : Bool :=
  r.noAvailableUrbanArea && r.provenNecessary && r.urbanQualificationIndispensable

/-- Source: DLR 18/2017/M [corpo] art. 52 n.º 3 (vigor 2023-08-02). The three demonstrations a) to c). -/
def art52_n3 (r : Reclassification) : Bool :=
  r.demoUnavailability && r.demoInfrastructureImpact && r.demoFinancialViability

/-- Source: DLR 18/2017/M [corpo] art. 52 n.os 2, 4, 6, 7 (vigor 2023-08-02). Admissibility by purpose: general and
industrial cases need n.os 1 to 3 (incl. the contract); infrastructure-only needs n.os 1 and 3. -/
def art52_admissible (p : ReclassPurpose) (r : Reclassification) : Bool :=
  match p with
  | .general | .industrialContiguous => art52_n1 r && r.contract && art52_n3 r
  | .infrastructureOnly => art52_n1 r && art52_n3 r

/-- Source: DLR 18/2017/M [corpo] art. 52 n.os 4, 6, 7 (vigor 2023-08-02). Instrument: plano de pormenor with registry
effects in general, a territorial plan for n.os 6 and 7. -/
def art52_instrument : ReclassPurpose → String
  | .general => "plano de pormenor com efeitos registais"
  | .infrastructureOnly | .industrialContiguous => "plano territorial"

/-- Caducidade of the urban classification (n.º 10). -/
inductive Caducidade | noLapse | partialLapse | totalLapse
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 52 n.º 10 (vigor 2023-08-02). After the execution deadline, non-execution of
the planned operations causes automatic total or partial caducidade; `executed` = planned operations executed,
`planned` = number planned. -/
def art52_caducidade (deadlinePassed : Bool) (executed planned : Nat) : Caducidade :=
  if !deadlinePassed || planned ≤ executed then .noLapse
  else if executed = 0 then .totalLapse else .partialLapse

/-- Source: DLR 18/2017/M [corpo] art. 52 n.º 9 (vigor 2023-08-02). Adaptation of the PDM only after the deadline of
n.º 5 and once the planned operations are executed. -/
def art52_adaptationAllowed (deadlinePassed : Bool) (executed planned : Nat) : Bool :=
  deadlinePassed && planned ≤ executed

/-- Source: DLR 18/2017/M [corpo] art. 52 n.º 11 (vigor 2023-08-02). After caducidade the câmara must start the
alteration or revision within 60 days. -/
def art52_n11_ok (startedAfterDays : Nat) : Bool := startedAfterDays ≤ 60

/-- After the deadline, n.os 9 and 10 are exhaustive and exclusive: either the PDM may be adapted, or (part of) the
urban classification lapses. -/
theorem art52_n9_n10_complementary (e p : Nat) :
    (art52_adaptationAllowed true e p = true) ↔ (art52_caducidade true e p = .noLapse) := by
  unfold art52_adaptationAllowed art52_caducidade
  by_cases h : p ≤ e
  · simp [h]
  · have hp : ¬ p ≤ e := h
    by_cases h0 : e = 0 <;> simp [hp, h0]

/-- Infrastructure-only reclassification is admissible without the n.º 2 contract. -/
theorem art52_infra_no_contract :
    ∃ r : Reclassification, art52_admissible .infrastructureOnly r = true ∧
      art52_admissible .general r = false :=
  ⟨⟨true, true, true, true, true, true, false⟩, by decide⟩

/-! ## Arts. 62–74 — municipal plans -/

/-- Municipal plan types. -/
inductive PlanKind | pdm | pu | pp
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 62 n.º 2 (vigor 1900-01-01). The period for suggestions fixed by the
deliberation must be at least 15 days. -/
def art62_ok (suggestionDays : Nat) : Bool := 15 ≤ suggestionDays

/-- Source: DLR 18/2017/M [corpo] art. 63 n.os 1-2 (vigor 1900-01-01). PDM: always subject to AA; PU and PP only if
likely to have significant effects or framing projects subject to AIA / AIncA. -/
def art63_aaRequired (k : PlanKind) (significantEffects frameworkForAssessedProjects : Bool) : Bool :=
  match k with
  | .pdm => true
  | .pu | .pp => significantEffects || frameworkForAssessedProjects

/-- Source: DLR 18/2017/M [corpo] art. 63 n.º 6 (vigor 1900-01-01). Scope opinions: 20 days, otherwise not
considered. -/
def art63_effect (issued : Option Nat) : OpinionEffect := opinionOrDisregard 20 issued

/-- Source: DLR 18/2017/M [corpo] art. 66 n.º 5 (vigor 1900-01-01). The PDM commission is constituted within 15 days
of the câmara's request. -/
def art66_constitutionOk (constitutedAfterDays : Nat) : Bool := constitutedAfterDays ≤ 15

/-- Source: DLR 18/2017/M [corpo] art. 66 n.º 4 (vigor 1900-01-01). An entity represented for the interests at stake
may declare there is no ground for its representation, and then is not represented. -/
def art66_represented (interestAtStake declaredNoGround : Bool) : Bool := interestAtStake && !declaredNoGround

/-- Source: DLR 18/2017/M [corpo] art. 68 n.os 1-2 (vigor 1900-01-01). The commission's opinion: within 15 days,
addressing legal compliance (a) and conformity with territorial programmes (b); binding on the whole
administration. -/
def art68_ok (issuedAfterDays : Nat) (addressesLaw addressesProgrammes : Bool) : Bool :=
  issuedAfterDays ≤ 15 && addressesLaw && addressesProgrammes

/-- Source: DLR 18/2017/M [corpo] art. 69 n.os 1, 3 (vigor 1900-01-01). Concertation within 20 days of the opinion
with dissenting entities (PDM, and with adaptations PU / PP). -/
def art69_concertationOk (dissenters : Nat) (meetingDay : Option Nat) : Bool :=
  art34_concertationOk dissenters meetingDay

/-- Source: DLR 18/2017/M [corpo] art. 70 n.º 4 (vigor 1900-01-01). PU / PP follow-up (optional, n.º 1): the
direção regional forwards within 10 days; opinions due within 20 days of receipt. Returns the latest day (counted
from the câmara's submission) by which opinions are due, given the forwarding day, or `none` if forwarded late. -/
def art70_opinionsDue (forwardedAfterDays : Nat) : Option Nat :=
  if forwardedAfterDays ≤ 10 then some (forwardedAfterDays + 20) else none

/-- With timely forwarding, opinions are always due by day 30 after submission. -/
theorem art70_max_30 (f d : Nat) (h : art70_opinionsDue f = some d) : d ≤ 30 := by
  unfold art70_opinionsDue at h
  split at h <;> simp at h; omega

/-- Source: DLR 18/2017/M [corpo] art. 71 n.º 2 (vigor 1900-01-01). Public discussion of municipal plans: at least 5
days' notice; at least 30 days for PDM and 20 days for PU / PP. -/
def art71_ok (k : PlanKind) (p : Discussion) : Bool :=
  5 ≤ p.noticeDays && (match k with | .pdm => 30 | .pu | .pp => 20) ≤ p.durationDays

/-- Source: DLR 18/2017/M [corpo] art. 71 n.º 3 (vigor 1900-01-01). A reasoned written reply is owed to those who
invoke non-conformity with plans/projects (a), with law (b), injury to subjective rights (c), or another ground
("designadamente"). -/
def art71_replyOwed (a b c otherGround : Bool) : Bool := a || b || c || otherGround

/-- Source: DL 80/2015 [corpo] art. 89 n.º 2 (vigor 1900-01-01). National rule: at least five days' notice; at least
30 days for PDM and 20 days for PU / PP. -/
def national89_ok (k : PlanKind) (p : Discussion) : Bool :=
  5 ≤ p.noticeDays && (match k with | .pdm => 30 | .pu | .pp => 20) ≤ p.durationDays

theorem art71_equals_national (k : PlanKind) (p : Discussion) : art71_ok k p = national89_ok k p := rfl

/-- Source: DLR 18/2017/M [corpo] art. 73 n.º 2 (vigor 1900-01-01). On a PDM ratification request, the programme's
author gives a reasoned opinion within 15 days. -/
def art73_opinionOk (issuedAfterDays : Nat) : Bool := issuedAfterDays ≤ 15

/-- Source: DLR 18/2017/M [corpo] art. 73 n.os 1, 3, 4, 5 (vigor 1900-01-01). What a ratification revokes or alters
and the form it takes. -/
def art73_effectAndForm : PlanKind → String × String
  | .pdm => ("revoga ou altera o programa regional, setorial ou especial", "forma da aprovação do programa")
  | .pu | .pp => ("revoga as normas do PDM", "resolução do Conselho de Governo")

/-- Source: DLR 18/2017/M [corpo] art. 73 n.º 5 (vigor 1900-01-01). PU / PP ratification happens on request of the
câmara when incompatible with the PDM. -/
def art73_puppRatification (requestedByCamara incompatibleWithPDM : Bool) : Bool :=
  requestedByCamara && incompatibleWithPDM

/-- Source: DLR 18/2017/M [corpo] art. 74 n.º 1 (vigor 1900-01-01). Elaboration is concluded with approval by the
assembleia municipal, unless ratification is needed. -/
def art74_concluded (approved needsRatification ratified : Bool) : Bool :=
  approved && (!needsRatification || ratified)

/-- Source: DLR 18/2017/M [corpo] art. 74 n.º 2 (vigor 1900-01-01). Maximum days between approval and JORAM
publication. -/
def art74_maxDays : PlanKind → Nat
  | .pdm => 60
  | .pu => 30
  | .pp => 30

/-- Source: DLR 18/2017/M [corpo] art. 74 n.º 3 (vigor 1900-01-01). The periods are suspended while a ratification
(art. 73) is pending. -/
def art74_onTime (k : PlanKind) (elapsed ratificationDays : Nat) : Bool :=
  elapsed ≤ art74_maxDays k + ratificationDays

/-! ## Art. 78 — PDM content and direct application of reference indices -/

/-- Source: DLR 18/2017/M [corpo] art. 78 n.º 1 (vigor 1900-01-01). The PDM must establish the 18 items a) to r);
`items` lists which are present. -/
def art78_n1_complete (items : List Bool) : Bool := items.length == 18 && items.all id

/-- PDM reference parameters relevant to 78 n.º 2 b). -/
structure ReferenceIndices where
  definesUses : Bool
  definesHeight : Bool         -- altura das edificações ou altura das fachadas
  definesRoadAndParking : Bool
  deriving Repr

/-- Source: DLR 18/2017/M [corpo] art. 78 n.º 2 (vigor 1900-01-01). In a consolidated urban zone identified in the
PDM, its reference indices apply directly when five years have passed since the PDM entered into force without an
approved PU / PP (a) and the indices define uses, height and road / parking indicators (b). -/
def art78_directApplication (identifiedConsolidated : Bool) (pdmInForce today : Date)
    (puOrPpApproved : Bool) (ix : ReferenceIndices) : Bool :=
  identifiedConsolidated && decide (yearsAfter pdmInForce 5 ≤ today) && !puOrPpApproved &&
    ix.definesUses && ix.definesHeight && ix.definesRoadAndParking

/-! ## Arts. 94–101 — dynamics -/

/-- Grounds of alteração por adaptação. -/
inductive AdaptationGround | newLaw | newPlan | art52n9
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 94 n.os 1-3 (vigor 2023-08-02). Valid adaptation: a listed ground (for c, the
conditions of art. 52 n.º 9 hold), no autonomous planning decision, declaration within 60 days. -/
def art94_ok (g : AdaptationGround) (art52n9Holds autonomousDecision : Bool) (declaredAfterDays : Nat) : Bool :=
  (match g with | .art52n9 => art52n9Holds | _ => true) && !autonomousDecision && declaredAfterDays ≤ 60

/-- Source: DL 80/2015 [corpo] art. 121 n.º 3 (vigor 2025-01-29). National adaptation: declaration within 60 days, no
autonomous decision; ground c) is revoked. -/
def national121_ok (g : AdaptationGround) (autonomousDecision : Bool) (declaredAfterDays : Nat) : Bool :=
  g != .art52n9 && !autonomousDecision && declaredAfterDays ≤ 60

/-- Same deadline; the regional act keeps a ground the national one revoked. -/
theorem art94_vs_national (g : AdaptationGround) (a : Bool) (d : Nat) :
    national121_ok g a d = true → art94_ok g true a d = true := by
  cases g <;> cases a <;> simp [national121_ok, art94_ok]

/-- Source: DLR 18/2017/M [corpo] art. 95 n.º 1 (vigor 1900-01-01). Simplified alteration applies to plan alterations
needed by the end of a servidão / restriction of public utility or by desafetação from the public domain. -/
def art95_applies (servitudeEnded desafetacao : Bool) : Bool := servitudeEnded || desafetacao

/-- Source: DLR 18/2017/M [corpo] art. 95 n.os 3, 4, 6 (vigor 1900-01-01). Deliberation within 60 days of the
cessation, consultation of at least 10 days, non-binding opinion of the direção regional within 15 days of receipt. -/
def art95_timelineOk (deliberationAfterDays consultationDays : Nat) : Bool :=
  deliberationAfterDays ≤ 60 && 10 ≤ consultationDays

/-- Source: DLR 18/2017/M [corpo] art. 95 n.º 6 (vigor 1900-01-01). The direção regional's opinion is due within 15
days; it is not binding, so approval (n.º 7) does not depend on its content. -/
def art95_opinionOnTime (issuedAfterDays : Nat) : Bool := issuedAfterDays ≤ 15

/-- Source: DLR 18/2017/M [corpo] art. 98 n.os 1, 4 (vigor 1900-01-01). Alterations are subject to AA only if likely
to have significant effects; opinions within 20 days, otherwise not considered. -/
def art98_aaRequired (significantEffects : Bool) : Bool := significantEffects

/-- Source: DLR 18/2017/M [corpo] art. 98 n.º 4 (vigor 1900-01-01). Effect of the timing of the opinions. -/
def art98_effect (issued : Option Nat) : OpinionEffect := opinionOrDisregard 20 issued

/-- Revision grounds of 99 n.º 3. -/
inductive RevisionGround | evolution | suspension
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 99 n.os 3-4, 6 (vigor 1900-01-01). Revision on ground a) only after three years
from entry into force; ground b) at any time. Also for sectoral and special programmes (n.º 6). -/
def art99_allowed (g : RevisionGround) (inForce today : Date) : Bool :=
  match g with
  | .evolution => decide (yearsAfter inForce 3 ≤ today)
  | .suspension => true

/-- Source: DL 80/2015 [corpo] art. 124 n.os 2-3 (vigor 1900-01-01). National: same three-year bar on ground a). -/
def national124_allowed (g : RevisionGround) (inForce today : Date) : Bool :=
  match g with
  | .evolution => decide (yearsAfter inForce 3 ≤ today)
  | .suspension => true

theorem art99_equals_national (g : RevisionGround) (a b : Date) :
    art99_allowed g a b = national124_allowed g a b := rfl

/-- No evolution-based revision during the first three years (counted by year). -/
theorem art99_bar (a b : Date) (hb : b.valid = true) (h : b.y < a.y + 3) :
    art99_allowed .evolution a b = false := by
  have hm : b.m ≤ 12 ∧ b.d ≤ 31 := by
    simp [Date.valid, Date.daysInMonth] at hb
    obtain ⟨⟨⟨_, h1⟩, _⟩, h2⟩ := hb
    refine ⟨h1, ?_⟩
    split at h2 <;> (try split at h2) <;> omega
  show decide (Date.key (yearsAfter a 3) ≤ Date.key b) = false
  simp only [decide_eq_false_iff_not, Date.key, yearsAfter]
  omega

/-- How a municipal plan suspension is determined. -/
inductive SuspensionPath | governmentResolution | municipalAssembly
  deriving DecidableEq, Repr

/-- Source: DLR 18/2017/M [corpo] art. 101 n.os 4-5 (vigor 2023-08-02). The direção regional's opinion is due within
an improrrogável 20 days; no opinion in time counts as favourable. -/
def art101_opinionFavourable (issued : Option (Nat × Bool)) : Bool :=
  match issued with
  | some (d, fav) => if d ≤ 20 then fav else true
  | none => true

/-- Source: DLR 18/2017/M [corpo] art. 101 n.os 1, 7 (vigor 2023-08-02). Path a): Conselho de Governo resolution in
exceptional cases of regional interest after hearing the câmaras. Path b): assembleia deliberation on the câmara's
proposal, exceptional circumstances, ratified by the Governo Regional, with preventive measures and a plan
procedure opened. -/
def art101_valid (p : SuspensionPath) (exceptional heardOrProposed decided ratified preventiveAndProcedure : Bool) :
    Bool :=
  match p with
  | .governmentResolution => exceptional && heardOrProposed && decided
  | .municipalAssembly => exceptional && heardOrProposed && decided && ratified && preventiveAndProcedure

/-- Source: DL 80/2015 [corpo] art. 126 n.os 1 b), 7 (vigor 1900-01-01). National path b): deliberation of the
assembleia municipal on the câmara's proposal, with preventive measures and procedure; no ratification. -/
def national126_b_valid (exceptional proposed decided preventiveAndProcedure : Bool) : Bool :=
  exceptional && proposed && decided && preventiveAndProcedure

/-- The regional path b) implies the national one, but not conversely (ratification). -/
theorem art101_stricter_than_national :
    (∀ e h d r m : Bool, art101_valid .municipalAssembly e h d r m = true → national126_b_valid e h d m = true) ∧
    national126_b_valid true true true true = true ∧ art101_valid .municipalAssembly true true true false true = false :=
  by decide

/-- A silent direção regional cannot block a suspension. -/
theorem art101_silence_favourable : art101_opinionFavourable none = true ∧
    ∀ d, 20 < d → art101_opinionFavourable (some (d, false)) = true := by
  refine ⟨rfl, fun d h => ?_⟩
  simp [art101_opinionFavourable]; omega

end Law.Acts.DLR_18_2017_M.P013
