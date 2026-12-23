import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Ambiente

/-!
# DL 119/2019 (regime jurídico de produção de água para reutilização, ApR), batch 007

## Articles formalized ([decreto])
* 11: procedure for production / use licences: 10-day completeness check with a single request for elements
  (n.º 3) *or* an instructory conference (n.º 4); binding opinions (health delegate always, regional agriculture
  directorate for agricultural/forest irrigation, n.º 5); 3-day consultation deadline from receipt of the request
  or of the extra elements (n.º 6); 10-day opinions (n.º 7); 10-day notification and 15-day caução on pain of
  caducidade (n.º 9); licence sent only after the caução (n.º 10).
* 12: compulsory caução, deposit or bank guarantee, guarantee pays up to the caução value, value from annex VIII
  (parameter), release within six months after the licence ceases if no liabilities remain.
* 13: 10-year maximum term, use licence term ≤ production licence term, renewal request "no prazo de seis meses
  antes do respetivo termo" (two readings), renewal subject to conditions being kept.
* 13-B: comunicação prévia com prazo (CPP): start after 20 days of silence, unfavourable pronouncement within the
  20 days extinguishes the procedure, resubmission reusing the elements within one year; required elements.
* 13-C: 10-year CPP permission, automatic renewal by equal periods unless altered circumstances / non-renewal
  request; use permission capped by the associated production licence.
* 14: transfer routes (with the business, controlling stake, prior authorisation, inheritance), 30-day minimum
  notice, 15-day authorisation decision, six-month window to declare caducidade after inheritance, nullity when
  the requirements are not kept.
* 15: revision grounds, revocation grounds (incl. non-start within one year, two consecutive idle years, missing
  caução), 10-day hearing, caducidade grounds, caução release on total revocation via art. 12 n.º 5.
* 18: conformity: no sample above the parametric value by more than 75 %, and non-conforming samples within the
  annex III limit (parameter); the applicable standard (licence, CPP express answer, or art. 16 n.º 3 a) on silence).
* 19: composite 24-h samples, hourly maximum intervals from 1000 m³/day, spot samples for microbiological / VOC
  parameters and (admissibly) at the application point; APA override (n.º 4); periodicity from annex IV (parameter).
* 20: daily volume monitoring, meter from 500 m³/day, who characterises quality in each regime.
* 21: road transport document, meter for conduit / collector transport, biennial register, retention "por um prazo
  máximo de cinco anos".
* 22: immediate suspension of supply on anomalies, 24-hour communication.
* 24: classification of the offences (muito grave / grave / leve) into the Lei 50/2006 frames of
  `Law.Coimas.Ambiente`, negligence punishable, publicity only for muito grave / grave when the coima exceeds half
  the abstract maximum.
* 27: ERSAR's one-year deadline (from entry into force, art. 33). 29: paper / existing-systems fallback (n.º 1),
  electronic follow-up (n.º 2), 60-day deadline for APA's risk guide (n.º 3).

## Modelling choices
* Periods in days are computed by a counting convention `endOf s n` (last day of an `n`-day period triggered on
  day number `s`), left as a parameter: the act does not state it (e.g. `Law.Prazos.cpaEnd` may be plugged in).
  "antecedência mínima de 30 dias" is calendar days on day numbers. Months / years use `Law.Prazos.addMonths`.
* Entry into force 2019-08-22: art. 33 ("no dia seguinte ao da sua publicação"), publication 2019-08-21 (DB header).
* Annex tables (III limits, IV periodicity, VIII caução value) are not in this batch: they are parameters.
* Art. 18: sample values and parametric values in a common integer unit; "excede … em mais de 75 %" is
  `100 * v > 175 * vp`.
* Art. 13 n.º 3 reading A: request within the six months before the term; reading B: at least six months before.
  They share a single day (`renewal_readings_overlap`): 1 December 2029 for a term on 1 June 2030,
  and 28 February 2030 for one on 31 August 2030;
  `renewal_readings_differ` has a request that only A accepts and one that only B does.
* Art. 13-B: a pronouncement after the 20 days does not extinguish the procedure (`late_unfavourable_no_effect`).
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## FINDINGS
* `cedencia_literal_punishes_lawful_cpp_supply`, `cedencia_readings_differ_iff`: depends on the
  reading. Art. 24 n.º 2 a) makes a grave offence of «A cedência de ApR a utilizadores sem licença»,
  while n.º 1 a) says «sem licença ou sem a prestação de comunicação prévia com prazo, nos casos
  previstos no artigo 13.º-A».
  - «licença» has its defined sense (art. 3 k)), which is not the CPP (art. 3 g)): a licensed
    centralised producer who supplies a user operating lawfully under the CPP of art. 13-A n.º 1
    (e.g. golf course irrigation) commits a grave offence by a lawful supply;
  - «sem licença» means without the title that the use requires, and whoever made the CPP has it:
    that supply is not an offence. No defect.

## Notes (not findings)
* Art. 21 n.º 3 keeps "os documentos de transporte referidos no número anterior", but transport documents are in
  n.º 1 (n.º 2 is about conduits): wrong cross-reference, the object is still identifiable. The retention period is
  a *maximum* ("prazo máximo de cinco anos"), so the text sets no minimum retention (`retentionOk`).
  Art. 21 n.ºs 2 and 4 repeat the same meter duty for conduits and collectors.
* Art. 19 n.º 4 refers to "o número anterior" though it plainly overrides n.ºs 1–3; modelled as overriding all.
* Art. 13-C n.º 2 caps the CPP *use* permission by the associated production licence; for decentralised CPP
  production (art. 13-A n.º 2) there is no production licence and the cap has no object (`none` = no cap).
* Art. 14 n.º 5 gives APA six months to declare caducidade after inheritance; art. 15 n.º 6 c) states caducidade
  "com a morte" subject to the same verification, without a period: read together (the six months apply).
* Art. 11 n.º 7 does not say from when the 10 days run: taken from the consultation.
* Arts. 27 and 29 n.º 3 deadlines have expired by the DB snapshot (`ersar_deadline_spent`, `guide_deadline_spent`).

## Left out
* Contents of annexes III, IV, V, VII, VII-A, VIII, IX; LUA elements; CPA conference procedure (art. 11 n.º 8);
  art. 24 n.º 6 split (art. 73 LQCOA, in `Law.Coimas.Ambiente`).
-/

namespace Law.Acts.DL_119_2019.P007

open Law Law.Prazos Law.Coimas.Ambiente

/-- Counting convention: `endOf s n` is the last day (day number) of an `n`-day period triggered on day `s`. -/
abbrev Counter := Nat → Nat → Nat

/-! ## Art. 11 — procedure -/

inductive Screening | none | request | conference deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 11 n.ºs 3–4 (vigor 2023-03-01): within 10 days of the application APA either
requests elements "por uma única vez" or convenes an instructory conference (alternative), or does neither. -/
def screeningOk (endOf : Counter) (submitted : Nat) (s : Screening) (actDay requests : Nat) : Bool :=
  match s with
  | .none => requests == 0
  | .request => actDay ≤ endOf submitted 10 && requests == 1
  | .conference => actDay ≤ endOf submitted 10 && requests ≤ 1

inductive Opinion | healthDelegate | regionalAgriculture deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 11 n.º 5 (vigor 2023-03-01): binding opinions: regional health delegate
always; regional agriculture directorate also for agricultural or forest irrigation. -/
def requiredOpinions (agriForestIrrigation : Bool) : List Opinion :=
  if agriForestIrrigation then [.healthDelegate, .regionalAgriculture] else [.healthDelegate]

/-- Source: DL 119/2019 [decreto] art. 11 n.º 6 (vigor 2023-03-01): consultations within 3 days of receipt of the
application, or of the additional elements of n.ºs 3–4 when requested. -/
def consultDeadline (endOf : Counter) (received : Nat) (extraElements : Option Nat) : Nat :=
  endOf (extraElements.getD received) 3

/-- Source: DL 119/2019 [decreto] art. 11 n.º 7 (vigor 2023-03-01): opinions within 10 days (from consultation). -/
def opinionDeadline (endOf : Counter) (consulted : Nat) : Nat := endOf consulted 10

inductive Outcome11 | licenceSent | procedureLapsed | pending deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 11 n.ºs 9–10 (vigor 2023-03-01): after a favourable decision APA notifies
within 10 days; the caução must be given within 15 days "sob pena de caducidade do procedimento"; the licence is sent
after the caução. `notified` must be ≤ `endOf decision 10` (`notifyOk`). -/
def notifyOk (endOf : Counter) (decision notified : Nat) : Bool := notified ≤ endOf decision 10

def afterFavourable (endOf : Counter) (notified : Nat) (caucaoDay : Option Nat) (today : Nat) : Outcome11 :=
  match caucaoDay with
  | some c => if c ≤ endOf notified 15 then .licenceSent else .procedureLapsed
  | none => if today ≤ endOf notified 15 then .pending else .procedureLapsed

theorem licence_needs_timely_caucao (endOf : Counter) (n : Nat) (c : Option Nat) (t : Nat)
    (h : afterFavourable endOf n c t = .licenceSent) : ∃ d, c = some d ∧ d ≤ endOf n 15 := by
  cases c with
  | none =>
    simp only [afterFavourable] at h
    by_cases ht : t ≤ endOf n 15 <;> simp [ht] at h
  | some d =>
    simp only [afterFavourable] at h
    by_cases hd : d ≤ endOf n 15
    · exact ⟨d, rfl, hd⟩
    · simp [hd] at h

/-! ## Art. 12 — caução -/

inductive CaucaoForm | deposit | bankGuarantee deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 12 n.ºs 1–4 (vigor 1900-01-01): caução compulsory, by deposit or bank
guarantee in favour of APA; a guarantee pays immediately up to the caução value; the value is given by annex VIII as
a function of the volume and risk factors (parameter `annexVIII`). -/
def caucaoValue (annexVIII : Nat → Nat → Nat) (volume riskFactor : Nat) : Nat := annexVIII volume riskFactor

def guaranteePays (caucao claim : Nat) : Nat := min claim caucao

/-- Source: DL 119/2019 [decreto] art. 12 n.º 5 (vigor 1900-01-01): release "até seis meses após a cessação de
vigência" of the licence if no liabilities of the holder exist "a essa data" (input). `none` = no release due. -/
def releaseBy (licenceCeased : Date) (liabilities : Bool) : Option Date :=
  if liabilities then none else some (addMonths licenceCeased 6)

/-! ## Art. 13 — term and renewal of licences -/

/-- Source: DL 119/2019 [decreto] art. 13 n.ºs 1–2 (vigor 1900-01-01): term at most 10 years; a use licence may not
outlast the associated production licence. -/
def termOk (issued expiry : Date) : Bool := expiry.toDays ≤ (addMonths issued 120).toDays

def useTermOk (useExpiry prodExpiry : Date) : Bool := useExpiry.toDays ≤ prodExpiry.toDays

/-- Source: DL 119/2019 [decreto] art. 13 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back, reading A: renewal requested within the six months before the
term. -/
def renewalTimelyA (req term : Date) : Bool :=
  (mesesAntes term 6).toDays ≤ req.toDays && req.toDays < term.toDays

/-- Source: DL 119/2019 [decreto] art. 13 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back, reading B: at least six months before the term. -/
def renewalTimelyB (req term : Date) : Bool := req.toDays ≤ (mesesAntes term 6).toDays

/-- Request on 31 August for a term on 28 February: the last day was 28 August. -/
example : renewalTimelyB ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: DL 119/2019 [decreto] art. 13 n.º 3 (vigor 1900-01-01): renewal depends on the conditions of grant being
kept (possibly after a new risk assessment, input). -/
def renewalGranted (timely conditionsKept : Bool) : Bool := timely && conditionsKept

/-- A request of the two years before the term is timely under both readings on a single day: 1
December 2029 for a term on 1 June 2030, and 28 February 2030 for one on 31 August. -/
theorem renewal_readings_overlap :
    ((List.range 730).all fun n =>
      let r := Date.ofDays ((⟨2030, 6, 1⟩ : Date).toDays - n)
      (renewalTimelyA r ⟨2030, 6, 1⟩ && renewalTimelyB r ⟨2030, 6, 1⟩) ==
        decide (r = ⟨2029, 12, 1⟩)) = true ∧
    ((List.range 730).all fun n =>
      let r := Date.ofDays ((⟨2030, 8, 31⟩ : Date).toDays - n)
      (renewalTimelyA r ⟨2030, 8, 31⟩ && renewalTimelyB r ⟨2030, 8, 31⟩) ==
        decide (r = ⟨2030, 2, 28⟩)) = true := by
  decide +kernel

/-- A request one month before the term is timely only under A; one a year before only under B. -/
theorem renewal_readings_differ :
    renewalTimelyA ⟨2030, 5, 1⟩ ⟨2030, 6, 1⟩ = true ∧ renewalTimelyB ⟨2030, 5, 1⟩ ⟨2030, 6, 1⟩ = false ∧
    renewalTimelyA ⟨2029, 6, 1⟩ ⟨2030, 6, 1⟩ = false ∧ renewalTimelyB ⟨2029, 6, 1⟩ ⟨2030, 6, 1⟩ = true := by
  decide

/-! ## Arts. 13-A (context), 13-B, 13-C — comunicação prévia com prazo -/

/-- Source: DL 119/2019 [decreto] art. 13-A n.º 1 (vigor 1900-01-01): use of ApR from a centralised system with a
production licence is under the CPP in cases a)–i) (street washing, … garden irrigation; `listedUse`). -/
def cppUseRegime (centralisedLicensedProducer listedUse : Bool) : Bool := centralisedLicensedProducer && listedUse

inductive CppState | waiting | mayStart | extinguished deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 13-B n.ºs 1, 4, 5 (vigor 1900-01-01): activity may start if APA does not
pronounce within 20 days of delivery; an unfavourable pronouncement within the 20 days extinguishes the procedure. -/
def cppState (endOf : Counter) (delivered today : Nat) (unfavourable : Option Nat) : CppState :=
  match unfavourable with
  | some d =>
    if d ≤ endOf delivered 20 && d ≤ today then .extinguished
    else if endOf delivered 20 < today then .mayStart else .waiting
  | none => if endOf delivered 20 < today then .mayStart else .waiting

theorem late_unfavourable_no_effect (endOf : Counter) (s t d : Nat) (hd : endOf s 20 < d) :
    cppState endOf s t (some d) = cppState endOf s t none := by
  unfold cppState
  have : (decide (d ≤ endOf s 20) && decide (d ≤ t)) = false := by simp; omega
  simp only [this]; rfl

/-- Source: DL 119/2019 [decreto] art. 13-B n.ºs 2–3 (vigor 1900-01-01): the CPP is complete with the annex VII-A
elements and the annex IX termo de responsabilidade. -/
def cppComplete (annexVIIA termoIX : Bool) : Bool := annexVIIA && termoIX

/-- Source: DL 119/2019 [decreto] art. 13-B n.º 5 (vigor 1900-01-01): new CPP reusing the elements within one year
of notification of the extinction. -/
def resubmitReuseOk (notified resubmitted : Date) : Bool :=
  resubmitted.toDays ≤ (addMonths notified 12).toDays

/-- Source: DL 119/2019 [decreto] art. 13-C n.º 1 (vigor 1900-01-01): 10-year validity, renewed automatically for
equal periods unless APA finds altered circumstances or the holder asks for non-renewal. -/
def cppRenews (alteredCircumstances nonRenewalRequested : Bool) : Bool :=
  !alteredCircumstances && !nonRenewalRequested

def cppExpiry (start : Date) (renewals : Nat) : Date := addMonths start (120 * (renewals + 1))

/-- Source: DL 119/2019 [decreto] art. 13-C n.º 2 (vigor 1900-01-01): the CPP use permission may not outlast the
associated production licence (`none`: no production licence, no cap). Day numbers. -/
def cppEffectiveEnd (cppEnd : Nat) (prodLicenceEnd : Option Nat) : Nat :=
  match prodLicenceEnd with
  | some p => min cppEnd p
  | none => cppEnd

theorem cpp_end_le_prod (c p : Nat) : cppEffectiveEnd c (some p) ≤ p := Nat.min_le_right c p

/-! ## Art. 14 — transfer -/

inductive Route | withBusiness | controllingStake | authorisation | inheritance deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 14 n.ºs 1–4, 7 (vigor 1900-01-01): transfer with the business or of a
controlling stake needs a request ≥ 30 days before effect; transfer by authorisation is effective only after APA's
notification ≥ 30 days before effect; inheritance is automatic; without the requirements kept the act is null. -/
def transferEffective (r : Route) (requirementsKept : Bool) (filedOrNotified effect : Nat) : Bool :=
  requirementsKept &&
    match r with
    | .inheritance => true
    | _ => filedOrNotified + 30 ≤ effect

/-- Source: DL 119/2019 [decreto] art. 14 n.º 6 (vigor 1900-01-01): authorisation decided within 15 days. -/
def authorisationDeadline (endOf : Counter) (filed : Nat) : Nat := endOf filed 15

/-- Source: DL 119/2019 [decreto] art. 14 n.º 5 (vigor 1900-01-01): after inheritance APA may declare caducidade
within six months, if conditions no longer hold or the new holder offers no guarantees. -/
def heirCaducityOk (transmission declared : Date) (conditionsLost noGuarantees : Bool) : Bool :=
  declared.toDays ≤ (addMonths transmission 6).toDays && (conditionsLost || noGuarantees)

/-! ## Art. 15 — revision, revocation, caducidade -/

/-- Source: DL 119/2019 [decreto] art. 15 n.º 1 a)–e) (vigor 1900-01-01): grounds for revision by APA. -/
def revisable (circumstances bat compositionChange planning forceMajeure : Bool) : Bool :=
  circumstances || bat || compositionChange || planning || forceMajeure

/-- Source: DL 119/2019 [decreto] art. 15 n.º 2 b) (vigor 1900-01-01): not started within one year of issue. -/
def notStartedInYear (issued : Date) (started : Option Date) (today : Date) : Bool :=
  match started with
  | some s => (addMonths issued 12).toDays < s.toDays
  | none => (addMonths issued 12).toDays < today.toDays

/-- Source: DL 119/2019 [decreto] art. 15 n.º 2 b) (vigor 1900-01-01): no production/use for two consecutive years. -/
def idleTwoYears (lastActivity today : Date) : Bool := (addMonths lastActivity 24).toDays ≤ today.toDays

/-- Source: DL 119/2019 [decreto] art. 15 n.º 2 a)–e) (vigor 1900-01-01): grounds of total or partial revocation. -/
def revocable (breach notStarted idle naturalRisk revisionUnviable noCaucao : Bool) : Bool :=
  breach || notStarted || idle || naturalRisk || revisionUnviable || noCaucao

/-- Source: DL 119/2019 [decreto] art. 15 n.º 3 (vigor 1900-01-01): hearing of the holder within 10 days. -/
def hearingDeadline (endOf : Counter) (notified : Nat) : Nat := endOf notified 10

/-- Source: DL 119/2019 [decreto] art. 15 n.º 5 (vigor 1900-01-01): on total revocation the caução is released under
art. 12 n.º 5. -/
def releaseOnTotalRevocation (revokedOn : Date) (liabilities : Bool) : Option Date := releaseBy revokedOn liabilities

/-- Source: DL 119/2019 [decreto] art. 15 n.º 6 a)–d) (vigor 1900-01-01): caducidade on expiry, extinction of the
legal person, death without conditions for transfer (art. 14), insolvency. -/
def lapses (expired legalPersonExtinct deathNoTransfer insolvency : Bool) : Bool :=
  expired || legalPersonExtinct || deathNoTransfer || insolvency

/-! ## Art. 18 — conformity -/

inductive StdSource | licence | cppExpress | cppSilence deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 18 proémio (vigor 2023-03-01): the parametric value is that of the licence,
of the CPP express answer, or, on silence, that of art. 16 n.º 3 a) (input `annexIUpper`). -/
def standardFor (s : StdSource) (licenceStd expressStd annexIUpper : Nat) : Nat :=
  match s with
  | .licence => licenceStd
  | .cppExpress => expressStd
  | .cppSilence => annexIUpper

def within75 (vp v : Nat) : Bool := 100 * v ≤ 175 * vp

def nonConforming (vp : Nat) (samples : List Nat) : Nat := (samples.filter (fun v => vp < v)).length

/-- Source: DL 119/2019 [decreto] art. 18 a)–b) (vigor 2023-03-01): per parameter, no sample exceeds the parametric
value by more than 75 %, and the annual number of non-conforming samples is within annex III (`lim`, by number of
samples). -/
def paramConforms (lim : Nat → Nat) (vp : Nat) (samples : List Nat) : Bool :=
  samples.all (within75 vp) && decide (nonConforming vp samples ≤ lim samples.length)

def conforms (lim : Nat → Nat) (ps : List (Nat × List Nat)) : Bool :=
  ps.all (fun p => paramConforms lim p.1 p.2)

/-- One sample above 175 % of the parametric value breaks conformity whatever annex III allows. -/
theorem one_gross_exceedance_fails (lim : Nat → Nat) (vp v : Nat) (s : List Nat)
    (hv : v ∈ s) (h : 175 * vp < 100 * v) : paramConforms lim vp s = false := by
  unfold paramConforms
  have : s.all (within75 vp) = false := by
    rw [List.all_eq_false]; exact ⟨v, hv, by unfold within75; simp; omega⟩
  simp [this]

/-! ## Art. 19 — sampling -/

inductive ParamKind | microbiological | voc | other deriving DecidableEq, Repr
inductive Point | beforeDelivery | application deriving DecidableEq, Repr
inductive Sample | composite24h | spot deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 19 n.ºs 1–4 (vigor 2023-03-01): composite 24-h samples; spot samples for
microbiological and VOC parameters; at the application point spot samples are admissible if composites are impossible
or the ApR was stored > 24 h; APA may impose other conditions (n.º 4). Returns the admissible sample types. -/
def admissibleSamples (k : ParamKind) (p : Point) (compositeImpossible : Bool) (storageHours : Nat)
    (apaOverride : Option (List Sample)) : List Sample :=
  match apaOverride with
  | some l => l
  | none =>
    if k != .other then [.spot]
    else if p == .application && (compositeImpossible || 24 < storageHours) then [.composite24h, .spot]
    else [.composite24h]

/-- Source: DL 119/2019 [decreto] art. 19 n.º 1 (vigor 2023-03-01): from 1000 m³/day, maximum collection interval of
one hour (minutes). -/
def maxIntervalMin (flowM3PerDay : Nat) : Option Nat := if 1000 ≤ flowM3PerDay then some 60 else none

/-- Source: DL 119/2019 [decreto] art. 19 n.º 6 (vigor 2023-03-01): periodicity from annex IV (parameter) unless the
licence or CPP outcome sets another. -/
def periodicity (annexIV : Nat → Nat) (titleSet : Option Nat) (key : Nat) : Nat := titleSet.getD (annexIV key)

/-! ## Art. 20 — monitoring -/

/-- Source: DL 119/2019 [decreto] art. 20 n.º 1 (vigor 2023-03-01): flow meter when volumes are ≥ 500 m³/day. -/
def meterRequired (flowM3PerDay : Nat) : Bool := 500 ≤ flowM3PerDay

theorem hourly_sampling_implies_meter (f : Nat) (h : (maxIntervalMin f).isSome) : meterRequired f = true := by
  unfold maxIntervalMin at h; unfold meterRequired
  split at h <;> simp_all; omega

inductive Regime | prodLicence | useLicence | cppProd | cppUse deriving DecidableEq, Repr
inductive Stage | untilDeliveryOrOwnUse | finalUse | production deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 20 n.ºs 2–4, 6 (vigor 2023-03-01): the holder/promoter characterises quality
up to the delivery point (production licence; own use: during final use), during production (CPP production), during
final use (CPP use; use licence after delivery). -/
def qualityStage : Regime → Stage
  | .prodLicence => .untilDeliveryOrOwnUse
  | .useLicence => .finalUse
  | .cppProd => .production
  | .cppUse => .finalUse

/-! ## Art. 21 — transport in decentralised systems -/

inductive Transport | road | conduit | collector deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 21 n.ºs 1, 2, 4 (vigor 2023-03-01): in decentralised industrial / symbiosis
systems road transport needs a transport document; conduit or collector transport needs a meter. -/
def transportDocRequired (inScope : Bool) (t : Transport) : Bool := inScope && t == .road
def transportMeterRequired (inScope : Bool) (t : Transport) : Bool := inScope && t != .road

/-- Source: DL 119/2019 [decreto] art. 21 n.º 3 (vigor 2023-03-01): register sent every two years; documents kept
"por um prazo máximo de cinco anos" (months; a maximum, no minimum). -/
def registerIntervalYears : Nat := 2
def retentionOk (keptMonths : Nat) : Bool := keptMonths ≤ 60

/-! ## Art. 22 — anomalies -/

/-- Source: DL 119/2019 [decreto] art. 22 n.ºs 1–2 (vigor 2023-03-01): supply suspended immediately while the
anomaly (actual or expected) lasts; communication to APA within 24 hours of occurrence (hours). -/
def supplyAllowed (anomaly : Bool) (regularityRestored : Bool) : Bool := !anomaly || regularityRestored
def reportDeadlineHour (occurredHour : Nat) : Nat := occurredHour + 24

/-! ## Art. 24 — contraordenações -/

inductive Offence
  | noTitle | barriers | otherSite | normative | monitoring | protectedReceiverMonitoring | methods
  | barrierIntegrity | exceptionalRestriction | termoIX
  | cedenciaUnlicensed | anomalyComm | receiverMonitoringOther | reportClassA | reportProtected | changeComm
  | transfer
  | reportOther | receiverReportOther
  deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 24 n.ºs 1–3 (vigor 1900-01-01): classification under the LQCOA. -/
def classOf : Offence → Grav
  | .noTitle | .barriers | .otherSite | .normative | .monitoring | .protectedReceiverMonitoring | .methods
  | .barrierIntegrity | .exceptionalRestriction | .termoIX => .mg
  | .cedenciaUnlicensed | .anomalyComm | .receiverMonitoringOther | .reportClassA | .reportProtected
  | .changeComm | .transfer => .grave
  | .reportOther | .receiverReportOther => .leve

/-- Source: DL 119/2019 [decreto] art. 24 n.ºs 1–4 (vigor 1900-01-01): frame of the LQCOA class; negligence
punishable (both `Cul`). -/
def frame (o : Offence) (w : Who) (c : Cul) : Frame := t15 (classOf o) w c

/-- Source: DL 119/2019 [decreto] art. 24 n.º 5 (vigor 1900-01-01): publicity possible for muito grave / grave
offences when the coima exceeds half of the abstract maximum. -/
def publicityAllowed (o : Offence) (w : Who) (c : Cul) (coima : Nat) : Bool :=
  classOf o != .leve && (frame o w c).hi < 2 * coima

theorem publicity_threshold_inside_frame (o : Offence) (w : Who) (c : Cul) (h : classOf o ≠ .leve) :
    2 * (frame o w c).lo < (frame o w c).hi := by
  unfold frame
  revert h
  cases classOf o <;> cases w <;> cases c <;> decide

inductive UserTitle | useLicence | cpp | none deriving DecidableEq, Repr

/-- Source: DL 119/2019 [decreto] art. 24 n.º 2 a) (vigor 1900-01-01): «cedência de ApR a utilizadores sem licença»,
literal reading ("licença" as defined in art. 3 k)). -/
def cedenciaLiteral (t : UserTitle) : Bool := t != .useLicence

/-- Purposive reading: only users with no title at all (neither licence nor CPP). -/
def cedenciaPurposive (t : UserTitle) : Bool := t == .none

/-- The two readings of «sem licença» differ only for the user with a CPP. -/
theorem cedencia_readings_differ_iff (t : UserTitle) :
    cedenciaLiteral t ≠ cedenciaPurposive t ↔ t = .cpp := by
  cases t <;> decide

/-- Finding that depends on the reading: if «licença» in art. 24 n.º 2 a) has the defined sense of
art. 3 k), supplying a CPP use that is lawful under art. 13-A n.º 1 (licensed centralised producer,
listed use) is a grave offence. No defect if it means the title that the use requires
(`cedenciaPurposive`). -/
theorem cedencia_literal_punishes_lawful_cpp_supply :
    cppUseRegime true true = true ∧ cedenciaLiteral .cpp = true ∧ classOf .cedenciaUnlicensed = .grave := by
  decide

/-! ## Arts. 27, 29 — transitional deadlines -/

/-- Source: DL 119/2019 [decreto] art. 33 (vigor 1900-01-01): in force the day after publication (2019-08-21). -/
def entryIntoForce : Date := ⟨2019, 8, 22⟩

/-- Source: DL 119/2019 [decreto] art. 27 (vigor 1900-01-01): ERSAR defines the indicators within one year. -/
def ersarDeadline : Date := addMonths entryIntoForce 12

/-- Source: DL 119/2019 [decreto] art. 29 n.º 3 (vigor 1900-01-01): APA's risk-assessment guide within 60 days of
entry into force (calendar days). -/
def guideDeadline : Date := entryIntoForce.addDays 60

/-- Source: DL 119/2019 [decreto] art. 29 n.ºs 1–2 (vigor 1900-01-01): without SILiAmb (or while unavailable) existing
systems or paper are used; after an electronic initial application, later communications are electronic. -/
def paperAllowed (siliambAvailable : Bool) : Bool := !siliambAvailable
def laterCommsElectronic (initialElectronic : Bool) : Bool := initialElectronic

theorem ersar_deadline_spent : ersarDeadline.toDays < snapshot.toDays := by decide
theorem guide_deadline_spent : guideDeadline.toDays < snapshot.toDays := by decide

end Law.Acts.DL_119_2019.P007
