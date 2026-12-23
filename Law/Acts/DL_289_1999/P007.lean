import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Frames

/-!
# DL 289/1999 (additives in animal feed), batch 007

## Articles formalized
* 7: community authorization procedure: one-year transmission deadline, 60-day check, 30-day agenda
  inscription, 320-day decision period and its interruption (n.ºs 5, 7, 8, 10, 11).
* 12: grounds for withdrawal of an authorization and the one-year sell-off period.
* 17, 18, 19: 10-year definitive authorization, provisional authorization of at most four years,
  10-year renewal, request at least one year before expiry, automatic extension.
* 20: data protection (10 years, start under n.º 1 a)/b), consent exception, 5-year protection of
  supplementary data and its extension under n.º 11).
* 22, 24, 25, 26: provisional authorizations (4 / 5 years) and the transitional calendar
  (1 Oct 1998, 1 Oct 1999, 30 Sep 2000, three years of reevaluation, 1 Oct 2003).
* 29, 30: annual publication by 30 November; classification of the list into chapters I-IV and their
  maximum durations.
* 31: 12 % humidity reference, cap on added + natural content, mixing prohibitions (n.ºs 4 and 5).
* 32: premix proportion of at least 0,2 % by weight; other conditions on incorporation.
* 38: mandatory label indications per additive type (n.ºs 2-8), bulk delivery (n.º 15), single
  earliest date (n.º 14), simplified pet-food mention up to 10 kg (n.º 16), complementary feed (n.º 17).
* 40: coima frame 50 000$00 to 750 000$00 / 9 000 000$00, subsidiarity to DL 28/84, negligence.
* 41: accessory sanctions, two-year maximum for b) onwards, destruction order (n.º 3).
* 42: distribution of the coima proceeds 10/10/20/60 %.

## Modelling choices and readings
* Durations in years and months use `Law.Prazos.addMonths` (CC 279 c)); day periods use `Date.addDays`.
* Facts left to judgment (compatibility of a mixture, "efeitos semelhantes", whether a coccidiostat also acts as
  an antibiotic, "razões não imputáveis", "legítimo pressupor") are `Bool` inputs.
* 7 n.º 11: "será interrompido" is read in two ways: suspension (the period stops while the information is
  pending and then continues) or interruption proper (a fresh 320-day period runs from the answer).
  `art7_readings_gap` shows the restart reading is later by exactly the days already elapsed before the request.
* 19 n.º 3: "pelo menos um ano antes da data em que caduca" is checked as
  `submitted ≤ mesesAntes expiry 12`.
* 20 n.º 1 b): "ou de 1 de Outubro de 1999, se esta data preceder a primeira" is read literally, with "esta
  data" = 1 Oct 1999 and "a primeira" = the first authorization: the period starts at the earlier date
  (`Reading.literal`). The alternative (`Reading.later`) starts at the later date. See Findings.
* 20 n.ºs 10-11: n.º 11 applies only to data for an alteration of the authorization conditions (flag); the
  extension makes the 5-year period end with the n.º 1 period, i.e. the end is the later of the two.
* 31 n.º 4 a): "não podem ser administrados nem no mesmo grupo nem entre os dois grupos" is read as forbidding
  any pair of additives drawn from {antibióticos, factores de crescimento}, including two of the same group.
* 32 n.º 2: 0,2 % = 200 milli-percent; weights in any common unit.
* 38: indications are listed as an enumeration; n.º 14 is a Prop on day numbers (declared date = earliest).
* 40: amounts in escudos as in the text. The law does not distinguish dolo from negligence, so RGCO
  art. 17 n.º 4 (imported `Law.Coimas.n4Allows`, read in this session: DL 433/1982 [corpo] art. 17) halves the
  maximum for negligence.
* 41 n.º 3: "não estejam aprovadas ... bem como não estejam registados" is read as two alternative grounds.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* 20 n.º 1 b): depends on the reading. For the additives not in chapters I to III of annex B, the 10
  years run from the first authorization, «ou de 1 de Outubro de 1999, se esta data preceder a
  primeira».
  - «esta data» is 1 October 1999: the period starts at the earlier date. For an additive first
    authorized from 1 October 2009 on, it has already ended, and n.º 1 gives no protection
    (`art20_literal_no_protection_after_2009`).
  - «esta data» is the date of the authorization: the period starts at the later date, and that
    additive has the full 10 years. No defect (`Reading.later`, `art20_readings_differ`).
  The directive that the act transposes is not in the DB.

## Notes (not findings)
* 18 n.º 2 and n.º 3 repeat the same four-year limit; 17 and 19 n.º 1 repeat the 10-year term.
* 24: the latest dossier date (30 Sep 2000) plus the three-year reevaluation ends before the 1 Oct 2003 cap
  (`art24_calendar_consistent`).
* 38 n.ºs 4 b) and 6 b) cover only "alimentos compostos" other than pet food, while n.º 5 b) covers all
  "alimentos diferentes"; non-compound feed with antioxidants or colorants has no mandatory indication.
* 38 n.º 16 covers preservatives but lists only the mentions «Corante», «Corado com», «Com antioxidante»
  (no «Conservante»): a drafting slip.
* 40: the maxima 750 000$00 and 9 000 000$00 are the RGCO general maxima (`art40_maxima_are_rgco`).
* 24-26 and the 1998-2003 dates are spent transitional rules; they are encoded as written.

## Left out
Art. 2 (definitions, triaged). Procedural duties without a decidable condition (7 n.ºs 1-4, 6, 9, 12, 13;
19 n.ºs 2, 4, 6; 20 n.ºs 6-8, 12-15; 24 n.º 3; 38 n.ºs 9-13, 18; 42 n.ºs 1-2).
-/

namespace Law.Acts.DL_289_1999.P007

open Law
open Law.Prazos (mesesAntes)

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Add whole years (CC 279 c) via `addMonths`). -/
def addYears (t : Date) (k : Nat) : Date := Law.Prazos.addMonths t (12 * k)

/-! ## Article 7 -/

/-- Source: DL 289/1999 [decreto] art. 7 n.º 5 (vigor 1900-01-01). The rapporteur transmits the request
"no prazo máximo de um ano a contar da data de apresentação do processo", "salvo recusa ou adiamento"
(then no deadline: `none`). -/
def art7TransmissionDeadline (submitted : Date) (refusedOrPostponed : Bool) : Option Date :=
  if refusedOrPostponed then none else some (addYears submitted 1)

/-- Source: DL 289/1999 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Each member state has 60 days from
transmission to check the dossier and send written observations. -/
def art7CheckDays : Nat := 60

/-- Source: DL 289/1999 [decreto] art. 7 n.º 8 (vigor 1900-01-01). If no objection was made within the
60 days, the Commission has 30 more days to inscribe the request on the Committee agenda; with an objection
the article sets no agenda deadline. -/
def art7AgendaDeadline (transmitted : Date) (objection : Bool) : Option Date :=
  if objection then none else some (transmitted.addDays (art7CheckDays + 30))

/-- Source: DL 289/1999 [decreto] art. 7 n.º 10 (vigor 1900-01-01). Decision within 320 days of inscription. -/
def art7DecisionDays : Nat := 320

/-- Source: DL 289/1999 [decreto] art. 7 n.º 11 (vigor 1900-01-01). Last day (day number) for the decision,
inscription on day `i`, complementary information requested on day `p` and supplied on day `r`
(`none` if no request). `restart = false`: suspension reading; `true`: fresh period from `r`. -/
def art7DecisionDay (i : Nat) (req : Option (Nat × Nat)) (restart : Bool) : Nat :=
  match req with
  | none => i + art7DecisionDays
  | some (p, r) => if restart then r + art7DecisionDays else i + art7DecisionDays + (r - p)

/-- The two readings of "interrompido" differ by exactly the days elapsed before the request. -/
theorem art7_readings_gap (i p r : Nat) (hip : i ≤ p) (hpr : p ≤ r) :
    art7DecisionDay i (some (p, r)) true = art7DecisionDay i (some (p, r)) false + (p - i) := by
  simp [art7DecisionDay, art7DecisionDays]; omega

/-! ## Article 12 -/

/-- Source: DL 289/1999 [decreto] art. 12 n.º 1 a)-e) (vigor 1900-01-01). Grounds on which the authorization
"será retirada"; ground a) (request of the person responsible) only for the antibiotic / coccidiostat /
growth-factor groups. -/
structure Art12Facts where
  bindingGroup : Bool          -- antibiotics, coccidiostats and other specific-effect substances, growth factors
  responsibleRequests : Bool   -- a)
  art6ConditionLost : Bool     -- b)
  standardSampleFailure : Bool -- c) not supplied when requested, or product differs from it
  referenceSampleFailure : Bool -- d)
  infoNotSuppliedInTime : Bool  -- e)

/-- Source: DL 289/1999 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Withdrawal is due iff a ground applies. -/
def art12MustWithdraw (f : Art12Facts) : Bool :=
  (f.bindingGroup && f.responsibleRequests) || f.art6ConditionLost || f.standardSampleFailure ||
    f.referenceSampleFailure || f.infoNotSuppliedInTime

/-- Source: DL 289/1999 [decreto] art. 12 n.º 2 (vigor 1900-01-01). After withdrawal the additive may stay
authorized for sell-off "durante o período máximo de um ano", if art. 6 b) and e) are still met. -/
def art12SellOffAllowed (withdrawal t : Date) (cond6b cond6e : Bool) : Bool :=
  cond6b && cond6e && decide (withdrawal ≤ t) && decide (t < addYears withdrawal 1)

/-! ## Articles 17, 18, 19 -/

/-- Source: DL 289/1999 [decreto] art. 17 (vigor 1900-01-01). Antibiotic/coccidiostat/growth-factor additives
meeting art. 6 and listed under art. 30 a) are authorized for 10 years from the effect of the definitive
authorization: the end date, if the conditions hold. -/
def art17AuthorizationEnd (effect : Date) (meetsArt6 listed30a : Bool) : Option Date :=
  if meetsArt6 && listed30a then some (addYears effect 10) else none

/-- Source: DL 289/1999 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Provisional authorization possible if
art. 6 b)-e) hold and it is "legítimo pressupor" that a) also holds. -/
def art18ProvisionalEligible (c6b c6c c6d c6e presumeA : Bool) : Bool :=
  c6b && c6c && c6d && c6e && presumeA

/-- Source: DL 289/1999 [decreto] art. 18 n.ºs 2-3 (vigor 1900-01-01). Provisional authorization: four
years from its effect (listed under art. 30 b)), never more. -/
def art18ProvisionalEnd (effect : Date) : Date := addYears effect 4

/-- Source: DL 289/1999 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Valid 10 years from the definitive
effect, renewable by 10-year periods: expiry after `renewals` renewals. -/
def art19Expiry (effect : Date) (renewals : Nat) : Date := addYears effect (10 * (renewals + 1))

/-- Source: DL 289/1999 [decreto] art. 19 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The renewal request reaches the Commission "pelo menos um ano
antes da data em que caduca a autorização". -/
def art19RenewalTimely (submitted expiry : Date) : Bool := decide (submitted ≤ mesesAntes expiry 12)

/-- Request on 29 February 2028 for 28 February 2029: the last day was 28 February 2028. -/
example : art19RenewalTimely ⟨2028, 2, 29⟩ ⟨2029, 2, 28⟩ = false := by decide

/-- Source: DL 289/1999 [decreto] art. 19 n.º 5 (vigor 1900-01-01). Authorized at `t`: before expiry, or
after it if a renewal was requested, the delay is not imputable to the holder and the Commission has not yet
decided (automatic extension until the decision). -/
def art19AuthorizedAt (expiry t : Date) (renewalRequested notImputable : Bool) (decision : Option Date) : Bool :=
  decide (t < expiry) ||
    (renewalRequested && notImputable &&
      match decision with
      | none => true
      | some d => decide (t < d))

/-! ## Article 20 -/

/-- The two readings of "se esta data preceder a primeira". -/
inductive Reading | literal | later
  deriving DecidableEq, Repr

/-- Source: DL 289/1999 [decreto] art. 20 n.º 1 a)-b) (vigor 1900-01-01). Start of the 10-year protection:
for additives of chapters I-III of annex B the first community authorization (a)); otherwise the first
authorization "ou de 1 de Outubro de 1999, se esta data preceder a primeira" (b). -/
def art20Start (rd : Reading) (annexB_I_III : Bool) (firstAuth : Date) : Date :=
  if annexB_I_III then firstAuth
  else
    let oct99 : Date := ⟨1999, 10, 1⟩
    match rd with
    | .literal => if oct99 < firstAuth then oct99 else firstAuth
    | .later => if oct99 < firstAuth then firstAuth else oct99

/-- Source: DL 289/1999 [decreto] art. 20 n.ºs 1-2 (vigor 1900-01-01). Data of the initial dossier are
protected at `t` (cannot be used for another applicant) during 10 years from the start, unless the applicant
agreed with the holder (n.º 2). -/
def art20Protected (rd : Reading) (annexB_I_III : Bool) (firstAuth t : Date) (agreement : Bool) : Bool :=
  !agreement && decide (art20Start rd annexB_I_III firstAuth ≤ t) &&
    decide (t < addYears (art20Start rd annexB_I_III firstAuth) 10)

/-- Source: DL 289/1999 [decreto] art. 20 n.ºs 10-11 (vigor 1900-01-01). End of the 5-year protection of
supplementary data from `event`; for alteration data (n.º 11) prolonged to end with the n.º 1 period. -/
def art20SupplementaryEnd (event n1End : Date) (alteration : Bool) : Date :=
  let e := addYears event 5
  if alteration && decide (e < n1End) then n1End else e

/-- With n.º 11 the alteration data stay protected at least as long as the initial dossier. -/
theorem art20_alteration_not_before_n1 (event n1End : Date) :
    n1End ≤ art20SupplementaryEnd event n1End true := by
  unfold art20SupplementaryEnd
  by_cases h : addYears event 5 < n1End
  · simp [h, date_le_iff]
  · simp only [h, decide_false, Bool.and_false, Bool.false_eq_true, if_false]
    rw [date_lt_iff] at h; rw [date_le_iff]; omega

/-- Finding that depends on the reading: if «esta data» in n.º 1 b) is 1 October 1999, an additive
outside chapters I-III of annex B first authorized from 1 October 2009 on is never protected. If it
is the date of the authorization, there is no defect (`art20_readings_differ`). -/
theorem art20_literal_no_protection_after_2009 (a t : Date) (agreement : Bool)
    (ha : (⟨2009, 10, 1⟩ : Date) ≤ a) (ht : a ≤ t) :
    art20Protected .literal false a t agreement = false := by
  have hs : art20Start .literal false a = ⟨1999, 10, 1⟩ := by
    simp only [art20Start, Bool.false_eq_true, if_false]
    have : (⟨1999, 10, 1⟩ : Date) < a := by
      rw [date_le_iff] at ha; rw [date_lt_iff]; simp only [Date.key] at ha ⊢; omega
    simp [this]
  have he : addYears ⟨1999, 10, 1⟩ 10 = ⟨2009, 10, 1⟩ := by decide
  simp only [art20Protected, hs, he]
  have : ¬ t < (⟨2009, 10, 1⟩ : Date) := by
    rw [date_le_iff] at ha ht; rw [date_lt_iff]; simp only [Date.key] at ha ht ⊢; omega
  simp [this]

/-- An additive authorized in 2012 is protected under the second reading and not under the first. -/
theorem art20_readings_differ :
    art20Protected .literal false ⟨2012, 1, 1⟩ ⟨2012, 1, 1⟩ false = false ∧
      art20Protected .later false ⟨2012, 1, 1⟩ ⟨2012, 1, 1⟩ false = true := by decide

/-! ## Articles 22, 26, 30 -/

/-- Source: DL 289/1999 [decreto] art. 30 b), d) (vigor 1900-01-01). Maximum provisional term in years:
"quatro ou cinco anos, no caso dos aditivos autorizados provisoriamente antes de 1 de Abril de 1998". -/
def art30MaxProvisionalYears (provisionalBefore1998_04_01 : Bool) : Nat :=
  if provisionalBefore1998_04_01 then 5 else 4

/-- Source: DL 289/1999 [decreto] art. 22 n.ºs 3 and 5 (vigor 1900-01-01). Latest end of a provisional
authorization of "other additives": four years from its effect (n.º 3); for those in annex II of Directive
70/524/CEE before 1 Apr 1998, five years from that inscription (n.º 5). -/
def art22ProvisionalEnd (effect : Date) (annexIIInscription : Option Date) : Date :=
  match annexIIInscription with
  | some d => if d < ⟨1998, 4, 1⟩ then addYears d 5 else addYears effect 4
  | none => addYears effect 4

/-- Source: DL 289/1999 [decreto] art. 26 n.ºs 1, 3 (vigor 1900-01-01). Antibiotic-type additives in annex II
before 1 Apr 1998 keep national provisional authorizations, at most five years from that inscription. -/
def art26ProvisionalEnd (annexIIInscription : Date) : Option Date :=
  if annexIIInscription < ⟨1998, 4, 1⟩ then some (addYears annexIIInscription 5) else none

/-- Art. 18 n.º 3, 22 n.ºs 3/5 and 26 n.º 3 agree with the art. 30 maxima. -/
theorem art30_matches_18_22_26 (e d : Date) :
    art18ProvisionalEnd e = addYears e (art30MaxProvisionalYears false) ∧
    (d < ⟨1998, 4, 1⟩ → art22ProvisionalEnd e (some d) = addYears d (art30MaxProvisionalYears true) ∧
      art26ProvisionalEnd d = some (addYears d (art30MaxProvisionalYears true))) := by
  refine ⟨rfl, fun h => ?_⟩
  simp [art22ProvisionalEnd, art26ProvisionalEnd, art30MaxProvisionalYears, h]

/-- Source: DL 289/1999 [decreto] art. 30 a)-d) (vigor 1900-01-01). Chapter of the annual list:
I binding/10 years, II binding/provisional, III other/no time limit, IV other/provisional. -/
def art30Chapter (bindsResponsible provisional : Bool) : Nat :=
  match bindsResponsible, provisional with
  | true, false => 1
  | true, true => 2
  | false, false => 3
  | false, true => 4

/-- Source: DL 289/1999 [decreto] art. 30 a)-d) (vigor 1900-01-01). Maximum duration in years by chapter
(`none` = "sem limite de tempo"). -/
def art30MaxYears (chapter : Nat) (provisionalBefore1998_04_01 : Bool) : Option Nat :=
  match chapter with
  | 1 => some 10
  | 3 => none
  | _ => some (art30MaxProvisionalYears provisionalBefore1998_04_01)

/-- Source: DL 289/1999 [decreto] art. 29 and art. 30 (vigor 1900-01-01). The lists of persons responsible
(art. 29) and of authorized additives (art. 30) are published "anualmente, até 30 de Novembro". -/
def art29_30PublishedOnTime (year : Nat) (d : Date) : Bool :=
  d.y == year && (d.m < 11 || (d.m == 11 && d.d ≤ 30))

/-! ## Articles 24, 25 (transitional calendar) -/

/-- Source: DL 289/1999 [decreto] art. 24 n.ºs 2, 4, 5, 6 (vigor 1900-01-01). The provisional
authorization of an additive of annex I before 1 Jan 1988 is withdrawn if the new request (with monograph and
identification sheet) was not sent before 1 Oct 1998, or the documents do not match, or the art. 7 dossier was
not presented by 30 Sep 2000. -/
def art24Withdrawn (request : Option Date) (documentsConform : Bool) (dossier : Option Date) : Bool :=
  let reqOk := match request with | some d => decide (d < ⟨1998, 10, 1⟩) | none => false
  let dosOk := match dossier with | some d => decide (d ≤ ⟨2000, 9, 30⟩) | none => false
  !(reqOk && documentsConform && dosOk)

/-- Source: DL 289/1999 [decreto] art. 24 n.ºs 7-8 (vigor 1900-01-01). Reevaluation within three years of
the dossier; the replacing 10-year authorization takes effect "o mais tardar, em 1 de Outubro de 2003". -/
def art24ReevaluationEnd (dossier : Date) : Date := addYears dossier 3
/-- Source: DL 289/1999 [decreto] art. 24 n.º 8 (vigor 1900-01-01). Latest effect of the replacement. -/
def art24LatestEffect : Date := ⟨2003, 10, 1⟩

/-- The latest timely dossier (30 Sep 2000) plus three years ends before the 2003 cap. -/
theorem art24_calendar_consistent : art24ReevaluationEnd ⟨2000, 9, 30⟩ < art24LatestEffect := by decide

/-- Source: DL 289/1999 [decreto] art. 25 n.ºs 2, 4 (vigor 1900-01-01). Additives of annex I after
31 Dec 1987: provisional authorization withdrawn unless the request was sent before 1 Oct 1998 with
conforming documents; otherwise replaced by a 10-year authorization effective at the latest on 1 Oct 1999. -/
def art25Outcome (request : Option Date) (documentsConform : Bool) : Option Date :=
  match request with
  | some d => if d < ⟨1998, 10, 1⟩ && documentsConform then some ⟨1999, 10, 1⟩ else none
  | none => none

/-- Source: DL 289/1999 [decreto] art. 26 n.ºs 4, 6 (vigor 1900-01-01). Same for annex II additives:
replaced by provisional binding authorizations effective at the latest on 1 Oct 1999 (list 30 b)). -/
def art26Outcome (request : Option Date) (documentsConform : Bool) : Option Date := art25Outcome request documentsConform

/-! ## Article 31 -/

/-- Source: DL 289/1999 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Maximum and minimum contents refer to
complete feed with 12 % moisture (milli-percent), unless the authorization says otherwise. -/
def art31ReferenceMoisture : Rate := 12000

/-- Source: DL 289/1999 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Added plus naturally present content
must not exceed the maximum (same unit, e.g. mg/kg at 12 % moisture). -/
def art31WithinMax (added natural maximum : Nat) : Bool := decide (added + natural ≤ maximum)

/-- Additive groups relevant to art. 31 n.ºs 4-5. -/
inductive Group | antibiotic | growthFactor | coccidiostat | microorganism | other
  deriving DecidableEq, Repr

/-- Judgment inputs for a pair of additives. -/
structure PairFacts where
  specificallyAuthorizedMixture : Bool  -- n.º 4 opening exception
  coccActsAsAntibioticSameCategory : Bool  -- n.º 4 b)
  similarEffects : Bool                   -- n.º 4 c)
  microorgRegulationAllows : Bool         -- n.º 5
  compatible : Bool                       -- n.º 3

def isAbGf : Group → Bool
  | .antibiotic | .growthFactor => true
  | _ => false

/-- Source: DL 289/1999 [decreto] art. 31 n.ºs 3, 4 a)-c), 5 (vigor 1900-01-01). Whether two additives may be
mixed in a premix or feed. -/
def art31PairAllowed (g h : Group) (f : PairFacts) : Bool :=
  let n4 :=
    f.specificallyAuthorizedMixture ||
      (!(isAbGf g && isAbGf h) &&
       !((g == .coccidiostat && isAbGf h || isAbGf g && h == .coccidiostat) &&
          f.coccActsAsAntibioticSameCategory) &&
       !(g == .coccidiostat && h == .coccidiostat && f.similarEffects))
  let medicated (x : Group) := isAbGf x || x == .coccidiostat
  let n5 := !((g == .microorganism && medicated h || medicated g && h == .microorganism) &&
              !f.microorgRegulationAllows)
  f.compatible && n4 && n5

/-- The n.º 4 specific-authorization exception does not lift the n.º 5 ban on microorganisms. -/
theorem art31_n5_not_lifted_by_n4 (g : Group) (hg : isAbGf g = true ∨ g = .coccidiostat) (f : PairFacts)
    (hf : f.microorgRegulationAllows = false) : art31PairAllowed g .microorganism f = false := by
  rcases hg with hg | hg
  · cases g <;> simp_all [art31PairAllowed, isAbGf]
  · subst hg; simp_all [art31PairAllowed, isAbGf]

/-! ## Article 32 -/

/-- Source: DL 289/1999 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Premixes are incorporated "numa
proporção pelo menos igual a 0,2% em peso" (200 milli-percent). -/
def art32MinPremixRate : Rate := 200

/-- Source: DL 289/1999 [decreto] art. 32 n.ºs 1-2 (vigor 1900-01-01). An annex A additive may go into a
compound feed only as a premix with a support, from an approved and listed establishment, at ≥ 0,2 %. -/
def art32IncorporationOk (premixWeight feedWeight : Nat) (asPremixWithSupport approvedListed : Bool) : Bool :=
  asPremixWithSupport && approvedListed &&
    decide ((premixWeight : Int) * 100000 ≥ art32MinPremixRate * feedWeight)

/-- Source: DL 289/1999 [decreto] art. 32 n.º 3 (vigor 1900-01-01). Administration other than through feed:
only for groups other than antibiotics, coccidiostats and growth factors, and if the regulation provides it. -/
def art32OtherAdministrationOk (g : Group) (regulationProvides : Bool) : Bool :=
  !(isAbGf g || g == .coccidiostat) && regulationProvides

/-- Source: DL 289/1999 [decreto] art. 32 n.º 4 (vigor 1900-01-01). Additives in feed materials only if
annex C or the authorization regulation expressly provides it. -/
def art32FeedMaterialOk (inAnnexC inRegulation : Bool) : Bool := inAnnexC || inRegulation

/-! ## Article 38 -/

inductive AdditiveKind | antibioticEtc | vitaminADE | antioxidant | preservative | colorant | enzyme | microorganism
  deriving DecidableEq, Repr

inductive Indication
  | specificName | activeContent | expiry | approvalNumber
  | mentionAntioxidant | mentionPreservative | mentionColorant
  | iubNumber | activityUnits | ecRegistration | strainId | depositNumber | cfuPerKg
  deriving DecidableEq, Repr

/-- Source: DL 289/1999 [decreto] art. 38 n.ºs 2-8 (vigor 1900-01-01). Mandatory indications by additive
type; `pet` = feed for companion animals, `compound` = compound feed (n.ºs 4 b) and 6 b) cover only compound
feed other than pet food; n.º 5 b) all other feed). The optional f) of n.ºs 7-8 is left out. -/
def art38Required (k : AdditiveKind) (pet compound : Bool) : List Indication :=
  match k with
  | .antibioticEtc => [.specificName, .activeContent, .expiry, .approvalNumber]
  | .vitaminADE => [.specificName, .activeContent, .expiry]
  | .antioxidant => if pet then [.mentionAntioxidant, .specificName] else if compound then [.specificName] else []
  | .preservative => if pet then [.mentionPreservative, .specificName] else [.specificName]
  | .colorant => if pet then [.mentionColorant, .specificName] else if compound then [.specificName] else []
  | .enzyme => [.specificName, .iubNumber, .activityUnits, .ecRegistration, .expiry]
  | .microorganism => [.strainId, .depositNumber, .cfuPerKg, .ecRegistration, .expiry]

/-- Source: DL 289/1999 [decreto] art. 38 n.º 14 (vigor 1900-01-01). A single declared date (day number) for
several additives must be the one "daquele que caducar primeiro". -/
def art38SingleDateOk (declared : Nat) (dates : List Nat) : Prop :=
  declared ∈ dates ∧ ∀ x ∈ dates, declared ≤ x

/-- Where the indications go. -/
inductive Placement | label | deliveryNote | buyerNotice
  deriving DecidableEq, Repr

/-- Source: DL 289/1999 [decreto] art. 38 n.º 15 (vigor 1900-01-01). Bulk or tanker deliveries: in the
delivery note, unless small quantities for final use (appropriate notice to the buyer suffices). -/
def art38Placement (bulk smallForFinalUse : Bool) : Placement :=
  if bulk then (if smallForFinalUse then .buyerNotice else .deliveryNote) else .label

/-- Source: DL 289/1999 [decreto] art. 38 n.º 16 (vigor 1900-01-01). Simplified mention "Aditivos CE" for pet
food with colorants, preservatives or antioxidants in packages of net weight ≤ 10 kg (grams), with a reference
number and disclosure of the names on request. -/
def art38SimplifiedAllowed (k : AdditiveKind) (pet : Bool) (netGrams : Nat) (refNumber disclosesOnRequest : Bool) : Bool :=
  pet && (k == .colorant || k == .preservative || k == .antioxidant) && decide (netGrams ≤ 10000) &&
    refNumber && disclosesOnRequest

/-- Source: DL 289/1999 [decreto] art. 38 n.º 17 (vigor 1900-01-01). Complementary feed with additive contents
above those for complete feed may be sold only if the directions state the maximum daily quantity per animal. -/
def art38ComplementaryOk (exceedsCompleteLevels maxDailyQuantityStated : Bool) : Bool :=
  !exceedsCompleteLevels || maxDailyQuantityStated

/-! ## Article 40 -/

/-- Source: DL 289/1999 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Coima frame in escudos: minimum 50 000$00,
maximum 750 000$00 (natural person) or 9 000 000$00 (legal person). -/
def art40Frame (legalPerson : Bool) : Nat × Nat :=
  (50000, if legalPerson then 9000000 else 750000)

/-- Source: DL 289/1999 [decreto] art. 40 n.ºs 1-2 (vigor 1900-01-01). An amount `c` (escudos) is admissible
for a listed infraction not punishable under DL 28/84; negligence and attempt are always punishable, and since
the article does not distinguish dolo from negligence, RGCO art. 17 n.º 4 caps negligence at half the maximum. -/
def art40Admissible (listedInfraction punishableUnderDL28_84 legalPerson negligent : Bool) (c : Nat) : Prop :=
  listedInfraction = true ∧ punishableUnderDL28_84 = false ∧
    (art40Frame legalPerson).1 ≤ c ∧
    (if negligent then Law.Coimas.n4Allows (art40Frame legalPerson).2 c else c ≤ (art40Frame legalPerson).2)

/-- The maxima are the escudo figures behind the RGCO art. 17 maxima (3 740,98 € and 44 891,81 €). -/
theorem art40_maxima_are_rgco :
    Law.Coimas.roundsFromPTE Law.Coimas.rgcoMaxNat (art40Frame false).2 ∧
    Law.Coimas.roundsFromPTE Law.Coimas.rgcoMaxLeg (art40Frame true).2 := by decide

/-- The negligence frame is never empty: the minimum stays below half of each maximum. -/
theorem art40_negligent_frame_nonempty (lp : Bool) :
    art40Admissible true false lp true (art40Frame lp).1 := by
  cases lp <;> simp [art40Admissible, art40Frame, Law.Coimas.n4Allows]

/-! ## Article 41 -/

inductive Accessory | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: DL 289/1999 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Sanctions b) onwards last at most two
years from the decision becoming final; a) (loss of objects) has no duration. Returns the latest end date. -/
def art41LatestEnd (s : Accessory) (finalDecision : Date) : Option Date :=
  match s with
  | .a => none
  | _ => some (addYears finalDecision 2)

/-- Source: DL 289/1999 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Destruction of additives, premixes or
compound feed may be ordered if produced in units not approved (DL 216/99 art. 4) or not registered (art. 13). -/
def art41DestructionMayBeOrdered (unitApproved unitRegistered : Bool) : Bool :=
  !unitApproved || !unitRegistered

/-! ## Article 42 -/

/-- Source: DL 289/1999 [decreto] art. 42 n.º 3 a)-d) (vigor 1900-01-01). Shares of the coima proceeds
(milli-percent): entity that drew up the auto 10 %, investigating entity 10 %, deciding entity 20 %, State 60 %. -/
def art42Shares : List Rate := [10000, 10000, 20000, 60000]

/-- The shares exhaust the proceeds exactly. -/
theorem art42_shares_total : art42Shares.foldl (· + ·) 0 = 100000 := by decide

end Law.Acts.DL_289_1999.P007
