import Law.Common
import Law.Prazos.Counting
import Law.SegSocial.AcidentesTrabalho

/-!
# Lei 98/2009 (acidentes de trabalho e doenças profissionais), batch 013

All text from `data/dre.sqlite3`, act `Lei 98/2009 [corpo]`, vigor 1900-01-01 (original wording).

## Articles formalized
* Accidents: art. 17 n.ºs 2–4 (third-party indemnity, subrogation after one year), art. 35 n.ºs 4–6
  (bulletin copies, 30-day delivery, remittance to court), art. 39 n.ºs 2–4, 6 (transport and stay),
  art. 45 n.ºs 1–2 (10-day deposit order, execution), art. 50 (start of TI and of the IP pension, subsidies
  for TI over 30 days), art. 53 n.ºs 2–4, 6 (prestação suplementar), art. 71 n.ºs 3, 7, 9, 11 (annual
  retribution), art. 72 (1/14 instalments, June and November subsidies), art. 82 n.ºs 2, 4 (FAT updates
  from 30 %, 60-day notice), art. 84 n.ºs 1, 6, 7 (caução, 15 days of default), art. 85 n.º 3 (tables + 10 %).
* Occupational diseases: art. 97 n.º 2 (18/30 months), art. 107 (provisional pension), art. 109 n.º 2
  (30-day reimbursement), art. 111 n.ºs 1, 4 (reference retribution, reference date), art. 114 n.º 1
  (80 % + 10 % per dependant), art. 128 (start of the IP pension), art. 139 (≥ 50 %), art. 142 n.º 3
  (8 days), art. 153 (10/30/60 days).
* Rehabilitation: art. 156 (10 days to present), art. 158 n.ºs 2, 4, 6, 7 (half-time, 30-day notice,
  refusal grounds), art. 163 n.ºs 3–4 (2× dismissal indemnity; 50 % up to 12 × 1,1 IAS / 1,1 IAS),
  art. 164 n.º 4 (two-year agreements).

## Modelling choices and readings
* Periods in days: «Os prazos fixados para as normas relativas aos acidentes de trabalho contam-se
  nos termos previstos no Código de Processo Civil e os previstos para as doenças profissionais são
  contados nos termos do Código do Procedimento Administrativo» (art. 180). For an accident the days
  are continuous and stop in the judicial holidays (CPC art. 138); for an occupational disease they
  are working days (CPA art. 87). In both an end on a closed day moves (`fimPrazo`).
* Situation of each period: arts. 35 n.º 5 and 45 n.º 1 are accident rules; arts. 109 n.º 2, 142
  n.º 3 and 153 are occupational-disease rules; art. 156 n.º 1 covers both and takes the
  situation.
* Art. 45 n.º 1: the period is set by the judge in the accident action, which is urgent (CPT art. 26
  n.º 1 e)), so it also runs in the judicial holidays (CPC art. 138 n.º 1).
* Art. 35 n.º 5: the delivery of the bulletins is not an act of a case, and it can be argued that
  the suspension in the judicial holidays does not fit it. The letter of art. 180 makes no
  exception.
* Arts. 82 n.º 4 and 158 n.º 6 are notices. A notice keeps a minimum distance before a fact; it is
  not a «prazo» with a last day for an act, as that of art. 35 n.º 5 is. So they are read as outside
  art. 180: continuous days, counted back. Other reading: art. 180 covers them too, and the days are
  those of the CPC (82) or of the code of the situation (158), as `antecedenciaArt180` counts them.
* The year of art. 17 n.º 4 is a period to sue, and the 3rd day of the month of art. 72 n.º 1 a
  date to pay: both pass from a closed day to the next working day (CPC art. 138 n.º 2). So does the
  year of art. 128 n.º 2 b), a period to file a request in an occupational-disease case (art. 180,
  CPA art. 87 f)).
* Money in cents; rates and degrees in milli-percent (100 % = 100000). Products of cents and rates are kept
  exact (units stated per definition); IAS and the dismissal indemnity are parameters.
* Art. 17 n.ºs 2–3: n.º 2 applies when the third-party indemnity is strictly greater than the employer's
  obligation, n.º 3 when it is strictly lower; at equality neither applies literally, and the continuous
  reading (the employer owes nothing more, no reimbursement) is used. Reimbursement in the n.º 3 case of
  amounts the employer paid beyond its residual obligation is not regulated and is set to 0.
* Art. 45 n.º 1: "injustificadamente" is read as qualifying both the refusal/delay and the missing deposit.
* Art. 50 n.º 3: the proportional subsidies are returned as a numerator (subsidy × rate × days); the
  denominator (year length × 100000) is not fixed by the text.
* Art. 53 n.º 6: the six hours are the sum over the qualifying helpers (n.º 4 excludes non-autonomous ones).
* Art. 82 n.º 4 and art. 158 n.º 6: "N dias antes / com a antecedência de N dias" means at least N days before.
* Art. 97 n.º 2: incapacity months counted as completed months; after 30 months it is permanent whatever the
  clinical opinion.
* Art. 128 n.º 1: "não podendo ser anterior à data do requerimento ou da participação obrigatória" is read as
  the earlier of the two (either is enough), which n.º 3 supports; the other reading is compared in
  `art128_readings_differ`.

## Findings
None. Proved properties: `thirdParty_total` (n.ºs 2–3 of art. 17 give the victim exactly the larger of the
two indemnities), `subrogation_blocked_by_timely_suit`, `bulletin_copies_match` (art. 35 n.ºs 4–5),
`tiSubsidy_cliff` (art. 50 n.º 3: day 30 → nothing, day 31 → subsidies for all 31 days),
`unqualified_helper_irrelevant`, `base71_ge_min`, `instalments_sum_14`, `caucao_tables_plus10`,
`dp_vs_accident_conversion` (art. 97 vs art. 22), `pneumoTB_eq_ipa` / `pneumoTB_gt_ita` (art. 114 is the IPA
scale of art. 48 n.º 3 a) and always above ordinary TI), `annual111_eq_annual71`, `art128_readings_differ`,
`publicShare_cap_binds_iff`.

## Left out
Art. 17 n.ºs 1, 5, art. 35 n.ºs 1–3, 7, art. 39 n.ºs 1, 5, art. 45 n.º 3, art. 53 n.ºs 1, 5, art. 71 n.ºs 1–2,
4–6, 8, 10, art. 82 n.ºs 1, 3, art. 84 n.ºs 2–5, art. 85 n.ºs 1–2, art. 97 n.ºs 1, 3, art. 109 n.º 1 (only as
Bool inputs), art. 111 n.ºs 2–3, art. 114 n.ºs 2–3, art. 142 n.ºs 1–2, 4, art. 158 n.ºs 1, 3, 5, art. 163
n.ºs 1–2, 5–8, art. 164 n.ºs 1–3, 5: qualitative, competence or procedure with no decidable condition, or
judgment ("prudente arbítrio", "razões ponderosas") taken as inputs where they gate a rule.
-/

namespace Law.Acts.Lei_98_2009.P013

open Law
open Law.Prazos (addMonths cpaEnd cpcEnd pt roll)
open Law.SegSocial.AcidentesTrabalho (ipaRate itaRate tiMaxMonths)

/-- The two situations art. 180 tells apart to count periods. -/
inductive Situacao
  | acidente
  | doencaProfissional
  deriving DecidableEq, Repr

/-- Last day of a period of `n` days that starts with an event on `inicio`: by the CPC for accidents
at work (suspended in the judicial holidays), by the CPA for occupational diseases (working days).

Source: Lei 98/2009 [corpo] art. 180 (vigor 1900-01-01);
Lei 41/2013 [anexo] art. 138 n.ºs 1 e 2 (vigor 1900-01-01);
DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def fimPrazo (s : Situacao) (inicio n : Nat) : Nat :=
  match s with
  | .acidente => cpcEnd pt false inicio n
  | .doencaProfissional => cpaEnd pt false inicio n

/-- At least `n` counted days from the day of the notice, included, to the eve of the event: the
reading in which art. 180 also governs notices.

Source: Lei 98/2009 [corpo] art. 180 (vigor 1900-01-01). -/
def antecedenciaArt180 (s : Situacao) (aviso evento n : Nat) : Bool :=
  let conta := match s with
    | .acidente => fun d => !pt.fer d
    | .doencaProfissional => pt.biz
  decide (n ≤ ((List.range (evento - aviso)).filter fun k => conta (aviso + k)).length)

/-! ## Art. 17: accident caused by another worker or a third party -/

/-- Outcome for the employer after the victim receives a third-party indemnity. -/
structure ThirdPartyOutcome where
  employerOwes : Cents
  reimbursement : Cents
  deriving Repr

/-- Source: Lei 98/2009 [corpo] art. 17 n.ºs 2–3 (vigor 1900-01-01). Third-party indemnity above the
employer's obligation discharges it and entitles it to reimbursement of what it paid; below it, the exclusion
is limited to the third-party amount. `due` = employer's obligation, `third` = third-party indemnity,
`paid` = what the employer already paid or spent. -/
def thirdPartyOutcome (due third paid : Cents) : ThirdPartyOutcome :=
  if due < third then ⟨0, paid⟩ else ⟨due - third, 0⟩

/-- The victim ends with exactly the larger of the two indemnities: no double recovery, no loss. -/
theorem thirdParty_total (due third paid : Int) :
    third + (thirdPartyOutcome due third paid).employerOwes = max due third := by
  unfold thirdPartyOutcome
  by_cases h : due < third
  · rw [if_pos h]; show third + 0 = max due third; rw [Int.max_def]; split <;> omega
  · rw [if_neg h]; show third + (due - third) = max due third; rw [Int.max_def]; split <;> omega

/-- Last day for the victim to sue the responsible third party: one year from the accident.

Source: Lei 98/2009 [corpo] art. 17 n.º 4 (vigor 1900-01-01);
Lei 41/2013 [anexo] art. 138 n.º 2 (vigor 1900-01-01). -/
def fimDoAnoParaDemandar (accident : Date) : Nat := roll pt.opn (addMonths accident 12).toDays

/-- Source: Lei 98/2009 [corpo] art. 17 n.º 4 (vigor 1900-01-01). The employer or insurer that paid may be
subrogated against the responsible third party if the victim did not sue it within one year of the accident.
`suit` = date the victim sued (if ever); `today` = date subrogation is invoked. -/
def subrogationAllowed (employerPaid : Bool) (accident : Date) (suit : Option Date) (today : Date) : Bool :=
  let limit := fimDoAnoParaDemandar accident
  employerPaid && decide (limit < today.toDays) &&
    (match suit with
     | none => true
     | some s => decide (limit < s.toDays))

/-- Accident on 15 March 2025: the year ends on Sunday, 15 March 2026, and a suit of Monday the 16th
still blocks the subrogation. -/
example :
    subrogationAllowed true ⟨2025, 3, 15⟩ (some ⟨2026, 3, 16⟩) ⟨2026, 5, 4⟩ = false ∧
    subrogationAllowed true ⟨2025, 3, 15⟩ (some ⟨2026, 3, 17⟩) ⟨2026, 5, 4⟩ = true := by
  decide +kernel

/-- A suit by the victim within the year blocks subrogation at any later date. -/
theorem subrogation_blocked_by_timely_suit (p : Bool) (a s t : Date)
    (h : s.toDays ≤ fimDoAnoParaDemandar a) : subrogationAllowed p a (some s) t = false := by
  simp [subrogationAllowed, Nat.not_lt.mpr h]

/-- No subrogation before the year has run, whatever the victim did. -/
theorem subrogation_not_before_year (p : Bool) (a t : Date) (o : Option Date)
    (h : t.toDays ≤ fimDoAnoParaDemandar a) : subrogationAllowed p a o t = false := by
  simp [subrogationAllowed, Nat.not_lt.mpr h]

/-! ## Art. 35: exam and discharge bulletins -/

inductive Bulletin | exame | alta
  deriving DecidableEq, Repr

inductive Recipient | sinistrado | tribunal | entidadeResponsavel
  deriving DecidableEq, Repr

/-- Source: Lei 98/2009 [corpo] art. 35 n.º 4 (vigor 1900-01-01). "O boletim de exame é emitido em triplicado
e o de alta em duplicado." -/
def copies : Bulletin → Nat
  | .exame => 3
  | .alta => 2

/-- Source: Lei 98/2009 [corpo] art. 35 n.º 5 (vigor 1900-01-01). Recipients of the copies: victim, court and
(exam bulletin only) the responsible entity. -/
def recipients : Bulletin → List Recipient
  | .exame => [.sinistrado, .tribunal, .entidadeResponsavel]
  | .alta => [.sinistrado, .tribunal]

theorem bulletin_copies_match (b : Bulletin) : (recipients b).length = copies b := by
  cases b <;> rfl

/-- Copies delivered within 30 days after the acts (day numbers).

Source: Lei 98/2009 [corpo] art. 35 n.º 5 (vigor 1900-01-01); Lei 98/2009 [corpo] art. 180 (vigor
1900-01-01). -/
def bulletinOnTime (actDay deliveryDay : Nat) : Bool :=
  decide (deliveryDay ≤ fimPrazo .acidente actDay 30)

/-- Bulletin of 6 July 2026: delivery on 21 September is in time, on 22 September it is not. -/
theorem bulletinOnTime_example :
    bulletinOnTime (Date.toDays ⟨2026, 7, 6⟩) (Date.toDays ⟨2026, 9, 21⟩) = true ∧
      bulletinOnTime (Date.toDays ⟨2026, 7, 6⟩) (Date.toDays ⟨2026, 9, 22⟩) = false := by
  decide +kernel

/-- Source: Lei 98/2009 [corpo] art. 35 n.ºs 5–6 (vigor 1900-01-01). Whether the bulletin goes to court: for a
victim in charge of an insurer, the central, regional or local administration or another entity exempt from
transferring liability, only when a medical exam is due, the court requests it, or it must accompany the
participation; otherwise "se for caso disso" (`courtCase`). -/
def remitToCourt (insurerOrExempt courtCase medicalExam requested withParticipation : Bool) : Bool :=
  if insurerOrExempt then medicalExam || requested || withParticipation else courtCase

/-! ## Art. 39: transport and stay -/

inductive Trip | tratamento | actoJudicial
  deriving DecidableEq, Repr

/-- Source: Lei 98/2009 [corpo] art. 39 n.º 2 (vigor 1900-01-01). Transport and stay cover trips for
observation and treatment, and for judicial acts unless caused by a request of the victim judged unfounded. -/
def tripCovered (t : Trip) (victimRequestUnfounded : Bool) : Bool :=
  match t with
  | .tratamento => true
  | .actoJudicial => !victimRequestUnfounded

/-- Source: Lei 98/2009 [corpo] art. 39 n.º 3 (vigor 1900-01-01). The victim must use collective transport
unless there is none, urgency makes another more suitable, the doctor so determines, or other weighty reasons. -/
def collectiveRequired (collectiveExists urgency doctorOrder weightyReasons : Bool) : Bool :=
  collectiveExists && !(urgency || doctorOrder || weightyReasons)

/-- Source: Lei 98/2009 [corpo] art. 39 n.º 4 (vigor 1900-01-01). The right extends to a companion when the
victim is under 16 or the lesion or special circumstances require it. -/
def companionCovered (age : Nat) (lesionRequires : Bool) : Bool := decide (age < 16) || lesionRequires

/-- Source: Lei 98/2009 [corpo] art. 39 n.º 6 (vigor 1900-01-01). The legal beneficiary gets transport (not
stay) when required to appear in court or at exams needed to fix his incapacity. -/
def beneficiaryTransport (courtAppearance incapacityExam : Bool) : Bool := courtAppearance || incapacityExam

theorem companion_age_cliff : companionCovered 15 false = true ∧ companionCovered 16 false = false := by
  decide

/-! ## Art. 45: judicial notification and execution -/

/-- Source: Lei 98/2009 [corpo] art. 45 n.º 1 (vigor 1900-01-01). The judge orders a deposit when the
responsible entity unjustifiably refuses or delays the technical aids or fails the deposit of art. 42 n.º 2. -/
def depositOrder (unjustified refusesOrDelays missingDeposit42 : Bool) : Bool :=
  unjustified && (refusesOrDelays || missingDeposit42)

/-- The deposit is due within 10 days of the notification; after that, if not deposited, the
entity is executed. The action is urgent, so the period runs in the judicial holidays.

Source: Lei 98/2009 [corpo] art. 45 n.ºs 1 e 2 (vigor 1900-01-01);
Lei 98/2009 [corpo] art. 180 (vigor 1900-01-01);
DL 480/1999 [anexo] art. 26 n.º 1 e) (vigor 2019-10-09);
Lei 41/2013 [anexo] art. 138 n.ºs 1 e 2 (vigor 1900-01-01). -/
def executionAvailable (notifiedDay today : Nat) (deposited : Bool) : Bool :=
  !deposited && decide (cpcEnd pt true notifiedDay 10 < today)

/-- Notified on 5 March 2026: the tenth day is Sunday 15 March, so the entity can still deposit on
Monday 16 March. -/
theorem executionAvailable_example :
    executionAvailable (Date.toDays ⟨2026, 3, 5⟩) (Date.toDays ⟨2026, 3, 16⟩) false = false ∧
      executionAvailable (Date.toDays ⟨2026, 3, 5⟩) (Date.toDays ⟨2026, 3, 17⟩) false = true := by
  decide +kernel

/-! ## Art. 50: temporary and permanent incapacity -/

/-- Source: Lei 98/2009 [corpo] art. 50 n.º 1 (vigor 1900-01-01). TI is paid for every day, rest days and
holidays included, from the day after the accident up to the last day of incapacity. -/
def tiDays (accident lastDay : Date) : Nat := lastDay.toDays - accident.toDays

/-- Source: Lei 98/2009 [corpo] art. 50 n.º 2 (vigor 1900-01-01). The IP pension is annual and starts the day
after the clinical discharge. -/
def ipPensionStart (alta : Date) : Date := alta.addDays 1

/-- Source: Lei 98/2009 [corpo] art. 50 n.º 3 (vigor 1900-01-01). For TI over 30 days the proportional part of
the holiday and Christmas subsidies is paid, at the percentage of art. 48 n.º 3 d)–e). Numerator
`S × rate × days` (S = annual subsidies, cents; rate in milli-percent). -/
def tiSubsidyNum (S : Cents) (rate : Rate) (days : Nat) : Int :=
  if 30 < days then S * rate * days else 0

/-- Cliff: 30 days of TI give no subsidy at all; 31 give the proportional part for all 31 days. -/
theorem tiSubsidy_cliff (S : Cents) (r : Rate) :
    tiSubsidyNum S r 30 = 0 ∧ tiSubsidyNum S r 31 = S * r * 31 := by
  simp [tiSubsidyNum]

example : tiDays ⟨2024, 3, 10⟩ ⟨2024, 4, 10⟩ = 31 := by decide

/-! ## Art. 53: prestação suplementar for third-person assistance -/

/-- A helper: whether he himself lacks autonomy for basic acts, and his daily hours. -/
structure Helper where
  lacksAutonomy : Bool
  hours : Nat

/-- Source: Lei 98/2009 [corpo] art. 53 n.ºs 3–4, 6 (vigor 1900-01-01). Qualifying daily hours: family members
count as third persons, people lacking autonomy do not; several people may combine. -/
def qualifyingHours (hs : List Helper) : Nat :=
  ((hs.filter (fun h => !h.lacksAutonomy)).map Helper.hours).sum

/-- Source: Lei 98/2009 [corpo] art. 53 n.ºs 2, 6 (vigor 1900-01-01). Eligibility: permanent incapacity from
the accident, unable alone to meet basic daily needs, needing permanent assistance, at least six hours a day. -/
def suplementarEligible (permanentFromAccident cannotMeetBasicNeeds needsPermanentAssistance : Bool)
    (hs : List Helper) : Bool :=
  permanentFromAccident && cannotMeetBasicNeeds && needsPermanentAssistance && decide (6 ≤ qualifyingHours hs)

theorem unqualified_helper_irrelevant (hs : List Helper) (n : Nat) :
    qualifyingHours (⟨true, n⟩ :: hs) = qualifyingHours hs := by
  simp [qualifyingHours]

/-! ## Art. 71: retribution for the calculation -/

structure Pay71 where
  monthly : Cents
  natal : Cents
  ferias : Cents
  otherAnnual : Cents

/-- Source: Lei 98/2009 [corpo] art. 71 n.º 3 (vigor 1900-01-01). Annual retribution = 12 × monthly + Christmas
and holiday subsidies + other regular annual payments. -/
def Pay71.annual (p : Pay71) : Cents := 12 * p.monthly + p.natal + p.ferias + p.otherAnnual

/-- Source: Lei 98/2009 [corpo] art. 71 n.ºs 7, 9, 11 (vigor 1900-01-01). Base: trainees use the average
annual pay of a comparable worker (n.º 7), part-timers the full-time pay (n.º 9), and never below the legal or
IRCT minimum (n.º 11). -/
def base71 (own comparable fullTime : Pay71) (trainee partTime : Bool) (legalMin : Cents) : Cents :=
  max legalMin (if trainee then comparable.annual else if partTime then fullTime.annual else own.annual)

theorem base71_ge_min (o c f : Pay71) (t p : Bool) (m : Cents) : m ≤ base71 o c f t p m :=
  Int.le_max_left _ _

/-! ## Art. 72: payment schedule -/

/-- Source: Lei 98/2009 [corpo] art. 72 n.ºs 1–2 (vigor 1900-01-01). Fourteenths of the annual pension paid in
month `m` (1–12): one monthly instalment, plus a holiday subsidy in June and a Christmas subsidy in November. -/
def fourteenthsIn (m : Nat) : Nat := if m = 6 ∨ m = 11 then 2 else 1

/-- Instalment of month `mes` paid in advance by its 3rd day, unless the parties agreed another
periodicity.

Source: Lei 98/2009 [corpo] art. 72 n.ºs 1, 5 (vigor 1900-01-01);
Lei 41/2013 [anexo] art. 138 n.º 2 (vigor 1900-01-01). -/
def instalmentOnTime (agreedOther : Bool) (y mes : Nat) (paid : Date) : Bool :=
  agreedOther || decide (paid.toDays ≤ roll pt.opn (Date.toDays ⟨y, mes, 3⟩))

/-- 3 May 2026 is a Sunday. -/
example :
    instalmentOnTime false 2026 5 ⟨2026, 5, 4⟩ = true ∧
    instalmentOnTime false 2026 5 ⟨2026, 5, 5⟩ = false := by decide +kernel

theorem instalments_sum_14 : ((List.range 12).map (fun i => fourteenthsIn (i + 1))).sum = 14 := by decide

/-! ## Art. 82: FAT -/

/-- Source: Lei 98/2009 [corpo] art. 82 n.º 2 (vigor 1900-01-01). The FAT bears the updates of pensions for
permanent incapacity of 30 % or more, or for death. -/
def fatUpdates (g : Rate) (death : Bool) : Bool := death || decide (30000 ≤ g)

/-- Source: Lei 98/2009 [corpo] art. 82 n.º 4 (vigor 1900-01-01). A company in recovery unable to pay the
premiums must tell the FAT 60 days before the contract's maturity (day numbers). -/
def fatNoticeOnTime (noticeDay maturityDay : Nat) : Bool := noticeDay + 60 ≤ maturityDay

/-- For a contract that matures on 1 October 2026, notice is due by 2 August in continuous days
and by 16 June if the days of the judicial holidays do not count. -/
example :
    let vencimento := Date.toDays ⟨2026, 10, 1⟩
    fatNoticeOnTime (Date.toDays ⟨2026, 8, 2⟩) vencimento = true ∧
    fatNoticeOnTime (Date.toDays ⟨2026, 8, 3⟩) vencimento = false ∧
    antecedenciaArt180 .acidente (Date.toDays ⟨2026, 6, 16⟩) vencimento 60 = true ∧
    antecedenciaArt180 .acidente (Date.toDays ⟨2026, 6, 17⟩) vencimento 60 = false := by
  decide +kernel

/-! ## Arts. 84–85: caução -/

/-- Source: Lei 98/2009 [corpo] art. 84 n.º 1 (vigor 1900-01-01). The employer must post a caução for
pensions it was condemned to or agreed to, when insurance is missing or insufficient, unless it has a specific
pension insurance contract. -/
def mustPostCaucao (condemnedOrAgreed specificInsurance : Bool) (insured liability : Cents) : Bool :=
  condemnedOrAgreed && decide (insured < liability) && !specificInsurance

/-- Source: Lei 98/2009 [corpo] art. 85 n.º 3 (vigor 1900-01-01). Caução value = practical tables of art. 76
plus 10 % (in units of 1/100 cent). -/
def caucaoValue100 (tableValue : Cents) : Int := 110 * tableValue

/-- Source: Lei 98/2009 [corpo] art. 84 n.º 6 (vigor 1900-01-01). The caução must be reinforced when
insufficient (compared with the art. 85 n.º 3 value). -/
def mustReinforce (posted tableValue : Cents) : Bool := decide (100 * posted < caucaoValue100 tableValue)

/-- Source: Lei 98/2009 [corpo] art. 84 n.º 7 (vigor 1900-01-01). After default lasting more than 15 days the
pensions owed are paid from the caução, without execution. -/
def drawOnCaucao (daysInDefault : Nat) : Bool := decide (15 < daysInDefault)

/-- Posting exactly the table value is always insufficient (for a positive value). -/
theorem caucao_tables_plus10 (t : Int) (h : 0 < t) : mustReinforce t t = true := by
  unfold mustReinforce caucaoValue100; exact decide_eq_true (show (100 : Int) * t < 110 * t by omega)

/-! ## Art. 97: nature of the incapacity (occupational disease) -/

inductive Nature | temporaria | permanente
  deriving DecidableEq, Repr

/-- Source: Lei 98/2009 [corpo] art. 97 n.º 2 (vigor 1900-01-01). TI longer than 18 months is permanent
unless a clinical opinion says otherwise, and can never exceed 30 months. -/
def dpNature (months : Nat) (clinicalOpinionAgainst : Bool) : Nature :=
  if months ≤ 18 then .temporaria
  else if months ≤ 30 && clinicalOpinionAgainst then .temporaria
  else .permanente

/-- Same 18/30-month frame as art. 22 for accidents (`tiMaxMonths`), but the extension needs only a clinical
opinion, not a Ministério Público decision on request. -/
theorem dp_vs_accident_conversion (m : Nat) (o : Bool) :
    (dpNature m o = .temporaria → m ≤ tiMaxMonths true) ∧
    (dpNature m false = .temporaria ↔ m ≤ tiMaxMonths false) := by
  unfold dpNature tiMaxMonths
  refine ⟨?_, ?_⟩
  · intro h
    by_cases h1 : m ≤ 18
    · simp; omega
    · by_cases h2 : m ≤ 30
      · simp; omega
      · simp [h1, h2] at h
  · by_cases h1 : m ≤ 18 <;> simp [h1]

/-! ## Art. 107: provisional pension -/

/-- Source: Lei 98/2009 [corpo] art. 107 n.º 1 (vigor 1900-01-01). Provisional IP pension depends on a
clinical opinion in the cases of art. 97 n.ºs 2–3. -/
def provisionalIP (clinicalOpinion art97Case : Bool) : Bool := clinicalOpinion && art97Case

/-- Source: Lei 98/2009 [corpo] art. 107 n.º 2 (vigor 1900-01-01). Provisional death pension: cause of death
not characterised, legal conditions met, and no paid work, pre-retirement or pension from any scheme. -/
def provisionalDeath (causeNotCharacterised conditionsMet working preReforma pensioner : Bool) : Bool :=
  causeNotCharacterised && conditionsMet && !working && !preReforma && !pensioner

/-- Source: Lei 98/2009 [corpo] art. 107 n.º 3 (vigor 1900-01-01). A provisional amount may be paid when the
conditions are met but, for reasons not imputable to the beneficiaries, the definitive pension cannot be
granted within three months of the request (`expectedMonths` = months to the definitive decision). -/
def provisionalAmount (conditionsMet notImputable : Bool) (expectedMonths : Nat) : Bool :=
  conditionsMet && notImputable && decide (3 < expectedMonths)

/-! ## Art. 109: reimbursement of benefits in kind -/

/-- Reimbursement is due when the applicable condition of n.º 1 a)–c) holds, and must be paid
within 30 days of delivery of the proof of expense.

Source: Lei 98/2009 [corpo] art. 109 n.ºs 1–2 (vigor 1900-01-01); Lei 98/2009 [corpo] art. 180
(vigor 1900-01-01). -/
def reimbursementOnTime (conditionHolds : Bool) (proofDay payDay : Nat) : Bool :=
  !conditionHolds || decide (payDay ≤ fimPrazo .doencaProfissional proofDay 30)

/-- Proof delivered on 2 March 2026: payment is in time until 14 April (30 working days), not 1
April. -/
theorem reimbursementOnTime_example :
    reimbursementOnTime true (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 4, 14⟩) = true ∧
      reimbursementOnTime true (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 4, 15⟩) = false := by
  decide +kernel

/-! ## Art. 111: reference retribution (occupational disease) -/

/-- Source: Lei 98/2009 [corpo] art. 111 n.º 1 (vigor 1900-01-01). Reference date: the end of exposure to the
risk, or the certification of the disease if it comes first (or if exposure has not ended). -/
def refDate (cessation : Option Date) (certification : Date) : Date :=
  match cessation with
  | none => certification
  | some c => if certification < c then certification else c

/-- Source: Lei 98/2009 [corpo] art. 111 n.º 4 a) (vigor 1900-01-01). Annual retribution: 12 monthly gross
payments + Christmas and holiday subsidies + other regular annual payments in the 12 months before the
reference date. -/
def annual111 (monthly natal ferias other : Cents) : Cents := 12 * monthly + natal + ferias + other

/-- Source: Lei 98/2009 [corpo] art. 111 n.º 4 b) (vigor 1900-01-01). Daily retribution = annual / number of
days with registered pay, as an exact (numerator, denominator) pair. -/
def daily111 (annual : Cents) (daysWithPay : Nat) : Cents × Nat := (annual, daysWithPay)

theorem annual111_eq_annual71 (m n f o : Cents) : annual111 m n f o = (Pay71.mk m n f o).annual := rfl

/-! ## Art. 114: pneumoconiosis associated with tuberculosis -/

/-- Source: Lei 98/2009 [corpo] art. 114 n.º 1 (vigor 1900-01-01). Daily TI = 80 % of the reference
retribution + 10 % per dependant, up to the retribution (rate in milli-percent; `k` dependants). -/
def pneumoTBRate (k : Nat) : Rate := min 100000 (80000 + 10000 * (k : Int))

theorem pneumoTB_eq_ipa (k : Nat) : pneumoTBRate k = ipaRate k := rfl

/-- The special TI always pays more than the ordinary ITA rate of art. 48 n.º 3 d). -/
theorem pneumoTB_gt_ita (k m : Nat) : itaRate m < pneumoTBRate k := by
  unfold itaRate pneumoTBRate; split <;> omega

/-! ## Art. 128: start of the IP pension (occupational disease) -/

/-- First day of the month after `d`. -/
def nextMonthStart (d : Date) : Date := if d.m = 12 then ⟨d.y + 1, 1, 1⟩ else ⟨d.y, d.m + 1, 1⟩

/-- Start of the IP pension. `certRef` = date to which the certification refers (`none` if it cannot
date it: n.º 2 a)); `late`: request not filed within one year of the service's communication (n.º 2
b)), whose end moves off a closed day; `provenEarlier`: the disease is proved to date from before.
Floor of n.º 1 = earlier of request and participation.

Source: Lei 98/2009 [corpo] arts. 128 n.ºs 1–3 and 180 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87
f) (vigor 1900-01-01). -/
def ipStart128 (certRef : Option Date) (request participation communication : Date)
    (provenEarlier : Bool) : Date :=
  let late := decide (roll pt.opn (addMonths communication 12).toDays < request.toDays)
  match certRef with
  | none => nextMonthStart request
  | some c =>
    if late then nextMonthStart request
    else
      let floor := if participation < request then participation else request
      if provenEarlier then c else if c < floor then floor else c

/-- Source: Lei 98/2009 [corpo] art. 128 n.º 3 (vigor 1900-01-01). In case n.º 2 a), the incapacity is taken
to start at the participation date if earlier than the request. -/
def presumedIncapacityDate (request participation : Date) : Date :=
  if participation < request then participation else request

/-- Source: Lei 98/2009 [corpo] art. 128 n.º 4 (vigor 1900-01-01). IPA following TI without work: due from the
first certified day, but not before the first day of TI. -/
def ipaAfterTIStart (firstCertified firstTI : Date) : Date :=
  if firstCertified < firstTI then firstTI else firstCertified

/-- Source: Lei 98/2009 [corpo] art. 128 n.ºs 5–6 (vigor 1900-01-01). The bonus is due from the month after the
documents are submitted; the high-incapacity subsidy from the fixing of the incapacity. -/
def bonusStart (docsSubmitted : Date) : Date := nextMonthStart docsSubmitted

/-- Alternative reading of n.º 1: the floor is the later of request and participation. -/
def ipStart128Max (c request participation : Date) : Date :=
  let floor := if participation < request then request else participation
  if c < floor then floor else c

/-- Communication of 10 January 2025: the year ends on a Saturday, and a request of Monday, 12
January 2026, is still in time. -/
example :
    ipStart128 (some ⟨2024, 1, 1⟩) ⟨2026, 1, 12⟩ ⟨2024, 3, 1⟩ ⟨2025, 1, 10⟩ false = ⟨2024, 3, 1⟩ ∧
    ipStart128 (some ⟨2024, 1, 1⟩) ⟨2026, 1, 13⟩ ⟨2024, 3, 1⟩ ⟨2025, 1, 10⟩ false = ⟨2026, 2, 1⟩ :=
    by decide +kernel

theorem art128_readings_differ :
    ipStart128 (some ⟨2024, 1, 1⟩) ⟨2024, 6, 1⟩ ⟨2024, 3, 1⟩ ⟨2024, 1, 1⟩ false = ⟨2024, 3, 1⟩ ∧
    ipStart128Max ⟨2024, 1, 1⟩ ⟨2024, 6, 1⟩ ⟨2024, 3, 1⟩ = ⟨2024, 6, 1⟩ := by
  decide +kernel

/-! ## Arts. 139, 142, 153 -/

/-- Source: Lei 98/2009 [corpo] art. 139 (vigor 1900-01-01). Occupational-disease pensioners with permanent
incapacity of 50 % or more are equated with general-scheme invalidity pensioners. -/
def equatedInvalidity (g : Rate) : Bool := decide (50000 ≤ g)

/-- The doctor's participation is sent within eight days of the (presumptive) diagnosis.

Source: Lei 98/2009 [corpo] art. 142 n.º 3 (vigor 1900-01-01); Lei 98/2009 [corpo] art. 180 (vigor
1900-01-01). -/
def participationOnTime (diagnosisDay sentDay : Nat) : Bool :=
  decide (sentDay ≤ fimPrazo .doencaProfissional diagnosisDay 8)

/-- Diagnosis on 2 March 2026: the participation is in time on 12 March, not on 13 March. -/
theorem participationOnTime_example :
    participationOnTime (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 3, 12⟩) = true ∧
      participationOnTime (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 3, 13⟩) = false := by
  decide +kernel

inductive Duty153 | riskActivity | marriageOrUnion | death
  deriving DecidableEq, Repr

/-- Source: Lei 98/2009 [corpo] art. 153 n.ºs 1–3 (vigor 1900-01-01). Notice periods: bonified pensioner
starting a risk activity 10 days; death pensioner marrying or entering a union 30 days; relatives reporting
the beneficiary's death 60 days. -/
def duty153Days : Duty153 → Nat
  | .riskActivity => 10
  | .marriageOrUnion => 30
  | .death => 60

/-- The notice is given within the period of the duty, counted from the event.

Source: Lei 98/2009 [corpo] art. 153 n.ºs 1 a 3 (vigor 1900-01-01);
Lei 98/2009 [corpo] art. 180 (vigor 1900-01-01). -/
def duty153OnTime (d : Duty153) (eventDay noticeDay : Nat) : Bool :=
  decide (noticeDay ≤ fimPrazo .doencaProfissional eventDay (duty153Days d))

/-- Risk activity started on 2 March 2026: notice is in time on 16 March, not on 17 March. -/
theorem duty153OnTime_example :
    duty153OnTime .riskActivity (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 3, 16⟩) = true ∧
      duty153OnTime .riskActivity (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 3, 17⟩) =
        false := by
  decide +kernel

/-! ## Arts. 156, 158: occupation, part-time and leave -/

/-- The occupation duty ends if the worker, without justification, does not present himself within
10 days of the communication of the incapacity (`presentedDay` = none if never).

Source: Lei 98/2009 [corpo] art. 156 n.º 1 (vigor 1900-01-01); Lei 98/2009 [corpo] art. 180 (vigor
1900-01-01). -/
def occupationDutyCeases (s : Situacao) (communicationDay : Nat) (presentedDay : Option Nat)
    (justified : Bool) : Bool :=
  !justified && presentedDay.all (fun p => decide (fimPrazo s communicationDay 10 < p))

/-- Communication on 2 March 2026 and worker present on 16 March: in time for an occupational
disease, late for an accident (the tenth day is 12 March). -/
theorem occupationDutyCeases_example :
    occupationDutyCeases .doencaProfissional (Date.toDays ⟨2026, 3, 2⟩)
        (some (Date.toDays ⟨2026, 3, 16⟩)) false = false ∧
      occupationDutyCeases .acidente (Date.toDays ⟨2026, 3, 2⟩)
        (some (Date.toDays ⟨2026, 3, 16⟩)) false = true := by
  decide +kernel

/-- Source: Lei 98/2009 [corpo] art. 156 n.º 2 (vigor 1900-01-01). An employer not providing effective
occupation pays the retribution of art. 157 n.º 2, unless the contract has lawfully ended. -/
def mustPayRetribution (dutyApplies occupies contractEnded : Bool) : Bool :=
  dutyApplies && !occupies && !contractEnded

/-- Source: Lei 98/2009 [corpo] art. 158 n.º 2 (vigor 1900-01-01). Part-time period = half of the comparable
full-time period unless otherwise agreed (minutes; odd minutes rounded down). -/
def partTimeMinutes (fullTime : Nat) (agreed : Option Nat) : Nat := agreed.getD (fullTime / 2)

/-- Source: Lei 98/2009 [corpo] art. 158 n.ºs 4, 6 (vigor 1900-01-01). The written request must be made 30 days
before the start; a new-job leave lasts as long as the trial period. -/
def requestOnTime158 (requestDay startDay : Nat) : Bool := requestDay + 30 ≤ startDay
def newJobLeaveDays (trialPeriodDays : Nat) : Nat := trialPeriodDays

/-- Source: Lei 98/2009 [corpo] art. 158 n.º 7 (vigor 1900-01-01). Refusal only for imperative objective reasons
of the business, or when the worker is indispensable and cannot be replaced. -/
def refusalLawful (imperativeReasons indispensableIrreplaceable : Bool) : Bool :=
  imperativeReasons || indispensableIrreplaceable

/-! ## Arts. 163–164: rehabilitation costs and agreements -/

/-- Source: Lei 98/2009 [corpo] art. 163 n.º 3 (vigor 1900-01-01). Employer costs up to twice the indemnity for
unlawful dismissal. -/
def employerCostCap (dismissalIndemnity : Cents) : Cents := 2 * dismissalIndemnity

/-- Source: Lei 98/2009 [corpo] art. 163 n.º 4 (vigor 1900-01-01). Exceptional public share: 50 % of the costs,
up to 12 × 1,1 IAS for goods and 1,1 IAS for periodic services (deci-cents; `I` = IAS in cents). -/
def publicShare10 (costs I : Cents) (goods : Bool) : Int :=
  min (5 * costs) (if goods then 132 * I else 11 * I)

theorem publicShare_cap_binds_iff (costs I : Int) :
    publicShare10 costs I true < 5 * costs ↔ 132 * I < 5 * costs := by
  unfold publicShare10; simp only [if_true]; omega

/-- Source: Lei 98/2009 [corpo] art. 164 n.º 4 (vigor 1900-01-01). Cooperation agreements last at most two
years (24 months) per term, renewable. -/
def agreementTermOk (months : Nat) : Bool := decide (months ≤ 24)

end Law.Acts.Lei_98_2009.P013
