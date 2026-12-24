import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Varios batch 2009: DL 51/2019, DL 33/2019, DL 39-B/2020, DL 70/2020, DL 16/2021, DL 63/2021, DL 54-A/2021,
# DL 25-B/2021, DL 20/2022, DL 87-A/2022

## Articles formalized
* DL 51/2019 [decreto] 5, 6, 8, 12, 15: Caminho de Santiago certification (Comissão de Certificação: four members,
  2 + 2 designations, three-year renewable term, 20-business-day opinion capped by any shorter special deadline;
  Conselho Consultivo: composition, majority admission of guests, convocation by one third, annual meeting;
  three-month deadline for the certification proposal with mandatory hearing; three-year management plan and its
  renewal; 60-day designation deadline).
* DL 33/2019 [corpo] 7, 14, 20: SPAPPE (loss of public-utility status after two years of breach, consecutive or
  not; conselho estratégico of at most 20 members with an economy representative; 90-day statute amendment).
* DL 39-B/2020 [corpo] 2: State acquisition of the Atlantic Gateway stake in TAP SGPS (55 M€, 337 500 shares =
  22,5 %, 67,5 % of economic rights, resulting 72,5 %; excluded provisions; cumulation of executive offices).
* DL 70/2020 [corpo] 3: early-retirement access age for regimes a), b), c), e), f), i), j) of art. 2, shifted by
  the yearly change of the normal access age.
* DL 16/2021 [decreto] 8: concession contracts amended by 31 December 2024.
* DL 63/2021 [anexo] 6, 9, 14: Fund duration (10 years + 5-year extensions), comissão técnica (3 to 5 members,
  opinion thresholds 2 M€ / 10 M€), accounts approved by 31 March and sent within 30 days.
* DL 54-A/2021 [corpo] 4, 6, 11: admitted EU Digital COVID certificates (vaccination window ]14, 270[ days,
  booster, TAAN 72 h, antigen 24 h, recovery ]11, 180[ days) and the travel/usage dispensations (under-12s,
  accompanied minors).
* DL 25-B/2021 [corpo] 8, DL 20/2022 [decreto] 30: entry into force / vigência.
* DL 87-A/2022 [corpo] 2 to 6: 2023 toll update (coefficient 1,049), State support up to 1,077, its later
  reduction, the 0,1 pp extra on the next four updates, quarterly processing (day 20, 45-day payment), 30-day
  regularisation, IGF evaluation at most three years after entry into force.

## Triaged
None.

## Modelling choices and readings
* "No prazo de N dias" after `e` ends on day `e + N`. Months and years are added with `addMonths`:
  without a corresponding day, the period ends on the last day of the month. Business days are
  counted in the national calendar, and the period ends on the last of them.
* The end of a period for an act, or a fixed date for one, passes from a Sunday or holiday to the
  next working day (Código Civil, arts. 279 e) and 296; `passaFim`): DL 33/2019 art. 20, DL
  63/2021 art. 14 n.os 3 and 4, and DL 87-A/2022 arts. 4, 5 n.º 2 and 6 n.º 3. These acts are not
  steps of an administrative procedure: they amend statutes, approve accounts, or settle the
  support between the State and the concessionaires. In the other reading
  the Código do Procedimento Administrativo counts them (DL 4/2015 art. 87): the periods in days are
  in working days, and a Saturday passes too.
* DL 16/2021 art. 8 n.º 1: 31 December 2024 was a Tuesday and no holiday, so the date does not pass.
* DL 33/2019 art. 20: the status lapses only when the 90 days have ended without the amendment. A
  later amendment does not undo it, because the text lets nothing cure the breach.
* Entry-into-force dates of DL 51/2019, DL 33/2019 and DL 87-A/2022 are not in the batch articles: inputs.
  Publication dates of DL 25-B/2021 (2021-03-30) and DL 20/2022 (2022-01-28) come from the DR header shown by the DB.
* DL 51/2019 art. 5 n.º 5 b): a special-law deadline only counts if shorter than 20 business days.
  The article does not say when the period starts. It is read as the day the opinion is asked, which
  is not counted. The other reading starts it when the Comissão has the whole application, and the
  period ends later.
* DL 51/2019 art. 8 n.º 6: the three months run from the filing of the request ("a contar da data de apresentação").
  They are a period of the certification procedure, and art. 14 sends to the Código do Procedimento
  Administrativo: an end on a Saturday, Sunday or holiday passes (DL 4/2015 art. 87 f)). The months
  are counted by the dates. The other reading applies art. 87 c) too, because three months are not
  "mais de seis meses": the period would stop on Saturdays, Sundays and holidays, and end later.
* DL 51/2019 art. 15: art. 14 applies the Código do Procedimento Administrativo to what the act
  does not regulate, so the 60 days to designate the members are working days (`cpaEnd`; DL 4/2015
  art. 87 c)). In the other reading the designation is no step of a procedure: the Código Civil
  counts the 60 days one after the other, and only a Sunday or holiday moves the end.
* DL 51/2019 art. 12 n.os 1 and 3: "vigente pelo período de três anos" is the duration of the plan,
  so its end does not pass. The day of the start is not counted, and the plan lasts through the
  corresponding day (Código Civil, art. 279 b) and c)). The other reading counts the day of the
  start, and the plan ends on the day before.
* DL 33/2019 art. 7 n.º 2: "dois anos consecutivos ou interpolados" = at least two years of breach in total; the
  despacho only recognises the caducidade (declaratory).
* DL 39-B/2020 art. 2: 337 500 shares = 22,5 % implies 1 500 000 shares in total; reaching 72,5 % implies the State
  already held 50 % directly or indirectly (derived, `prior_state_stake`).
* DL 70/2020 art. 3: ages in months, as `Int`; the normal access age per year is a parameter (DL 187/2007 not read).
  n.º 2 (DR 40/86 art. 2) is not formalized: its content was not read.
* DL 54-A/2021 art. 4: "há mais de 14 dias e menos de 270 dias" strict on both sides; "nas últimas 72/24 horas"
  inclusive. The booster has no time window in the text.
* DL 87-A/2022: tariffs in cents kept exact multiplied by 1000 (coefficients in thousandths); "contractual
  rounding" left out. Art. 3 n.º 2 a): supplementary update = min(2 % − proposed, remaining support), the support
  being expressed as a rate on the tariff (input).

## Findings
None.

## Notes (not findings)
* DL 51/2019 art. 6 n.º 5 refers to "os demais membros referidos na alínea a) do n.º 1"; n.º 1 has no alíneas, the
  members are listed in n.º 3 and alínea a) is the coordinator. Read as "the members of n.º 3 other than the
  coordinator" (`convocationByRequest`); slip.
* DL 63/2021 art. 6 n.º 1: "prorrogação ... por períodos consecutivos de cinco anos, até ao máximo total de 10
  anos". Read as a cap on the extensions (maximum life 20 years, `maxLife_extensionCap`); if read as a cap on the
  total duration, no extension would ever be possible (`totalCap_kills_extensions`), so that reading is rejected.
* DL 87-A/2022 art. 5 n.º 1 says "apoio previsto no artigo anterior"; the support is defined in art. 3 and processed
  in art. 4. Harmless.
* DL 87-A/2022 art. 3: the support equals 2,8 % of the 2022 tariff, and user + State together pay exactly the
  1,077 tariff (`user_plus_support`).

## Left out
Purely organisational competences (DL 51/2019 art. 5 n.º 2-4, art. 6 n.º 2, 7; DL 63/2021 art. 9
n.º 2 c)-d), 3-4; DL 87-A/2022 art. 4 n.º 4-5, art. 6 n.º 1-2), DL 16/2021 art. 8 n.º 2 (general
conformity duty).
-/

namespace Law.Acts.Varios.P2009

open Law
open Law.Prazos (addMonths calendario cpaEnd dentroDeDiasUteis emFalta passaFim roll)

/-! ## Helpers -/

/-- `t` plus `k` years: from 29 February, a common year ends the period on the 28th. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

example : addYears ⟨2024, 2, 29⟩ 3 = ⟨2027, 2, 28⟩ ∧ addYears ⟨2024, 2, 29⟩ 4 = ⟨2028, 2, 29⟩ := by
  decide

/-! ## DL 51/2019 — Caminho de Santiago -/

/-- Source: DL 51/2019 [decreto] art. 5 n.º 7 e 8 (vigor 2021-03-04). Government member designating a member. -/
inductive Designator
  | tourism
  | culture
  deriving DecidableEq, Repr

/-- Source: DL 51/2019 [decreto] art. 5 n.º 7 (vigor 2021-03-04). A member of the Comissão de Certificação. -/
structure ComMember where
  designator : Designator
  /-- technical competence in culture or tourism -/
  competent : Bool
  /-- worker of DGPC, a direção regional de cultura or Turismo de Portugal -/
  fromPool : Bool

/-- Source: DL 51/2019 [decreto] art. 5 n.º 7 e 8 (vigor 2021-03-04). Lawful composition: four competent members
from the pool, two designated by the tourism member and two by the culture member. -/
def commissionValid (ms : List ComMember) : Bool :=
  ms.length == 4 &&
  ms.all (fun m => m.competent && m.fromPool) &&
  (ms.filter (fun m => m.designator == .tourism)).length == 2 &&
  (ms.filter (fun m => m.designator == .culture)).length == 2

/-- Source: DL 51/2019 [decreto] art. 5 n.º 7 (vigor 2021-03-04). End of a three-year term after `renewals`
renewals (renewable). -/
def termEnd (designation : Date) (renewals : Nat) : Date := addYears designation (3 * (renewals + 1))

/-- Source: DL 51/2019 [decreto] art. 5 n.º 9 (vigor 2021-03-04). The coordinator is one of the members, elected by
them: needs to be a member and to have a majority of the members' votes. -/
def coordinatorElected (isMember : Bool) (votes members : Nat) : Bool := isMember && 2 * votes > members

/-- Source: DL 51/2019 [decreto] art. 5 n.º 10 (vigor 2021-03-04). Extra pay for serving on the Comissão: none. -/
def commissionExtraPay (_months : Nat) : Cents := 0

/-- Source: DL 51/2019 [decreto] art. 5 n.º 5 b) (vigor 2021-03-04). Business-day limit for the opinion on EU
funding applications: 20, or a shorter deadline set by special law. -/
def opinionLimit (special : Option Nat) : Nat :=
  match special with
  | some s => min s 20
  | none => 20

/-- Source: DL 51/2019 [decreto] art. 5 n.º 5 b) (vigor 2021-03-04). The opinion asked on `asked`
is given by the last of those working days. -/
def opinionTimely (asked given : Date) (special : Option Nat) : Bool :=
  dentroDeDiasUteis calendario.biz asked (opinionLimit special) given

/-- Asked on Friday, 30 October 2026: the last day is Friday, 27 November, and Saturday is late. -/
example : opinionTimely ⟨2026, 10, 30⟩ ⟨2026, 11, 27⟩ none = true ∧
    opinionTimely ⟨2026, 10, 30⟩ ⟨2026, 11, 28⟩ none = false := by decide +kernel

/-- A special law can only shorten the 20 business days, never lengthen them. -/
theorem opinionLimit_le_20 (s : Option Nat) : opinionLimit s ≤ 20 := by
  cases s <;> simp [opinionLimit] <;> omega

/-- Source: DL 51/2019 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Size of the Conselho Consultivo: twelve fixed
seats (a, c, d, e, f, g, k, m one each; j, l two each) plus one per CCDR, ERT and direção regional de cultura. -/
def councilSize (nCCDR nERT nDRC : Nat) : Nat := 12 + nCCDR + nERT + nDRC

/-- Source: DL 51/2019 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Guests proposed by the Comissão may attend if
approved by a majority of the representatives with a seat. -/
def guestAdmitted (proposedByCommission : Bool) (approvals seated : Nat) : Bool :=
  proposedByCommission && 2 * approvals > seated

/-- Source: DL 51/2019 [decreto] art. 6 n.º 5 (vigor 1900-01-01). Convocation on request: signed by one third of the
members other than the coordinator (`others` = council size − 1). -/
def convocationByRequest (signers others : Nat) : Bool := 3 * signers ≥ others

/-- Source: DL 51/2019 [decreto] art. 6 n.º 5 (vigor 1900-01-01). The council meets: convened by the coordinator or
on request, and in any case at least once per year (`monthsSinceLast` ≤ 12). -/
def meetingDue (convenedByCoordinator : Bool) (signers others monthsSinceLast : Nat) : Bool :=
  convenedByCoordinator || convocationByRequest signers others || monthsSinceLast ≥ 12

/-- Source: DL 51/2019 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Council members' pay: none (gratuitous). -/
def councilPay (_meetings : Nat) : Cents := 0

/-- Last day for the certification proposal: three months from the filing of the request, passed to
the next working day. Source: DL 51/2019 [decreto] art. 8 n.º 6 (vigor 1900-01-01); DL 4/2015
[anexo] art. 87 f) (vigor 1900-01-01). -/
def proposalDeadline (filing : Date) : Date :=
  Date.ofDays (roll calendario.opn (addMonths filing 3).toDays)

/-- Filed on 30 November 2025: February has no such day, and its last one is a Saturday, so the
period ends on Monday, 2 March. Filed on 16 September, it ends on Wednesday, 16 December. -/
example : proposalDeadline ⟨2025, 11, 30⟩ = ⟨2026, 3, 2⟩ ∧
    proposalDeadline ⟨2026, 9, 16⟩ = ⟨2026, 12, 16⟩ := by decide +kernel

/-- Source: DL 51/2019 [decreto] art. 8 n.º 3 a 7 (vigor 1900-01-01). A certification proposal is regular when the
request is fully instructed (annex I criteria, plus the high-value stretch mapped when applicable), the council
was heard, the interested parties were heard, it is reasoned and identifies the itinerary, and it is made within
three months of filing. -/
def proposalRegular (filing proposal : Date) (instructed hasHighValueStretch highValueMapped councilHeard
    partiesHeard reasoned : Bool) : Bool :=
  instructed && (!hasHighValueStretch || highValueMapped) && councilHeard && partiesHeard && reasoned &&
  decide (proposal ≤ proposalDeadline filing)

/-- Without hearing the Conselho Consultivo no proposal is regular, however early. -/
theorem no_hearing_no_proposal (f p : Date) (a b c e g : Bool) :
    proposalRegular f p a b c false e g = false := by
  simp [proposalRegular]

/-- Source: DL 51/2019 [decreto] art. 12 n.º 1 e 3 (vigor 1900-01-01). The management plan is in force for three
years from its start, the last day included; on expiry the managing entity must submit a new one. -/
def planInForce (start t : Date) : Bool := decide (start ≤ t) && decide (t ≤ addYears start 3)

/-- Source: DL 51/2019 [decreto] art. 12 n.º 3 (vigor 1900-01-01). A new plan is due once the current one lapsed. -/
def newPlanDue (start t : Date) : Bool := decide (addYears start 3 < t)

/-- On the last day the plan is still in force, and a new one is due on the next. -/
example : planInForce ⟨2024, 3, 1⟩ ⟨2027, 3, 1⟩ = true ∧
    newPlanDue ⟨2024, 3, 1⟩ ⟨2027, 3, 1⟩ = false ∧
    newPlanDue ⟨2024, 3, 1⟩ ⟨2027, 3, 2⟩ = true := by decide

/-- Once the plan has started, it is in force or a new one is due, and never both. -/
theorem planInForce_iff_not_newPlanDue (start t : Date) (h : start ≤ t) :
    planInForce start t = !newPlanDue start t := by
  have e : (¬ addYears start 3 < t) ↔ t ≤ addYears start 3 := Nat.not_lt
  simp [planInForce, newPlanDue, h, ← e]

/-- Source: DL 51/2019 [decreto] art. 12 n.º 1 e 2 (vigor 1900-01-01). Plan content: the annex I n.º 15 elements and,
when applicable, a specific mention of the high-value stretches. -/
def planContentOk (annexElements hasHighValueStretch highValueMention : Bool) : Bool :=
  annexElements && (!hasHighValueStretch || highValueMention)

/-- Source: DL 51/2019 [decreto] art. 15 n.os 1 and 2 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87
b), c) (vigor 1900-01-01). Members of both bodies designated within 60 working days after entry into
force (`entry` is an input). -/
def designationTimely (entry designation : Date) : Bool :=
  decide (designation.toDays ≤ cpaEnd calendario false entry.toDays 60)

/-- From Thursday, 2 May 2019, the 60 working days end on Monday, 29 July: the holidays of 10 and
20 June are not counted. Counted one after the other, they would end on 1 July. -/
example : [⟨2019, 7, 2⟩, ⟨2019, 7, 29⟩, ⟨2019, 7, 30⟩].map (designationTimely ⟨2019, 5, 2⟩) =
    [true, true, false] := by
  decide +kernel

/-! ## DL 33/2019 — SPAPPE -/

/-- Source: DL 33/2019 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Public-utility status lapses after breaching the
duties in two years, consecutive or interpolated (`years` lists breach per year). -/
def statusLapsedForBreach (years : List Bool) : Bool := (years.filter id).length ≥ 2

/-- Interpolated breaches count like consecutive ones: two breached years with any compliant years between. -/
theorem interpolated_counts (k : Nat) :
    statusLapsedForBreach ([true] ++ List.replicate k false ++ [true]) = true := by
  simp [statusLapsedForBreach, List.filter_append]

/-- Source: DL 33/2019 [corpo] art. 14 n.º 1 a 4 (vigor 1900-01-01). Conselho estratégico lawfully composed: at
most 20 members, one representative of the economy area, the others elected by the general meeting on the
direction's proposal. -/
def strategicCouncilValid (members economyReps : Nat) (othersElectedOnProposal : Bool) : Bool :=
  members ≤ 20 && economyReps == 1 && othersElectedOnProposal

/-- Source: DL 33/2019 [corpo] art. 20 n.º 1 e 2 (vigor 1900-01-01). On the day `today`, the status
has lapsed: the 90 days from the entry into force ended without the amendment of the statutes. -/
def statusLapsedForStatutes (entry today : Date) (amended : Option Date) : Bool :=
  emFalta (passaFim (entry.addDays 90)) today amended

/-- From 11 March 2019 the 90 days end on Sunday, 9 June, and Monday the 10th is a holiday: the last
day is Tuesday the 11th. The status lapses on the 12th, and an amendment of that day is late. -/
example : [10, 11, 12].map (fun d => statusLapsedForStatutes ⟨2019, 3, 11⟩ ⟨2019, 6, d⟩ none) =
      [false, false, true] ∧
    [11, 12].map (fun d => statusLapsedForStatutes ⟨2019, 3, 11⟩ ⟨2019, 7, 1⟩ (some ⟨2019, 6, d⟩)) =
      [false, true] := by
  decide +kernel

/-! ## DL 39-B/2020 art. 2 — TAP SGPS -/

/-- Source: DL 39-B/2020 [corpo] art. 2 n.º 1 (vigor 2022-08-13). Acquisition price: 55 M€ in cents. -/
def tapPrice : Cents := 5500000000

/-- Source: DL 39-B/2020 [corpo] art. 2 n.º 1 a) (vigor 2022-08-13). Category-A shares acquired. -/
def tapSharesAcquired : Nat := 337500

/-- Source: DL 39-B/2020 [corpo] art. 2 n.º 1 a) (vigor 2022-08-13). Share capital and votes acquired (milli-%). -/
def tapStakeAcquired : Rate := 22500

/-- Source: DL 39-B/2020 [corpo] art. 2 n.º 1 b) (vigor 2022-08-13). Economic rights acquired (milli-%). -/
def tapEconomicRights : Rate := 67500

/-- Source: DL 39-B/2020 [corpo] art. 2 n.º 1 c) (vigor 2022-08-13). Total State stake after the acquisition. -/
def tapStateStakeAfter : Rate := 72500

/-- 337 500 shares being 22,5 % means TAP SGPS has 1 500 000 shares. -/
theorem tap_total_shares : tapSharesAcquired * 100000 = 1500000 * tapStakeAcquired.toNat := by decide

/-- The State must already have held 50 %, directly or indirectly. -/
theorem prior_state_stake : tapStateStakeAfter - tapStakeAcquired = 50000 := by decide

/-- Source: DL 39-B/2020 [corpo] art. 2 n.º 3 (vigor 2022-08-13). Provisions not applicable to TAP SGPS, TAP S. A.
and companies they hold. -/
inductive TapProvision
  | dl133_2013_art27 | dl133_2013_art29        -- a)
  | dl71_2007_art12 | dl71_2007_art13_n3to5 | dl71_2007_chapVI  -- b)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 39-B/2020 [corpo] art. 2 n.º 3 (vigor 2022-08-13). Whether the provision applies to the TAP group. -/
def appliesToTap (p : TapProvision) : Bool := p == .other

/-- Source: DL 39-B/2020 [corpo] art. 2 n.º 4 (vigor 2022-08-13). Executive offices in TAP SGPS and TAP S. A. may be
cumulated (for DL 71/2007 art. 20): holding both is never an incompatibility. -/
def executiveCumulationIncompatible (_holdsSgps _holdsTapSA : Bool) : Bool := false

/-! ## DL 70/2020 art. 3 — early-retirement access age -/

/-- Source: DL 70/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Alíneas of art. 2 (regimes) covered by n.º 1. -/
def coveredRegime (alinea : Char) : Bool := alinea ∈ ['a', 'b', 'c', 'e', 'f', 'i', 'j']

/-- Source: DL 70/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Access age (months) in `year` of a covered regime:
its age at the effect year plus the change of the normal access age since then. -/
def earlyAccessAge (normalAge : Nat → Int) (effectYear : Nat) (ageAtEffect : Int) (year : Nat) : Int :=
  ageAtEffect + (normalAge year - normalAge effectYear)

/-- The gap between the regime's age and the normal access age is frozen at its effect-year value. -/
theorem early_gap_constant (na : Nat → Int) (e : Nat) (a : Int) (y : Nat) :
    na y - earlyAccessAge na e a y = na e - a := by
  unfold earlyAccessAge; omega

/-! ## DL 16/2021 art. 8 -/

/-- Source: DL 16/2021 [decreto] art. 8 n.º 1 (vigor 2024-10-28). Deadline for amending the multimunicipal
concession contracts. -/
def concessionAmendDeadline : Date := ⟨2024, 12, 31⟩

/-- Source: DL 16/2021 [decreto] art. 8 n.º 1 (vigor 2024-10-28). Amendment made on time. -/
def concessionAmendTimely (amended : Date) : Bool := decide (amended ≤ concessionAmendDeadline)

/-- The date is a working day, so it does not pass. -/
example : passaFim concessionAmendDeadline = concessionAmendDeadline := by decide +kernel

/-! ## DL 63/2021 [anexo] — the Fund -/

/-- Source: DL 63/2021 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Fund life in years after `k` five-year extensions. -/
def fundLife (k : Nat) : Nat := 10 + 5 * k

/-- Source: DL 63/2021 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Extensions allowed (reading: the 10-year cap bounds
the extensions) only on a management-company proposal decided by both ministers. -/
def extensionsAllowed (k : Nat) (proposal ministersDecide : Bool) : Bool :=
  (k == 0) || (proposal && ministersDecide && 5 * k ≤ 10)

/-- Alternative reading: the cap bounds the total life. -/
def extensionsAllowedTotalCap (k : Nat) : Bool := fundLife k ≤ 10

theorem maxLife_extensionCap (k : Nat) (h : extensionsAllowed k true true = true) : fundLife k ≤ 20 := by
  simp [extensionsAllowed, fundLife] at *; omega

theorem totalCap_kills_extensions (k : Nat) (h : extensionsAllowedTotalCap k = true) : k = 0 := by
  simp [extensionsAllowedTotalCap, fundLife] at h; omega

/-- Source: DL 63/2021 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Comissão técnica size: three to five. -/
def techCommitteeSizeOk (n : Nat) : Bool := 3 ≤ n && n ≤ 5

/-- Source: DL 63/2021 [anexo] art. 9 n.º 2 a) e b) (vigor 1900-01-01). Kind of decision put to the comissão. -/
inductive FundDecision
  | policy                 -- a) investment policy
  | individual (v : Cents) -- b) individual investment
  | thirdPartyFund (v : Cents) -- b) investment in funds managed by third parties
  deriving DecidableEq, Repr

/-- Source: DL 63/2021 [anexo] art. 9 n.º 2 a) e b), n.º 4 (vigor 1900-01-01). A (non-binding) opinion is required
for the policy, individual investments above 2 M€ and third-party-fund investments above 10 M€. -/
def opinionRequired : FundDecision → Bool
  | .policy => true
  | .individual v => v > 200000000
  | .thirdPartyFund v => v > 1000000000

/-- Between 2 M€ and 10 M€ the vehicle decides: a direct investment needs the opinion, a fund investment does not. -/
theorem threshold_gap (v : Cents) (h1 : 200000000 < v) (h2 : v ≤ 1000000000) :
    opinionRequired (.individual v) = true ∧ opinionRequired (.thirdPartyFund v) = false := by
  refine ⟨?_, ?_⟩ <;> simp only [opinionRequired, decide_eq_true_eq, decide_eq_false_iff_not] <;>
    unfold Cents at * <;> omega

/-- Source: DL 63/2021 [anexo] art. 14 n.º 1 e 3 (vigor 1900-01-01). Accounts of calendar year `y` approved by 31
March of the following year. -/
def accountsDeadline (y : Nat) : Date := passaFim ⟨y + 1, 3, 31⟩

/-- Source: DL 63/2021 [anexo] art. 14 n.º 3 e 4 (vigor 1900-01-01). Approval on time and sending to IGF and BPF
shareholders within 30 days of approval. -/
def accountsCompliant (y : Nat) (approval sent : Date) : Bool :=
  decide (approval ≤ accountsDeadline y) && decide (sent ≤ passaFim (approval.addDays 30))

/-- With approval on the last day, the latest sending day is 30 April. -/
theorem latest_sending_2024 :
    accountsCompliant 2024 ⟨2025, 3, 31⟩ ⟨2025, 4, 30⟩ = true ∧
    accountsCompliant 2024 ⟨2025, 3, 31⟩ ⟨2025, 5, 1⟩ = false := by decide +kernel

/-- 31 March 2024 was Easter Sunday: the accounts of 2023 may be approved on Monday. Approved on
Friday, 27 March 2026, they may be sent until Monday, 27 April, because the 26th is a Sunday. -/
example : accountsDeadline 2023 = ⟨2024, 4, 1⟩ ∧
    [27, 28].map (fun d => accountsCompliant 2025 ⟨2026, 3, 27⟩ ⟨2026, 4, d⟩) = [true, false] := by
  decide +kernel

/-! ## DL 54-A/2021 — EU Digital COVID certificates -/

/-- Source: DL 54-A/2021 [corpo] art. 4 n.º 2 a) (vigor 2022-02-07). How the primary series was completed. -/
inductive PrimaryCompletion
  | singleDoseVaccine        -- i)
  | secondDoseOfTwo          -- ii) (mixed vaccines allowed)
  | firstDoseRecovered (certStatesComplete : Bool) -- iii)
  | incomplete

/-- Source: DL 54-A/2021 [corpo] art. 4 n.º 2 a) (vigor 2022-02-07). Primary series complete. -/
def primaryComplete : PrimaryCompletion → Bool
  | .singleDoseVaccine => true
  | .secondDoseOfTwo => true
  | .firstDoseRecovered c => c
  | .incomplete => false

/-- Source: DL 54-A/2021 [corpo] art. 4 n.º 1 (vigor 2022-02-07). A certificate presented. -/
inductive Certificate
  | vaccination (series : PrimaryCompletion) (daysSinceLast : Nat) (booster : Bool) (emaAuthorised : Bool)
  | taan (hoursAgo : Nat) (negative : Bool)
  | antigen (hoursAgo : Nat) (negative onEUList : Bool)
  | recovery (daysSincePositiveTaan : Nat)

/-- Source: DL 54-A/2021 [corpo] art. 4 n.º 1 e 2 b) (vigor 2022-02-07). Whether the certificate is admitted. -/
def admitted : Certificate → Bool
  | .vaccination s d b ema =>
      ema && ((primaryComplete s && 14 < d && d < 270) || (b && primaryComplete s))
  | .taan h neg => neg && h ≤ 72
  | .antigen h neg lst => neg && lst && h ≤ 24
  | .recovery d => 11 < d && d < 180

/-- Neither day 14 nor day 270 after the last primary dose is covered (both bounds strict). -/
theorem vaccination_edges (s : PrimaryCompletion) :
    admitted (.vaccination s 14 false true) = false ∧ admitted (.vaccination s 270 false true) = false := by
  simp [admitted]

/-- A booster is admitted however long ago it was taken. -/
theorem booster_no_expiry (s : PrimaryCompletion) (d : Nat) (h : primaryComplete s = true) :
    admitted (.vaccination s d true true) = true := by
  simp [admitted, h]

/-- Source: DL 54-A/2021 [corpo] art. 6 n.º 1 e 2 (vigor 1900-01-01). Dispensed from travel tests: any admitted
certificate, or under 12. -/
def travelTestDispensed (age : Nat) (cert : Option Certificate) : Bool :=
  age < 12 || (match cert with | some c => admitted c | none => false)

/-- Source: DL 54-A/2021 [corpo] art. 6 n.º 3 e 4 (vigor 1900-01-01). Dispensed from travel quarantine/isolation:
own admitted vaccination or recovery certificate, or a minor travelling with a companion responsible for him who
holds one on entry. -/
def quarantineDispensed (age : Nat) (cert : Option Certificate) (companionVaxOrRecovered : Bool) : Bool :=
  (match cert with
   | some c@(.vaccination ..) => admitted c
   | some c@(.recovery _) => admitted c
   | _ => false) ||
  (age < 18 && companionVaxOrRecovered)

/-- A negative test certificate never dispenses quarantine by itself. -/
theorem test_no_quarantine_dispense (h : Nat) :
    quarantineDispensed 30 (some (.taan h true)) false = false := by
  simp [quarantineDispensed]

/-- A 13-year-old with a vaccinated parent escapes quarantine but not the travel test (n.º 4 covers only quarantine,
n.º 2 only under-12s). -/
theorem teen_with_parent :
    quarantineDispensed 13 none true = true ∧ travelTestDispensed 13 none = false := by decide

/-- Source: DL 54-A/2021 [corpo] art. 11 (vigor 1900-01-01). For the uses of section III, a certificate or test proof
is needed unless under 12. -/
def usageProofRequired (age : Nat) : Bool := age ≥ 12

/-! ## Entry into force -/

/-- Source: DL 25-B/2021 [corpo] art. 8 (vigor 1900-01-01). In force from the day after publication (2021-03-30)
until 31 December 2023. -/
def dl25B2021InForce (t : Date) : Bool :=
  decide (Date.addDays ⟨2021, 3, 30⟩ 1 ≤ t) && decide (t ≤ ⟨2023, 12, 31⟩)

/-- Source: DL 20/2022 [decreto] art. 30 (vigor 1900-01-01). Entry into force 30 days after publication
(2022-01-28). -/
def dl20_2022Entry : Date := Date.addDays ⟨2022, 1, 28⟩ 30

theorem dl20_2022Entry_eq : dl20_2022Entry = ⟨2022, 2, 27⟩ := by decide

theorem dl25B_window : dl25B2021InForce ⟨2021, 3, 31⟩ = true ∧ dl25B2021InForce ⟨2021, 3, 30⟩ = false ∧
    dl25B2021InForce ⟨2024, 1, 1⟩ = false := by decide

/-! ## DL 87-A/2022 — tolls 2023 -/

/-- Source: DL 87-A/2022 [corpo] art. 2 n.º 1 (vigor 1900-01-01). 2023 user coefficient (thousandths): 1,049. -/
def userCoef2023 : Int := 1049

/-- Source: DL 87-A/2022 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Reference coefficient (thousandths): 1,077. -/
def refCoef2023 : Int := 1077

/-- Source: DL 87-A/2022 [corpo] art. 2 n.º 1 (vigor 1900-01-01). 2023 user tariff from the 2022 tariff, in
thousandths of a cent, before contractual rounding. -/
def userTariff2023 (t2022 : Cents) : Int := t2022 * userCoef2023

/-- Source: DL 87-A/2022 [corpo] art. 3 n.º 1 (vigor 1900-01-01). State support per toll, thousandths of a cent:
difference between the 1,077 and 1,049 tariffs. -/
def support2023 (t2022 : Cents) : Int := t2022 * refCoef2023 - userTariff2023 t2022

theorem support_is_2_8_pct (t : Cents) : support2023 t = t * 28 := by
  unfold support2023 userTariff2023 userCoef2023 refCoef2023; omega

theorem user_plus_support (t : Cents) : userTariff2023 t + support2023 t = t * refCoef2023 := by
  unfold support2023; omega

/-- Source: DL 87-A/2022 [corpo] art. 3 n.º 2 a) (vigor 1900-01-01). Supplementary update borne by users in a later
year (milli-%): when the proposed update is below 2 %, the difference to 2 %, up to the remaining support. -/
def supplementaryUpdate (proposed remainingSupport : Rate) : Rate :=
  if proposed < 2000 then min (2000 - proposed) (max remainingSupport 0) else 0

/-- Source: DL 87-A/2022 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Remaining support after the year's supplementary
update (b: a concedent decision may cut it further, `cut`). -/
def remainingAfter (proposed remainingSupport cut : Rate) : Rate :=
  max (remainingSupport - supplementaryUpdate proposed remainingSupport - max cut 0) 0

/-- Under n.º 2 a) the user's total update never exceeds 2 %, and reaches 2 % while support remains. -/
theorem total_update_cap (p r : Rate) (hp : p < 2000) :
    p + supplementaryUpdate p r ≤ 2000 ∧ (2000 - p ≤ r → p + supplementaryUpdate p r = 2000) := by
  unfold supplementaryUpdate Rate at *; simp [hp]; omega

/-- Source: DL 87-A/2022 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Optional extra update (milli-%) on the `n`-th
annual update after 2023's: 0,1 pp for the first four. -/
def extraUpdate (n : Nat) : Rate := if 1 ≤ n ∧ n ≤ 4 then 100 else 0

/-- Source: DL 87-A/2022 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Deadline to compute and send the quarter's support
(quarter `q` ∈ 1..4 of year `y`): day 20 of the month after the quarter. -/
def quarterReportDeadline (y q : Nat) : Date :=
  passaFim (if q ≥ 4 then ⟨y + 1, 1, 20⟩ else ⟨y, 3 * q + 1, 20⟩)

/-- Source: DL 87-A/2022 [corpo] art. 4 n.º 1 a 3 (vigor 1900-01-01). Processing compliant: report by the deadline,
IP pays the invoice within 45 days of receipt. -/
def processingCompliant (y q : Nat) (report invoiceReceived paid : Date) : Bool :=
  decide (report ≤ quarterReportDeadline y q) &&
    decide (paid ≤ passaFim (invoiceReceived.addDays 45))

/-- Source: DL 87-A/2022 [corpo] art. 5 n.º 2 (vigor 2026-05-29). Audit excesses/deficits regularised within 30 days
of the invoice or credit note. -/
def regularisationTimely (document settled : Date) : Bool :=
  decide (settled ≤ passaFim (document.addDays 30))

/-- Source: DL 87-A/2022 [corpo] art. 6 n.º 3 (vigor 1900-01-01). IGF evaluation: after inflation normalises
(input), and never later than three years after entry into force; at the three-year mark it is due regardless. -/
def evaluationDue (entry t : Date) (normalised : Bool) : Bool :=
  normalised || decide (passaFim (addYears entry 3) ≤ t)

/-- 20 January 2024 was a Saturday, which does not pass. -/
theorem quarter_deadlines :
    quarterReportDeadline 2023 1 = ⟨2023, 4, 20⟩ ∧
      quarterReportDeadline 2023 4 = ⟨2024, 1, 20⟩ := by
  decide +kernel

/-- 20 October 2024 was a Sunday: the report of the third quarter is in time on Monday the 21st. The
45 days of an invoice received on the 24th end on Sunday, 8 December, and it may be paid on Monday
the 9th. -/
example : quarterReportDeadline 2024 3 = ⟨2024, 10, 21⟩ ∧
    [9, 10].map (fun d => processingCompliant 2024 3 ⟨2024, 10, 21⟩ ⟨2024, 10, 24⟩ ⟨2024, 12, d⟩) =
      [true, false] := by
  decide +kernel

/-- With `entry` on 1 January 2023, the three years end on a holiday: the evaluation is due on
Friday, 2 January 2026, and not on the day before. -/
example : [1, 2].map (fun d => evaluationDue ⟨2023, 1, 1⟩ ⟨2026, 1, d⟩ false) = [false, true] := by
  decide +kernel

/-- Thirty days from Friday, 5 June 2026, end on Sunday, 5 July: Monday the 6th is still in time. -/
example : [6, 7].map (fun d => regularisationTimely ⟨2026, 6, 5⟩ ⟨2026, 7, d⟩) = [true, false] := by
  decide +kernel

end Law.Acts.Varios.P2009
