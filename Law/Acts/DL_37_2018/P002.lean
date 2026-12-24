import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DL 37/2018 (1.º Direito): requests, approval, financing agreements, affectation and alienation, land, funding

## Articles formalized
* art. 59: where requests are lodged (n.º 1), what a request in the cases of arts. 11 and 12 must contain (n.º 3), the
  90-day communication of the municipality to direct beneficiaries (n.º 4), the 18 months to apply and the exception
  when the municipality confirms the file is being prepared (n.ºs 5, 9), the 30-day municipal opinion that is
  favourable by silence (n.º 6).
* art. 63 n.ºs 3, 5: grounds for rejection and lapse of the approval if the financing contracts are not signed within 6
  months.
* art. 67: duration of financing agreements (at most 6 years, lapse at term, effect on contracts not yet concluded).
* art. 68: yearly report and the homologation needed when the global amount increases.
* art. 72: special regime of affectation (20 years, extended until the loan is repaid; residential units; 20 working
  days to send the copy of the act, otherwise definitive breach).
* art. 73: special regime of alienation (15 years, scope and exclusions, municipality and IHRU options, maximum
  price, payments to IHRU and AT and their update, succession, lapse, affectation of leased dwellings).
* art. 80: price of public land (caps of 90 % / 80 % of the reference value; reduced, free or exchange).
* art. 82: management commission of 2 %, annual global amount, 100 % funding of candidatures outside the PRR notice.
* art. 83: conversion of PRR candidatures (100 %, 60 %, the 85/75/65/60 % table, reduction for delays, conversion to
  the general regime after 2030-12-31).
* art. 83-A: priority order of the candidatures of art. 83 n.º 3 and seniority within a priority; conversion by
  communication or proposal; no new candidature for contracts already concluded.

## Modelling choices and readings
* Money is `Cents`; percentages of funding are milli-percent (`Rate`, 100 % = `100000`). Where a percentage is applied
  to an amount we keep the exact product (units of 10^-5 cent, see `Law.scaled`) because the statute gives no rounding.
* Terms in years or months use `addMonths` (day of the month kept, clamped to the end of the month). A term of `n`
  runs up to and including `start + n`; "decorrido" a term means strictly after that date.
* Art. 59 n.os 4 and 6: the 90 and the 30 days are periods of an administrative procedure, and the
  decree has no counting rule of its own, so they count in working days (DL 4/2015 art. 87) of
  the national calendar. The other reading, consecutive days, has an argument: arts. 22, 72 and 73
  write "dias úteis" and art. 59 does not.
* Art. 59 n.º 5 and art. 63 n.º 5: the 18 and the 6 months are periods to make an act, and an end on
  a Sunday or holiday passes to the next working day (Código Civil art. 279 e)). The other reading
  takes them as periods of the administrative procedure, and then an end on a Saturday passes too
  (DL 4/2015 art. 87 f)).
* Art. 59 n.º 6, art. 73 n.os 2 and 4: silence has effect only when the period is over. Until then,
  without an answer, the result is `none` (`effectiveOpinion`, `effectiveReply`, `outcome`).
* "Dias úteis" depend on a calendar the statute does not give: a parameter `cal : Nat → Bool` over `Date.toDays`.
  Such a period ends on its last working day, and not on the weekend or holiday that follows it.
* "Completion" of a housing solution "incluindo a celebração do contrato de arrendamento se aplicável" is the later of the
  works completion date and the lease date (`completionDate`).
* Art. 59 n.º 6: an opinion given after the 30 days is treated as no opinion (favourable).
* Art. 63 n.º 3: "é, nomeadamente, causa de rejeição" is a non-exhaustive list; `rejectionGround` decides only whether
  one of the listed grounds holds.
* Art. 68 n.º 1: reports are due from each anniversary of the agreement that falls within the term
  (`termMonths / 12` reports); a final report at a term that is not a whole number of years is
  not required by the text.
* Art. 72 n.º 1: the starting date is the date of the auto de receção provisória for rehabilitation of units already
  rented, otherwise the date of the first lease/subconcession/cession or of the constitution of propriedade resolúvel; for
  residential units (n.º 2) the date of the last use of the financing.
* Art. 73 n.º 2: a reply of the municipality (and, by n.º 4, of the IHRU, which has "direito idêntico ... nas condições
  previstas nos números anteriores") counts only if it arrives within 15 working days; otherwise it is a renunciation.
* Art. 73 n.º 3: "valor da compra e venda, deduzido do valor correspondente à comparticipação, atualizado mediante ... a
  taxa de variação média anual do índice de preços no consumidor". Reading A updates the whole difference
  (`maxPriceA`), reading B updates only the comparticipation (`maxPriceB`). The cumulative factor is a parameter
  (100000 = no change) because the text does not say over which period the annual rate is compounded.
* Art. 73 n.º 6: "primeiros oito anos do prazo" is read as up to and including `start + 8 years`.
* Art. 73 n.os 1, 5 and 10: after the 15 years, or outside the regime (n.º 8), nothing is due.
  When a dação or a forced sale ended the regime before that, the comparticipation is paid out of
  what remains of the proceeds (n.º 10): it is another rule, left out, and `paymentDue` is `none`.
* Art. 80 n.º 3: "até, respetivamente, 90 % ou 80 %" is read with the nearest pair, "propriedade plena ou direito de
  superfície" (`capPct`); the other reading pairs it with "município ou IHRU" (`capPctBySeller`).
  `cap_readings_differ` gives the cases where they disagree.
* Art. 82 n.º 1: "2 % do valor total daquela dotação": the commission is either 2 % of the dotação that includes the
  commission (`commissionOfTotal`) or 2 % of the comparticipations (`commissionOfComparticipations`).
* Art. 83 n.ºs 3-4: the 100 % rate applies while the dotação is not exhausted, the 60 % rate once it is.
* Art. 83 n.º 6: the percentage is reduced "de acordo com a data da conclusão". For the candidatures
  of n.º 5 this is the table of that number (`reductionAllowedN5`). For those of n.º 3 the text has
  no table, so any lower percentage is accepted (`reductionAllowedN3`).
  The table ends on 31 December 2030: for a later completion `reductionAllowedN5` accepts no
  reduction. This is a reading; n.º 7 then allows the conversion to the general regime.
* Art. 83-A n.º 2: the priorities are tried in order a), b), c), d); "até junho de 2025" is read as up to 2025-06-30.
  A concretized solution that only lacks an applicable lease fits no class: b) and c) ask for works,
  an acquisition or a lease for sublet still in course. The other reading puts it in b) or c), by
  the date foreseen for the lease («previsão de concretização ou de celebração de contrato de
  arrendamento»); otherwise it stays behind one that only has its projects completed.

## Findings
None. `no_automatic_funding_gap` records that a candidature of art. 83 n.ºs 3-4 that completes between 2026-07-01 and
2030-12-31 while the 100 % dotação is not exhausted has no automatic rate (n.º 6 allows a reduction only of rates already
due, and n.º 7 starts after 2030-12-31); this is a gap in the automatic rule, not claimed as an error.

## Left out
Art. 59 n.ºs 2, 7, 8 (municipal choices, instruction on the platform, effects of approval); art. 63 n.ºs 1, 2, 4
(analysis competences, open-textured criteria, ministerial order); art. 68 n.º 2; art. 72 and 73 consequences left to
"as inerentes consequências legais e contratuais"; art. 73 n.º 10 payment of the comparticipation out of the sale
proceeds; art. 80 n.ºs 1-2 (competence); art. 82 n.ºs 2-5; art. 83 n.ºs 1, 2 (repealed), 8, 9; art. 83-A n.º 6.
Arts. 84 and 85 are in the triage file.
-/

namespace Law.Acts.DL_37_2018.P002

open Law
open Law.Prazos (addMonths calendario cpaEnd passaFim)

/-! ## Calendar helpers -/

/-- The last of `dias` working days after `inicio`, in an administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- `t` plus `n` calendar years. -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

theorem le_iff_key (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

theorem date_lt_irrefl (a : Date) : ¬ a < a := Nat.lt_irrefl _

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-- Adding more months never gives an earlier date. -/
theorem addMonths_mono (t : Date) {k k' : Nat} (h : k ≤ k') : addMonths t k ≤ addMonths t k' := by
  rcases Nat.eq_or_lt_of_le h with rfl | hlt
  · exact Nat.le_refl _
  rw [le_iff_key]
  unfold addMonths Date.key
  have h1 := daysInMonth_le (t.y + (t.m - 1 + k) / 12) ((t.m - 1 + k) % 12 + 1)
  have h2 := daysInMonth_le (t.y + (t.m - 1 + k') / 12) ((t.m - 1 + k') % 12 + 1)
  simp only
  omega

/-- Number of working days of `cal` in `(a, b]` (day numbers). -/
def workingDaysBetween (cal : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter (fun i => cal (a + 1 + i))).length

/-- `d` is not after the `n`th working day that follows `start`: fewer than `n` working days ended
before `d`. -/
def withinWorkingDays (cal : Nat → Bool) (start : Date) (n : Nat) (d : Date) : Bool :=
  workingDaysBetween cal start.toDays (d.toDays - 1) < n

/-- Completion of a housing solution, including the lease contract when there is one. -/
def completionDate (works : Date) (lease : Option Date) : Date :=
  match lease with
  | none => works
  | some l => if works ≤ l then l else works

/-! ## Art. 59 -/

/-- Who files a request under art. 59 n.º 1. -/
inductive ApplicantKind
  | naturalPersonOrHousehold
  | entityArt26c
  | entityArt26d
  | entityArt26e
  | other
  deriving DecidableEq, Repr

/-- Source: DL 37/2018 [corpo] art. 59 n.º 1 (vigor 2022-10-25). Natural persons (alone or as holders of a household)
and the entities of art. 26 c), d), e) must lodge the request with the competent municipality; other applicants are
not governed by this paragraph. By n.º 5, the persons and households informed that they are direct
beneficiaries may also apply directly to the IHRU. -/
def lodgedProperly (k : ApplicantKind) (informedDirectBeneficiary lodgedWithMunicipality : Bool) :
    Bool :=
  k == .other || lodgedWithMunicipality ||
    (k == .naturalPersonOrHousehold && informedDirectBeneficiary)

example : lodgedProperly .naturalPersonOrHousehold true false = true ∧
    lodgedProperly .naturalPersonOrHousehold false false = false ∧
    lodgedProperly .entityArt26c true false = false := by decide

/-- Source: DL 37/2018 [corpo] art. 59 n.º 3 (vigor 2022-10-25). In the cases of arts. 11 and 12 the request must
include the municipality's information on the project specificities. -/
def requestComplete (caseArt11Or12 hasMunicipalInformation : Bool) : Bool :=
  !caseArt11Or12 || hasMunicipalInformation

/-- Source: DL 37/2018 [corpo] art. 59 n.º 4 (vigor 2022-10-25). Last day of the 90 working days
(from the IHRU notification of approval of the ELH) in which the municipality must communicate
with the direct beneficiaries. -/
def communicationDeadline (ihruNotification : Date) : Date := fimDiasUteis ihruNotification 90

/-- Source: DL 37/2018 [corpo] art. 59 n.º 4 (vigor 2022-10-25). The communications were all sent by the deadline (the
IHRU is informed at the completion of the sending). -/
def communicationsOnTime (ihruNotification completedSending : Date) : Bool :=
  completedSending ≤ communicationDeadline ihruNotification

/-- Source: DL 37/2018 [corpo] art. 59 n.º 5 (vigor 2022-10-25). Last day of the 18 months from receipt of the
communication to present the candidature. -/
def candidatureDeadline (communicationReceived : Date) : Date :=
  passaFim (addMonths communicationReceived 18)

/-- Source: DL 37/2018 [corpo] art. 59 n.ºs 5 and 9 (vigor 2022-10-25). A household may present its candidature on
`today` if the 18 months have not elapsed, or, after that, if the municipality confirms that the preparation of the
candidature is under way (n.º 9). -/
def mayStillApply (communicationReceived today : Date) (municipalityConfirmsInstruction : Bool) : Bool :=
  today ≤ candidatureDeadline communicationReceived || municipalityConfirmsInstruction

/-- A municipal opinion. -/
inductive Opinion
  | favourable
  | unfavourable
  deriving DecidableEq, Repr

/-- Source: DL 37/2018 [corpo] art. 59 n.º 6 (vigor 2022-10-25). Last day of the 30 working days
of the municipality to give an opinion on a candidature presented directly to the IHRU. -/
def opinionDeadline (ihruNotice : Date) : Date := fimDiasUteis ihruNotice 30

/-- Notice on Monday, 2 November 2026: until 16 December, and not 2 December. -/
example : opinionDeadline ⟨2026, 11, 2⟩ = ⟨2026, 12, 16⟩ := by decide +kernel

/-- Source: DL 37/2018 [corpo] art. 59 n.º 6 (vigor 2022-10-25). The opinion that counts on
`today`: the one already given within the 30 days; if nothing is said within the term (or only
afterwards) the opinion is favourable once the term is over. While it runs without an opinion
there is none. -/
def effectiveOpinion (ihruNotice today : Date) (given : Option (Date × Opinion)) : Option Opinion :=
  let silence := if opinionDeadline ihruNotice < today then some .favourable else none
  match given with
  | some (d, o) => if d ≤ today ∧ d ≤ opinionDeadline ihruNotice then some o else silence
  | none => silence

/-- An opinion given after the term counts as silence, whatever it says. -/
theorem late_opinion_is_silence (n today d : Date) (o : Opinion) (h : ¬ d ≤ opinionDeadline n) :
    effectiveOpinion n today (some (d, o)) = effectiveOpinion n today none := by
  simp [effectiveOpinion, h]

/-- Notice on 2 November 2026: an unfavourable opinion of 10 December counts from that day. -/
example :
    let r := fun today =>
      effectiveOpinion ⟨2026, 11, 2⟩ today (some (⟨2026, 12, 10⟩, .unfavourable))
    r ⟨2026, 12, 9⟩ = none ∧ r ⟨2026, 12, 20⟩ = some .unfavourable := by decide +kernel

/-- An unfavourable effective opinion exists only if the municipality actually gave one inside the
term. -/
theorem unfavourable_needs_timely_opinion (n today : Date) (g : Option (Date × Opinion))
    (h : effectiveOpinion n today g = some .unfavourable) :
    ∃ d, g = some (d, .unfavourable) ∧ d ≤ opinionDeadline n := by
  cases g with
  | none =>
    simp only [effectiveOpinion] at h
    split at h <;> cases h
  | some p =>
    obtain ⟨d, o⟩ := p
    simp only [effectiveOpinion] at h
    split at h
    · next hd =>
      cases h
      exact ⟨d, rfl, hd.2⟩
    · split at h <;> cases h

/-! ## Art. 63 -/

/-- Source: DL 37/2018 [corpo] art. 63 n.º 3 (vigor 2020-11-02). Listed grounds for rejection: a situation of exclusion
under art. 7, an unfavourable municipal opinion in the cases of art. 13 n.º 3, or an unfavourable opinion under art. 59
n.º 6. (The list is not exhaustive: "nomeadamente".) -/
def rejectionGround (exclusionArt7 : Bool) (opinionArt13n3 opinionArt59n6 : Option Opinion) : Bool :=
  exclusionArt7 || opinionArt13n3 == some .unfavourable || opinionArt59n6 == some .unfavourable

/-- A municipality that stays silent under art. 59 n.º 6 cannot, by that silence, cause a rejection. -/
theorem silence_not_a_rejection_ground (n today : Date) :
    rejectionGround false none (effectiveOpinion n today none) = false := by
  simp only [effectiveOpinion]
  split <;> rfl

/-- Source: DL 37/2018 [corpo] art. 63 n.º 5 (vigor 2020-11-02). Last day of the 6 months, from notification of the
approval, to sign the financing contracts. -/
def signingDeadline (approvalNotified : Date) : Date := passaFim (addMonths approvalNotified 6)

/-- Notified on 13 June 2026: the six months end on Sunday, 13 December, and pass to Monday. -/
example : signingDeadline ⟨2026, 6, 13⟩ = ⟨2026, 12, 14⟩ := by decide +kernel

/-- Source: DL 37/2018 [corpo] art. 63 n.º 5 (vigor 2020-11-02). The approval has lapsed on `today` if the contracts were
not signed within 6 months of the notification (signed later, or not signed yet and the term has passed), unless the
delay is justified and accepted by the IHRU. -/
def decisionLapsed (approvalNotified : Date) (signed : Option Date) (today : Date)
    (justifiedAndAccepted : Bool) : Bool :=
  !justifiedAndAccepted &&
    (match signed with
     | some s => signingDeadline approvalNotified < s
     | none => signingDeadline approvalNotified < today)

/-- Signing on the last day of the term does not lapse the approval. -/
theorem signing_on_deadline_does_not_lapse (n today : Date) (j : Bool) :
    decisionLapsed n (some (signingDeadline n)) today j = false := by
  unfold decisionLapsed
  cases j <;> simp [date_lt_irrefl]

/-! ## Art. 67 -/

/-- Source: DL 37/2018 [corpo] art. 67 n.º 1 (vigor 2022-10-25). A financing agreement must have a fixed term (in
months) of at most 6 years. -/
def agreementTermValid (termMonths : Option Nat) : Bool :=
  match termMonths with
  | none => false
  | some m => m ≤ 72

/-- Source: DL 37/2018 [corpo] art. 67 n.º 2 (vigor 2022-10-25). Last day of the agreement. -/
def agreementEnd (celebrated : Date) (termMonths : Nat) : Date := addMonths celebrated termMonths

/-- Source: DL 37/2018 [corpo] art. 67 n.º 2 (vigor 2022-10-25). The agreement has lapsed by the passing of its term. -/
def agreementLapsed (celebrated : Date) (termMonths : Nat) (today : Date) : Bool :=
  agreementEnd celebrated termMonths < today

/-- Source: DL 37/2018 [corpo] art. 67 n.º 3 (vigor 2022-10-25). Lapse operates only on the housing solutions whose
comparticipation contracts have not yet been concluded. -/
def solutionAffectedByLapse (comparticipationContractConcluded : Bool) : Bool :=
  !comparticipationContractConcluded

/-- A valid term never makes an agreement last beyond six years from its celebration. -/
theorem valid_agreement_ends_within_six_years (c : Date) (m : Nat)
    (h : agreementTermValid (some m) = true) : agreementEnd c m ≤ addYears c 6 := by
  unfold agreementTermValid at h
  simp at h
  unfold agreementEnd addYears
  exact addMonths_mono c (by omega)

/-! ## Art. 68 -/

/-- Source: DL 37/2018 [corpo] art. 68 n.º 1 (vigor 1900-01-01). Dates from which the promoter
must send the IHRU a report on the execution of the agreement: each anniversary of its celebration
that falls within the term. The text says "decorrido um ano" and sets no last day. -/
def reportDueDates (celebrated : Date) (termMonths : Nat) : List Date :=
  (List.range (termMonths / 12)).map (fun i => addMonths celebrated (12 * (i + 1)))

/-- Source: DL 37/2018 [corpo] art. 68 n.º 3 (vigor 1900-01-01). An amendment that increases the global amount of the
financing needs an aditamento with the homologations of art. 65 n.ºs 1 and 2. -/
def amendmentNeedsHomologation (oldTotal newTotal : Cents) : Bool := oldTotal < newTotal

/-- No agreement of valid duration needs more than six reports. -/
theorem at_most_six_reports (c : Date) (m : Nat) (h : agreementTermValid (some m) = true) :
    (reportDueDates c m).length ≤ 6 := by
  unfold agreementTermValid at h
  simp at h
  unfold reportDueDates
  simp
  omega

/-- Every report date falls within the term of the agreement. -/
theorem reports_within_term (c : Date) (m : Nat) (d : Date) (hd : d ∈ reportDueDates c m) :
    d ≤ agreementEnd c m := by
  unfold reportDueDates at hd
  simp only [List.mem_map, List.mem_range] at hd
  obtain ⟨i, hi, rfl⟩ := hd
  exact addMonths_mono c (by omega)

/-! ## Art. 72 -/

/-- Facts about a financed dwelling under the special regime of affectation. -/
structure Affectation where
  /-- The beneficiary is one of the entities of art. 26 a) to c) (the only ones bound by art. 72 n.º 1). -/
  entityArt26abc : Bool
  /-- n.º 2: the unit is a residential unit (counted from the last use of the financing). -/
  residentialUnit : Bool
  /-- Rehabilitation of units already rented. -/
  rehabOfRentedUnits : Bool
  /-- Date of the auto de receção provisória das obras. -/
  provisionalReception : Date
  /-- Date of the first lease, subconcession or cession, or of the constitution of propriedade resolúvel. -/
  firstContract : Date
  /-- Date of the last use of the financing. -/
  lastUseOfFinancing : Date
  /-- The loan has a term longer than the 20 years. -/
  loanTermExceeds20Years : Bool
  /-- Date of full repayment of the loan, if it has occurred. -/
  fullRepayment : Option Date

/-- Source: DL 37/2018 [corpo] art. 72 n.ºs 1 and 2 (vigor 2025-04-01). Date from which the 20 years are counted. -/
def affectationStart (a : Affectation) : Date :=
  if a.residentialUnit then a.lastUseOfFinancing
  else if a.rehabOfRentedUnits then a.provisionalReception
  else a.firstContract

/-- Source: DL 37/2018 [corpo] art. 72 n.º 1 (vigor 2025-04-01). Last day of the 20-year period. -/
def affectationEnd (a : Affectation) : Date := addYears (affectationStart a) 20

/-- Source: DL 37/2018 [corpo] art. 72 n.ºs 1 and 2 (vigor 2025-04-01). The entity may stop using the dwelling for the
financed purpose on `d` only after the 20 years have elapsed and, if the loan term exceeds that period, only after the
loan has been fully repaid. -/
def mayDisaffect (a : Affectation) (d : Date) : Bool :=
  !a.entityArt26abc ||
    (affectationEnd a < d &&
      (!a.loanTermExceeds20Years ||
        (match a.fullRepayment with
         | some r => r ≤ d
         | none => false)))

/-- Disaffectation is never possible within the 20 years. -/
theorem no_disaffectation_within_period (a : Affectation) (d : Date) (hb : a.entityArt26abc = true)
    (h : mayDisaffect a d = true) : affectationEnd a < d := by
  unfold mayDisaffect at h
  simp [hb] at h
  exact h.1

/-- With a loan longer than the period, repayment is a further condition. -/
theorem long_loan_needs_repayment (a : Affectation) (d : Date) (hb : a.entityArt26abc = true)
    (hl : a.loanTermExceeds20Years = true) (h : mayDisaffect a d = true) : ∃ r, a.fullRepayment = some r ∧ r ≤ d := by
  unfold mayDisaffect at h
  simp [hb, hl] at h
  obtain ⟨_, h2⟩ := h
  revert h2
  cases a.fullRepayment <;> simp

/-- Source: DL 37/2018 [corpo] art. 72 n.º 3 (vigor 2025-04-01). The financing contract is to be considered definitively
breached if the copy of the act (reception, first contract) is not sent to the IHRU within 20 working days of its
celebration. -/
def definitivelyBreached (cal : Nat → Bool) (celebration : Date) (sent : Option Date) (today : Date) : Bool :=
  match sent with
  | some d => !withinWorkingDays cal celebration 20 d
  | none => !withinWorkingDays cal celebration 20 today

/-- Contract of Friday, 30 October 2026: the 20 working days end on Friday, 27 November, and a copy
sent on Saturday is late. -/
example :
    let r := fun d => definitivelyBreached calendario.biz ⟨2026, 10, 30⟩ (some d) d
    r ⟨2026, 11, 27⟩ = false ∧ r ⟨2026, 11, 28⟩ = true := by decide +kernel

/-! ## Art. 73 -/

/-- A dwelling financed under art. 25 / art. 26 d), e). -/
structure Dwelling73 where
  /-- Beneficiary is one of the persons/entities of art. 25 or of art. 26 d), e). -/
  inScope : Bool
  comparticipation : Cents
  /-- Date of the acquisition or of the last use of the financing for works. -/
  periodStart : Date
  /-- The dwelling was transferred under propriedade resolúvel. -/
  resoluble : Bool

/-- Source: DL 37/2018 [corpo] art. 73 n.º 1 (vigor 2025-04-01). Last day of the 15-year period. -/
def alienationEnd (h : Dwelling73) : Date := addYears h.periodStart 15

/-- Source: DL 37/2018 [corpo] art. 73 n.º 8 (vigor 2025-04-01). Excluded from the regime: dwellings with a
comparticipation below 5 000 EUR and gratuitous transfers to members of the beneficiary's household. -/
def regimeCovers (h : Dwelling73) (gratuitousToHouseholdMember : Bool) : Bool :=
  h.inScope && !(h.comparticipation < 500000) && !gratuitousToHouseholdMember

/-- Source: DL 37/2018 [corpo] art. 73 n.ºs 1 and 10 (vigor 2025-04-01). The regime is in force on `d`: within the 15
years and not lapsed by a dação or executory sale to pay mortgage debts. -/
def regimeInForce (h : Dwelling73) (d : Date) (lapsedByExecution : Bool) : Bool :=
  d ≤ alienationEnd h && !lapsedByExecution

/-- Source: DL 37/2018 [corpo] art. 73 n.º 9 (vigor 2025-04-01). For propriedade resolúvel, full early payment of the price
before the end of the 15 years is a transmission subject to the regime. -/
def earlyPaymentIsTransmission (h : Dwelling73) (paidInFull : Bool) (payment : Date) : Bool :=
  h.resoluble && paidInFull && payment ≤ alienationEnd h

/-- A reply of the municipality or the IHRU to the intention to transfer. -/
inductive Reply
  | exercise
  | renounce
  deriving DecidableEq, Repr

/-- Source: DL 37/2018 [corpo] art. 73 n.ºs 2 and 4 (vigor 2025-04-01). The reply that counts on
`today`: the one already received within 15 working days of the communication; no (timely) answer
is a renunciation, once the 15 days are over. While they run without an answer there is none. -/
def effectiveReply (cal : Nat → Bool) (communication today : Date) (reply : Option (Date × Reply)) :
    Option Reply :=
  let silence := if withinWorkingDays cal communication 15 today then none else some .renounce
  match reply with
  | some (d, r) =>
      if d ≤ today ∧ withinWorkingDays cal communication 15 d = true then some r else silence
  | none => silence

/-- Who ends up acquiring or whether the owner may sell freely. -/
inductive Outcome73
  | municipalityBuys
  | ihruBuys
  | freeSaleAfterPayments
  deriving DecidableEq, Repr

/-- Source: DL 37/2018 [corpo] art. 73 n.ºs 2, 4 and 5 (vigor 2025-04-01). The municipality has
the option first; if it renounces the IHRU has the same right; if both renounce the beneficiary
may sell to a third party on paying IHRU and AT. `none` while an answer is awaited. -/
def outcome (muni ihru : Option Reply) : Option Outcome73 :=
  match muni, ihru with
  | some .exercise, _ => some .municipalityBuys
  | some .renounce, some .exercise => some .ihruBuys
  | some .renounce, some .renounce => some .freeSaleAfterPayments
  | _, _ => none

/-- Communication on Monday, 2 November 2026, without answers: no free sale on the same day. The 15
working days end on the 23rd, and silence is a renunciation from the 24th. -/
example :
    let r := fun today => effectiveReply calendario.biz ⟨2026, 11, 2⟩ today none
    outcome (r ⟨2026, 11, 2⟩) (r ⟨2026, 11, 2⟩) = none ∧ r ⟨2026, 11, 23⟩ = none ∧
      r ⟨2026, 11, 24⟩ = some .renounce := by decide +kernel

/-- Communication on Friday, 6 November 2026: the 15 working days end on Friday the 27th. On
Saturday there is a renunciation, and an answer of Sunday the 29th does not count. -/
example :
    let r := fun today => effectiveReply calendario.biz ⟨2026, 11, 6⟩ today
    r ⟨2026, 11, 27⟩ none = none ∧ r ⟨2026, 11, 28⟩ none = some .renounce ∧
      r ⟨2026, 11, 27⟩ (some (⟨2026, 11, 27⟩, .exercise)) = some .exercise ∧
      r ⟨2026, 11, 30⟩ (some (⟨2026, 11, 29⟩, .exercise)) = some .renounce := by decide +kernel

/-- Source: DL 37/2018 [corpo] art. 73 n.º 3 (vigor 2025-04-01). Maximum price, reading A: (sale value minus
comparticipation) updated by the cumulative consumer price factor `f` (100000 = unchanged). Units of 10^-5 cent. -/
def maxPriceA (sale comparticipation : Cents) (f : Rate) : Int := (sale - comparticipation) * f

/-- Source: DL 37/2018 [corpo] art. 73 n.º 3 (vigor 2025-04-01). Maximum price, reading B: sale value minus the
comparticipation after update by the factor `f`. Units of 10^-5 cent. -/
def maxPriceB (sale comparticipation : Cents) (f : Rate) : Int := sale * 100000 - comparticipation * f

/-- The two readings of art. 73 n.º 3 coincide when prices do not change and differ as soon as they do. -/
theorem price_readings (sale comp : Cents) (f : Rate) :
    maxPriceA sale comp f - maxPriceB sale comp f = sale * (f - 100000) := by
  unfold maxPriceA maxPriceB
  have e1 : (sale - comp) * f = sale * f - comp * f := Int.sub_mul _ _ _
  have e2 : sale * (f - 100000) = sale * f - sale * 100000 := Int.mul_sub _ _ _
  rw [e1, e2]
  omega

/-- With positive prices and inflation, reading A allows a strictly higher price than reading B. -/
theorem readings_differ_with_inflation (sale comp : Int) (f : Int) (hs : 0 < sale) (hf : 100000 < f) :
    maxPriceB sale comp f < maxPriceA sale comp f := by
  have := price_readings sale comp f
  have hf' : 0 < f - 100000 := by omega
  have : 0 < sale * (f - 100000) := Int.mul_pos hs hf'
  omega

/-- Nothing is due when the regime does not cover the transfer (n.º 8) or the 15 years are over
(n.º 1). `none` if a dação or a forced sale ended the regime before that: n.º 10 has its own rule.
Units of 10^-5 cent.
Source: DL 37/2018 [corpo] art. 73 n.ºs 5 and 6 (vigor 2025-04-01). Amount (IHRU comparticipation
or AT's IVA reduction) due on a sale to a third party: updated by the civil default-interest
percentage `pct` (milli-percent) if the transfer happens in the first 8 years, otherwise plain. -/
def paymentDue (h : Dwelling73) (amount : Cents) (pct : Rate) (transfer : Date)
    (gratuitousToHouseholdMember lapsedByExecution : Bool) : Option Int :=
  if !regimeCovers h gratuitousToHouseholdMember || !regimeInForce h transfer false then some 0
  else if lapsedByExecution then none
  else if transfer ≤ addYears h.periodStart 8 then some (amount * (100000 + pct))
  else some (amount * 100000)

/-- Bought in 2020 with 30 000 €: a sale in 2030 pays them, and one in 2040 pays nothing. A forced
sale in 2030 follows the rule of n.º 10. -/
example :
    let h : Dwelling73 := ⟨true, 3000000, ⟨2020, 5, 4⟩, false⟩
    paymentDue h 3000000 4000 ⟨2030, 5, 4⟩ false false = some (3000000 * 100000) ∧
      paymentDue h 3000000 4000 ⟨2040, 5, 4⟩ false false = some 0 ∧
      paymentDue h 3000000 4000 ⟨2030, 5, 4⟩ false true = none := by decide

/-- After the eighth year, and while the regime is in force, the amount is due without update. -/
theorem payment_update_only_early (h : Dwelling73) (amount : Cents) (pct : Rate) (d : Date)
    (hc : regimeCovers h false = true) (hf : regimeInForce h d false = true)
    (hd : ¬ d ≤ addYears h.periodStart 8) :
    paymentDue h amount pct d false false = some (amount * 100000) := by
  simp [paymentDue, hc, hf, hd]

/-- The second step: after the 15 years nothing is due. -/
theorem nothing_due_after_fifteen_years (h : Dwelling73) (amount : Cents) (pct : Rate) (d : Date)
    (g l : Bool) (hd : ¬ d ≤ alienationEnd h) : paymentDue h amount pct d g l = some 0 := by
  simp [paymentDue, regimeInForce, hd]

/-- Cliff: for a positive amount and rate, a covered transfer up to the end of the eighth year costs
strictly more than one after it. -/
theorem cliff_after_eight_years (h : Dwelling73) (amount pct : Int) (ha : 0 < amount) (hp : 0 < pct)
    (hc : regimeCovers h false = true) (d1 d2 : Date) (h1 : d1 ≤ addYears h.periodStart 8)
    (h2 : ¬ d2 ≤ addYears h.periodStart 8) :
    ∃ late early, paymentDue h amount pct d2 false false = some late ∧
      paymentDue h amount pct d1 false false = some early ∧ late < early := by
  have hf : regimeInForce h d1 false = true := by
    have h15 : d1 ≤ alienationEnd h := Nat.le_trans h1 (addMonths_mono h.periodStart (by omega))
    simp [regimeInForce, h15]
  have := Int.mul_pos ha hp
  have early : paymentDue h amount pct d1 false false = some (amount * (100000 + pct)) := by
    simp [paymentDue, hc, hf, h1]
  by_cases h3 : regimeInForce h d2 false = true
  · refine ⟨amount * 100000, _, payment_update_only_early h amount pct d2 hc h3 h2, early, ?_⟩
    rw [Int.mul_add]
    omega
  · refine ⟨0, _, by simp [paymentDue, h3], early, ?_⟩
    rw [Int.mul_add]
    omega

/-- Source: DL 37/2018 [corpo] art. 73 n.ºs 7 and 11 (vigor 2025-04-01). Heirs of direct beneficiaries may take over the
solution if they were in the household or will lease the dwelling (Programa de Arrendamento Acessível); otherwise the sums
granted must be returned. -/
def heirsMayAssume (wasInHousehold destinedToLease : Bool) : Bool := wasInHousehold || destinedToLease

/-- Source: DL 37/2018 [corpo] art. 73 n.º 11 (vigor 2025-04-01). The sums granted are to be returned when the heirs do not
qualify. -/
def sumsMustBeReturned (wasInHousehold destinedToLease : Bool) : Bool := !heirsMayAssume wasInHousehold destinedToLease

/-- Source: DL 37/2018 [corpo] art. 73 n.º 12 (vigor 2025-04-01). A dwelling leased under n.ºs 7 or 11 is also under the
regime of affectation for 15 years from the acquisition or last use of the financing. -/
def leasedDwellingAffected (h : Dwelling73) (leasedUnderN7OrN11 : Bool) (d : Date) : Bool :=
  leasedUnderN7OrN11 && d ≤ alienationEnd h

/-! ## Art. 80 -/

/-- The right over land that is transferred. -/
inductive LandRight
  | fullOwnership
  | surfaceRight
  deriving DecidableEq, Repr

/-- The transferor. -/
inductive Transferor
  | municipality
  | ihru
  deriving DecidableEq, Repr

/-- Source: DL 37/2018 [corpo] art. 80 n.º 3 (vigor 1900-01-01). Cap in milli-percent of the art. 54 reference value:
90 % for full ownership, 80 % for the surface right. -/
def capPct : LandRight → Rate
  | .fullOwnership => 90000
  | .surfaceRight => 80000

/-- Source: DL 37/2018 [corpo] art. 80 n.º 3 (vigor 1900-01-01). Alternative reading: 90 % for the municipality and 80 %
for the IHRU, whatever the right. -/
def capPctBySeller : Transferor → Rate
  | .municipality => 90000
  | .ihru => 80000

/-- Source: DL 37/2018 [corpo] art. 80 n.ºs 3 and 4 (vigor 1900-01-01). A price is allowed if it is not negative and at
most the cap; a lower price is permitted (n.º 4, "preços reduzidos"). -/
def priceAllowed (r : LandRight) (reference price : Cents) : Bool :=
  0 ≤ price && price * 100000 ≤ reference * capPct r

/-- How land is transmitted. -/
inductive Consideration
  | price (p : Cents)
  | free
  | exchangeForDwellings

/-- Source: DL 37/2018 [corpo] art. 80 n.º 4 (vigor 1900-01-01). Free transfer or exchange for dwellings in the buildings
to be built is allowed to the extent that the viability of the solution requires it; a price is bound by the cap. -/
def transferAllowed (r : LandRight) (reference : Cents) (viabilityRequires : Bool) : Consideration → Bool
  | .price p => priceAllowed r reference p
  | .free => viabilityRequires
  | .exchangeForDwellings => viabilityRequires

/-- A free transfer does not conflict with the cap: price zero is always within it for a non-negative reference. -/
theorem zero_price_within_cap (r : LandRight) (reference : Cents) (h : 0 ≤ reference) :
    priceAllowed r reference 0 = true := by
  unfold priceAllowed capPct
  cases r <;> simp <;> exact Int.mul_nonneg h (by decide)

/-- The surface right is capped lower than full ownership: a price allowed for it is allowed for full ownership too
(for a non-negative reference value), and not conversely. -/
theorem surface_price_allowed_implies_full (reference price : Int) (h0 : 0 ≤ reference)
    (h : priceAllowed .surfaceRight reference price = true) : priceAllowed .fullOwnership reference price = true := by
  unfold priceAllowed capPct at *
  simp at h ⊢
  obtain ⟨h1, h2⟩ := h
  refine ⟨h1, ?_⟩
  have h2' : price * 100000 ≤ reference * 80000 := h2
  show price * 100000 ≤ reference * 90000
  omega

theorem full_price_not_always_surface : ∃ reference price : Int, 0 ≤ reference ∧
    priceAllowed .fullOwnership reference price = true ∧ priceAllowed .surfaceRight reference price = false :=
  ⟨100000, 90000, by decide, by decide, by decide⟩

/-- The two readings of "respetivamente" give different caps, e.g. full ownership bought from the IHRU. -/
theorem cap_readings_differ : capPct .fullOwnership ≠ capPctBySeller .ihru ∧
    capPct .surfaceRight ≠ capPctBySeller .municipality := by decide

/-! ## Art. 82 -/

/-- Source: DL 37/2018 [corpo] art. 82 n.º 1 (vigor 2025-04-01). Annual global amount: the budget allocation plus the
balances of previous years. -/
def annualGlobal (allocation priorBalances : Cents) : Cents := allocation + priorBalances

/-- Source: DL 37/2018 [corpo] art. 82 n.º 1 (vigor 2025-04-01). Management commission, reading 1: 2 % of the dotação
that includes the commission itself (`total`). Units of 10^-5 cent. -/
def commissionOfTotal (total : Cents) : Int := total * 2000

/-- Source: DL 37/2018 [corpo] art. 82 n.º 1 (vigor 2025-04-01). Management commission, reading 2: 2 % of the amount
for comparticipations. Units of 10^-5 cent. -/
def commissionOfComparticipations (comparticipations : Cents) : Int := comparticipations * 2000

/-- If the commission is 2 % of a total that contains it, it is 2/98 of the comparticipations, hence larger than 2 % of
them: the readings differ whenever there is money to distribute. -/
theorem commission_readings_differ (c comm : Int) (hc : 0 < c)
    (h : comm * 100000 = (c + comm) * 2000) : 100 * comm > 2 * c := by
  omega

/-- Source: DL 37/2018 [corpo] art. 82 n.ºs 6 and 7 (vigor 2025-04-01). Candidatures outside the Aviso that meet all its
requirements and complete (lease included) by 2026-06-30 are funded at 100 % of eligible expenses up to the specific
dotação; once it is exhausted they get the ordinary limits of the 1.º Direito (n.º 7). -/
def fullFundingOutsideAviso (meetsAllRequirements : Bool) (completion : Date) (dotacaoExhausted : Bool) : Bool :=
  meetsAllRequirements && completion ≤ ⟨2026, 6, 30⟩ && !dotacaoExhausted

/-! ## Art. 83 -/

/-- Source: DL 37/2018 [corpo] art. 83 n.ºs 3 and 4 (vigor 2025-11-01). Funding rate (milli-percent) of an eligible
candidature submitted under Aviso 01/C02-i01/2021 but not covered by PRR funds: 100 % up to the dotação if completion is by
2026-06-30; once the dotação is exhausted, 60 % if completion is by 2030-12-31. `none` = no rate in these paragraphs. -/
def rateN3N4 (dotacaoExhausted : Bool) (completion : Date) : Option Rate :=
  if dotacaoExhausted then
    (if completion ≤ ⟨2030, 12, 31⟩ then some 60000 else none)
  else
    (if completion ≤ ⟨2026, 6, 30⟩ then some 100000 else none)

/-- Source: DL 37/2018 [corpo] art. 83 n.º 5 (vigor 2025-11-01). Funding rate (milli-percent) of candidatures already approved
or contracted under the Aviso that are converted: 85 % (until 2026-12-31), 75 % (2027-06-30), 65 % (2027-12-31),
60 % (2030-12-31). `none` if completion is later. -/
def rateN5 (completion : Date) : Option Rate :=
  if completion ≤ ⟨2026, 12, 31⟩ then some 85000
  else if completion ≤ ⟨2027, 6, 30⟩ then some 75000
  else if completion ≤ ⟨2027, 12, 31⟩ then some 65000
  else if completion ≤ ⟨2030, 12, 31⟩ then some 60000
  else none

/-- Source: DL 37/2018 [corpo] art. 83 n.º 6 (vigor 2025-11-01). After hearing the beneficiaries,
the IHRU may reduce the percentage when it finds delays that breach the deadlines of n.º 3; never
above the original rate. The text has no table for these candidatures. -/
def reductionAllowedN3 (ihruFoundDelays beneficiariesHeard : Bool) (original reduced : Rate) :
    Bool :=
  ihruFoundDelays && beneficiariesHeard && reduced ≤ original

/-- Source: DL 37/2018 [corpo] art. 83 n.º 6 (vigor 2025-11-01). The same for the candidatures of
n.º 5: the reduced percentage is that of the table of n.º 5 for the real date of completion. -/
def reductionAllowedN5 (ihruFoundDelays beneficiariesHeard : Bool) (original reduced : Rate)
    (completion : Date) : Bool :=
  ihruFoundDelays && beneficiariesHeard && reduced ≤ original && rateN5 completion == some reduced

/-- A candidature at 85 % completed in December 2027 goes down to 65 %, and not to 10 %. -/
example : reductionAllowedN5 true true 85000 65000 ⟨2027, 12, 15⟩ = true ∧
    reductionAllowedN5 true true 85000 10000 ⟨2027, 12, 15⟩ = false := by decide

/-- Source: DL 37/2018 [corpo] art. 83 n.º 7 (vigor 2025-11-01). A solution completing after 2030-12-31 may be converted
to the general financing regime. -/
def mayConvertToGeneralRegime (completion : Date) : Bool := ⟨2030, 12, 31⟩ < completion

theorem key_lit (y m d : Nat) : (⟨y, m, d⟩ : Date).key = y * 10000 + m * 100 + d := rfl

/-- The rate of n.º 5 never rises when completion is later. -/
theorem rateN5_antitone (d1 d2 : Date) (h : d1 ≤ d2) : (rateN5 d2).getD 0 ≤ (rateN5 d1).getD 0 := by
  rw [le_iff_key] at h
  unfold rateN5
  simp only [le_iff_key, key_lit, Nat.reduceMul, Nat.reduceAdd]
  by_cases a1 : d1.key ≤ 20261231 <;> by_cases a2 : d1.key ≤ 20270630 <;>
  by_cases a3 : d1.key ≤ 20271231 <;> by_cases a4 : d1.key ≤ 20301231 <;>
  by_cases b1 : d2.key ≤ 20261231 <;> by_cases b2 : d2.key ≤ 20270630 <;>
  by_cases b3 : d2.key ≤ 20271231 <;> by_cases b4 : d2.key ≤ 20301231 <;>
  first
  | (exfalso; omega)
  | simp [a1, a2, a3, a4, b1, b2, b3, b4]

/-- When a rate is due under n.º 5 it lies between 60 % and 85 %. -/
theorem rateN5_bounds (d : Date) (r : Int) (h : rateN5 d = some r) : 60000 ≤ r ∧ r ≤ 85000 := by
  unfold rateN5 at h
  simp only [le_iff_key, key_lit, Nat.reduceMul, Nat.reduceAdd] at h
  by_cases a1 : d.key ≤ 20261231 <;> by_cases a2 : d.key ≤ 20270630 <;>
  by_cases a3 : d.key ≤ 20271231 <;> by_cases a4 : d.key ≤ 20301231 <;>
  simp [a1, a2, a3, a4] at h <;> (subst h; exact ⟨by decide, by decide⟩)

/-- N.º 5 and n.º 7 partition the completion dates: either a rate is due, or conversion to the general regime is open. -/
theorem rateN5_none_iff (d : Date) : rateN5 d = none ↔ mayConvertToGeneralRegime d = true := by
  unfold rateN5 mayConvertToGeneralRegime
  simp only [le_iff_key, LT.lt, Date.key]
  split <;> (try split) <;> (try split) <;> (try split) <;> simp_all <;> omega

/-- N.ºs 3-4 leave candidatures completing between 2026-07-01 and 2030-12-31 without an automatic rate while the 100 %
dotação is not exhausted, and n.º 7 does not cover them yet (n.º 6 only reduces). -/
theorem no_automatic_funding_gap (d : Date) (h1 : ⟨2026, 6, 30⟩ < d) (h2 : d ≤ ⟨2030, 12, 31⟩) :
    rateN3N4 false d = none ∧ mayConvertToGeneralRegime d = false := by
  unfold rateN3N4 mayConvertToGeneralRegime
  simp only [le_iff_key, LT.lt, Date.key] at *
  constructor
  · simp
    omega
  · simp
    omega

/-! ## Art. 83-A -/

/-- Stage of development of a housing solution. -/
inductive Phase
  | concretized
  | inWorks
  | inAcquisition
  | inLeaseForSublet
  | tenderOngoing
  | budgetedWithoutTender
  | projectsCompleted
  | other
  deriving DecidableEq, Repr

/-- A candidature to be ordered under art. 83-A. -/
structure Candidature where
  phase : Phase
  /-- The lease contract is signed, or none is applicable. -/
  leaseSignedIfApplicable : Bool
  /-- Forecast date of completion (lease contract included where applicable). -/
  forecastCompletion : Date
  submitted : Date

/-- Source: DL 37/2018 [corpo] art. 83-A n.º 2 (vigor 2025-11-01). Priority class (1 = a), 2 = b),
3 = c), 4 = d)) of a candidature of art. 83 n.º 3; `none` if it fits no class. A concretized
solution whose applicable lease is not signed does not fit a). -/
def priority (c : Candidature) : Option Nat :=
  match c.phase with
  | .concretized => if c.leaseSignedIfApplicable then some 1 else none
  | .inWorks | .inAcquisition | .inLeaseForSublet =>
      if c.forecastCompletion ≤ ⟨2025, 6, 30⟩ then some 2
      else if c.forecastCompletion ≤ ⟨2026, 6, 30⟩ then some 3
      else none
  | .tenderOngoing | .budgetedWithoutTender | .projectsCompleted =>
      if c.forecastCompletion ≤ ⟨2026, 6, 30⟩ then some 4 else none
  | .other => none

/-- Source: DL 37/2018 [corpo] art. 83-A n.ºs 2 and 3 (vigor 2025-11-01). `a` is dealt with before `b`: a better
priority class, or the same class and an older submission date. -/
def ranksBefore (a b : Candidature) : Bool :=
  match priority a, priority b with
  | some pa, some pb => decide (pa < pb) || (decide (pa = pb) && decide (a.submitted.key < b.submitted.key))
  | _, _ => false

/-- The order is asymmetric. -/
theorem ranksBefore_asymm (a b : Candidature) (h : ranksBefore a b = true) : ranksBefore b a = false := by
  unfold ranksBefore at *
  cases hpa : priority a <;> cases hpb : priority b <;> simp_all <;> omega

/-- The order is transitive. -/
theorem ranksBefore_trans (a b c : Candidature) (h1 : ranksBefore a b = true) (h2 : ranksBefore b c = true) :
    ranksBefore a c = true := by
  unfold ranksBefore at *
  cases hpa : priority a <;> cases hpb : priority b <;> cases hpc : priority c <;> simp_all <;> omega

/-- Within one priority class the older submission goes first. -/
theorem older_first (a b : Candidature) (p : Nat) (ha : priority a = some p) (hb : priority b = some p)
    (h : a.submitted.key < b.submitted.key) : ranksBefore a b = true := by
  unfold ranksBefore
  simp [ha, hb, h]

/-- Candidatures of the same class submitted on the same date are not ordered by the text. -/
theorem tie_unresolved (a b : Candidature) (p : Nat) (ha : priority a = some p) (hb : priority b = some p)
    (h : a.submitted.key = b.submitted.key) : ranksBefore a b = false ∧ ranksBefore b a = false := by
  unfold ranksBefore
  simp [ha, hb, h]

/-- Source: DL 37/2018 [corpo] art. 83-A n.º 4 (vigor 2025-11-01). A candidature submitted under the Aviso may be converted
on communication by the beneficiary or proposal by the IHRU. -/
def conversionMayStart (submittedUnderAviso communicatedByBeneficiary proposedByIhru : Bool) : Bool :=
  submittedUnderAviso && (communicatedByBeneficiary || proposedByIhru)

/-- Source: DL 37/2018 [corpo] art. 83-A n.º 5 (vigor 2025-11-01). Contractual instruments already concluded under the
Aviso and art. 3-A of Portaria 138-C/2021 that are converted are amended; no new candidature is required. -/
def newCandidatureDispensed (instrumentAlreadyConcluded : Bool) : Bool := instrumentAlreadyConcluded

end Law.Acts.DL_37_2018.P002
