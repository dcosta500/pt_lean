import Law.Common

/-!
# Varios batch 2003 — miscellaneous deadlines, thresholds and allocations

## Articles formalized (text read from `data/dre.sqlite3`)
* `Regulamento 363/2023 [anexo] art. 19` (advances of travel allowances): advance paid only from
  5 working days before the trip; accounts settled within 10 days after the trip; failure bars new
  advances (`advanceMayBePaid`, `settlementDeadline`, `newAdvanceAllowed`).
* `Regulamento da CMVM 4/2007 [decreto] art. 4` (documents accompanying the communication on board
  members, by type of managing entity; 15-day deadline for changes), `art. 4-A` (which part of
  Anexo V the business plan / strategic document must follow), `art. 9` (5-day deadline after
  designation, independence of the compliance officer, periodic-reporting deadlines, the 25 %
  treasury threshold, immediate vs 8-working-day reporting, 3-day deadline for the sanctioned person).
* `Aviso do Banco de Portugal 1/2002 [corpo] arts. 2, 3, 4` (SEPA-era SDD direct debits: 15-day prior
  notice, no collection during a reflection period unless waived, cancellation duties, 5-working-day
  annulment right, "processed by the creditor", refund duty, 4-working-day delivery).
* `Decreto do Governo 45/1984 [anexo] arts. 7, 14` (letters rogatory: 4-month information duty,
  closed list of refusal grounds, no reimbursement; denunciation effective 1 year after receipt, not
  applying to pending actions).
* `DLR 22/1994/M [corpo] art. 4` (60 % / 40 % split of coimas).
* `DLR 35/2006/M [corpo] art. 8` (free emergency transport; non-urgent transport free on clinical
  justification and income ≤ 1,5 × IAS, or regulatory clinical exception) and `art. 10` (who
  processes and decides, and who receives the coimas).
* `DLR 40/2023/M [corpo] art. 2` (5,5 points per triennium, minimum effective service, absences,
  «Não Satisfaz» exception, carry-over of excess points), `art. 3` (triennial cycle from 2018-01-01),
  `art. 6` (one-off 60 % supplement for 2021 COVID work).
* `DL 56/1974 [corpo] art. 7` (abono para falhas increased by 50 %).
* `DL 274/1977 [corpo] art. 4` (classification of non-scheduled flights by frequency; taxi flights),
  `art. 15` (accessory sanctions up to two years).
* `DL 263/1984 [corpo] art. 6` (posts created; 30-day deadline for the decreto regulamentar) and
  `art. 9` (effects from 1984-12-31; art. 6 n.os 4–5 in force 5 days after publication).
* `DL 138/1986 [corpo] arts. 3, 5, 7` (inheritance-tax exemption up to 1740 contos; interest regime;
  8-working-day notice to the BdP).

## Modelling choices
* Money in cents (escudos for DL 138/1986, in escudos), rates and shares in milli-percent.
  Percent amounts are kept exact via `scaled` (units of 10⁻⁵ cent); no article states a rounding rule.
* Working days are not computable without a holiday calendar: "n working days" rules take the
  number of working days elapsed as a `Nat` input. Calendar-day deadlines use `Date.addDays`;
  month/year deadlines use `addMonths` (corresponding day, clamped to the end of the month).
* Judgments ("gravidade justifica", "situação clínica justifique", "dimensão reduzida") are `Bool`
  inputs.
* Reg. 363/2023 art. 19 n.º 3 "no prazo máximo de 10 dias" does not say working days: calendar days.
* DLR 40/2023/M art. 2: points in tenths (5,5 = 55). The minimum "nove meses e um dia" depends on the
  calendar start date: it is a day-count parameter. The negative points for «Não Satisfaz» and the
  points required for a pay-position change come from the TSDT evaluation regime: parameters.
* DL 263/1984: publication date 1984-08-01 (DB header); "5 dias após a publicação" = 1984-08-06.

## Readings (both encoded, not findings)
* DLR 40/2023/M art. 2 n.º 3 "Não são consideradas como serviço efetivo as ausências superiores a
  um terço": (A) if the suspension absences exceed one third, none of them counts; (B) only the part
  above one third is excluded. `absence_readings_differ`.
* DL 138/1986 art. 3 n.º 1 "na parte correspondente a cada um dos sucessores ... até ao limite de
  1740 contos": the cap per successor, or a cap on the deposit shared among them.
  `exemption_readings_differ`.
* DL 263/1984 art. 6 n.º 5 counts 30 days "a partir da data da entrada em vigor do presente
  diploma": from 1984-08-06 (art. 9 n.º 2, in force date of n.º 5 itself) or from 1984-12-31
  (art. 9 n.º 1, which speaks of "produz efeitos"). `decRegDeadline_readings`.

## Theorems
* `n2b_gap` (finding below, depends on the reading), `n2b_twenty_inclusive`.
* `treasury_quarter_not_reportable`: exactly 25 % is not reported (strict "excedam").
* `annual_deadline_2024`, `semester_deadline_2024`.
* `refund_only_if_not_proven`: the creditor-processed refund cannot arise for an authorization whose
  regularity was already proven (art. 3 n.º 4 / art. 4 n.º 3).
* `pending_action_unaffected`: an action pending on the effective date of the denunciation stays
  under the Agreement.
* `coima_split_total`, `insufficiency_inclusive`, `cycle_matches_art2`, `isolated_within_small`,
  `large_iff_not_small`, `accessory_bounded`.

## Notes (not findings)
* DL 274/1977 art. 4 n.º 1: an isolated-flight pattern (≤ 1 per month) also satisfies the
  small-series bound (≤ 4 per two months); the categories overlap and the text gives no priority
  (`isolated_within_small`). Harmless: the classification only names categories.
* CMVM 4/2007 art. 4 n.º 3 is revoked; art. 9 n.º 7 refers back to n.º 5 b) and runs in parallel
  with the managing entity's own immediate duty (n.º 6 a)), the sanctioned person being excused
  if the entity already communicated.

## Left out
* CMVM 4/2007 art. 4-A n.os 1 and 4–6 (which annexes accompany the communication), art. 9 n.º 3
  (common compliance officer in a group), art. 9 n.º 4 f) (accounts of the guarantee funds, due on
  the date set by law for the annual accounts).
* Aviso 1/2002 art. 2 n.os 1, 3 and 6 and art. 4 n.º 1 (information and delivery duties), art. 3
  n.os 1, 3 and 5 (freedom to accept and cancel, agreed notice), art. 4 n.os 2, 5 and 6 (what the
  banks may refuse or ask for; regulation by the BdP).
* Decreto do Governo 45/1984 anexo art. 7 a)–b) (request for evidence; information to the parties).
* DLR 40/2023/M art. 2 n.os 2 and 4–6 (uninterrupted count of the contracts, points in the service
  of origin, whom the article covers, more favourable national regime), art. 3 n.º 3 (which
  evaluation system applies), art. 6 n.os 3–4 (cumulation with other supplements; revocation).
* DL 274/1977 art. 4 n.º 2 a), c) and d) and n.º 3 (other purposes of the flights; change of the
  classification by portaria), art. 17 (triaged `reference-only`: only refers to DL 433/82).
* DL 263/1984 art. 6 n.os 1–3 (parallel staff list and transition to it).
* DL 138/1986 art. 3 n.º 2 (adds the quota to the CIMSISD art. 12 n.º 2 base value, which was not
  read), art. 7 n.º 1 (banks publish the conditions of the account).

## Findings
* CMVM 4/2007 art. 4-A n.º 2 (depends on the reading): a) covers acquisitions that originate
  control; b) covers those with no change of control, but b) i) and ii) only specify content for
  holdings «inferiores ao limiar de 20 %» and «entre os limiares de 20 % e 50 %». A communicated
  increase that leaves the holding above 50 % with control unchanged falls under b) but under
  neither i) nor ii), and Anexo V (read: Secção I, Secção II, II-A, II-B) has no section for it
  (`n2b_gap`, `n2b_gap_all`). The gap exists only if such an increase has to be communicated. One
  from 60 % to 70 % may not have to be: it reaches none of the thresholds of DL 357-C/2007 art. 9
  n.º 6 («10 %, 20 %, um terço ou 50 %»), and then the defect disappears. If whoever already
  controls with less than 50 % passes 50 % (e.g. 45 % to 55 %), the increase would be communicated
  and the gap would exist.
-/

namespace Law.Acts.Varios.P2003

open Law

/-- Add `k` calendar months, keeping the day and clamping to the last day of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Regulamento 363/2023 art. 19 -/

/-- Source: Regulamento 363/2023 [anexo] art. 19 n.º 1 n.º 2 (vigor 1900-01-01). The advance, requested
on the DGAJ form, is paid only from 5 working days before the trip (`wdBefore` = working days left). -/
def advanceMayBePaid (requestedOnForm : Bool) (wdBefore : Nat) : Bool :=
  requestedOnForm && wdBefore ≤ 5

/-- Source: Regulamento 363/2023 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Last day to settle accounts
(Boletim itinerário): 10 days after the end of the trip. -/
def settlementDeadline (tripEnd : Date) : Date := tripEnd.addDays 10

/-- Source: Regulamento 363/2023 [anexo] art. 19 n.º 4 (vigor 1900-01-01). Incomplete settlement within
the deadline bars new advances. -/
def newAdvanceAllowed (tripEnd settledOn : Date) (fullySettled : Bool) : Bool :=
  fullySettled && decide (settledOn ≤ settlementDeadline tripEnd)

/-! ## Regulamento da CMVM 4/2007 art. 4 -/

inductive EntityKind | regulatedMarket | mtfOtf
  deriving DecidableEq, Repr

inductive Organ | administration | supervision
  deriving DecidableEq, Repr

/-- Documents named in art. 4 n.os 1–2. -/
inductive Doc | questionnaireIII | idCopyOrSignature | criminalRecord | designationAct
  | euReg2017_1943Art4 | questionnaireVII
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 4 n.º 1 n.º 2 (vigor 2025-07-17). Documents that
must accompany the communication on a board member, by entity type and organ. -/
def requiredDocs : EntityKind → Organ → List Doc
  | .regulatedMarket, _ => [.questionnaireIII, .idCopyOrSignature, .criminalRecord, .designationAct]
  | .mtfOtf, .administration => [.euReg2017_1943Art4, .designationAct]
  | .mtfOtf, .supervision => [.euReg2017_1943Art4, .questionnaireVII, .designationAct]

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 4 n.º 4 (vigor 2025-07-17). Changes to the
information are communicated within 15 days of their occurrence. -/
def changeDeadline (occurred : Date) : Date := occurred.addDays 15

/-! ## Regulamento da CMVM 4/2007 art. 4-A -/

/-- Parts of Anexo V the business plan / strategic document must follow. -/
inductive AnnexVPart | secI | secIIA | secIIB
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 4-A n.º 2 (vigor 2025-07-17). a) control or
dominance originated → business plan (Secção I); b) no change of control → strategic document,
i) < 20 % → II-A, ii) 20 %–50 % → II-B. `share` in milli-percent; `none` = no part specified. -/
def annexPart (originatesControl controlChanges : Bool) (share : Rate) : Option AnnexVPart :=
  if originatesControl then some .secI
  else if controlChanges then none
  else if share < 20000 then some .secIIA
  else if share ≤ 50000 then some .secIIB
  else none

/-- Finding (depends on the reading): a communicated increase that leaves the holding above 50 %
(here 70 %) with control unchanged gets no Anexo V part. If the increase does not have to be
communicated, there is no gap. -/
theorem n2b_gap : annexPart false false 70000 = none := by decide

/-- Exactly 20 % falls in ii), so the i)/ii) boundary leaves no gap. -/
theorem n2b_twenty_inclusive : annexPart false false 20000 = some .secIIB := by decide

/-- The same for every holding above 50 %, if the increase has to be communicated. -/
theorem n2b_gap_all (s : Rate) (h : 50000 < s) : annexPart false false s = none := by
  unfold Rate at s h
  have h1 : ¬ s < 20000 := by omega
  have h2 : ¬ s ≤ 50000 := by omega
  simp [annexPart, h1, h2]

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 4-A n.º 3 (vigor 2025-07-17). The n.º 1
communication must be signed and carry an ID copy, signature recognition or power of attorney. -/
def n3Formal (signed idOrRecognitionOrProxy : Bool) : Bool := signed && idOrRecognitionOrProxy

/-! ## Regulamento da CMVM 4/2007 art. 9 -/

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 9 n.º 1 (vigor 2025-07-17). The persons responsible
for market supervision and compliance are communicated within 5 days after designation. -/
def designationDeadline (designated : Date) : Date := designated.addDays 5

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 9 n.º 2 (vigor 2025-07-17). The compliance officer
must be independent, unless the entity is small or its nature/complexity does not require it. -/
def independenceRequired (smallOrSimple : Bool) : Bool := !smallOrSimple

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 9 n.º 4 a) e) (vigor 2025-07-17). Monthly
information: by day 20 of the following month. -/
def monthlyDeadline (y m : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, 20⟩ else ⟨y, m + 1, 20⟩

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 9 n.º 4 b) (vigor 2025-07-17). Half-yearly
information: within three months after the end of the first half of the financial year. -/
def semesterDeadline (firstHalfEnd : Date) : Date := addMonths firstHalfEnd 3

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 9 n.º 4 c) (vigor 2025-07-17). Annual
information: within four months after the close of the financial year. -/
def annualDeadline (yearEnd : Date) : Date := addMonths yearEnd 4

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 9 n.º 4 d) (vigor 2025-07-17). Governance report
on year `y - 1`: by the end of the first half of year `y`. -/
def governanceDeadline (y : Nat) : Date := ⟨y, 6, 30⟩

theorem annual_deadline_2024 : annualDeadline ⟨2024, 12, 31⟩ = ⟨2025, 4, 30⟩ := by decide
theorem semester_deadline_2024 : semesterDeadline ⟨2024, 6, 30⟩ = ⟨2024, 9, 30⟩ := by decide

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 9 n.º 5 h) (vigor 2025-07-17). Treasury
investments in a single entity are reportable when they exceed 25 % of available funds. -/
def treasuryReportable (inOneEntity available : Cents) : Bool := decide (4 * inOneEntity > available)

theorem treasury_quarter_not_reportable (a : Cents) : treasuryReportable a (4 * a) = false := by
  unfold treasuryReportable; simp

inductive N5Item | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Reporting timing under art. 9 n.º 6. -/
inductive Timing | immediately | withinWorkingDays (n : Nat)
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 9 n.º 6 (vigor 2025-07-17). Items a) and b) of
n.º 5 immediately; the others within eight working days. -/
def n6Timing : N5Item → Timing
  | .a | .b => .immediately
  | _ => .withinWorkingDays 8

/-- Source: Regulamento da CMVM 4/2007 [decreto] art. 9 n.º 4 g) n.º 7 (vigor 2025-07-17). The person
sanctioned (n.º 5 b) facts) must report within 3 days of knowing the decision, final or not, unless the
managing entity already did; `daysSinceKnowledge` calendar days. -/
def sanctionedDutyMet (entityAlreadyReported : Bool) (reported : Bool) (daysSinceKnowledge : Nat) :
    Bool :=
  entityAlreadyReported || (reported && daysSinceKnowledge ≤ 3)

/-! ## Aviso do Banco de Portugal 1/2002 -/

/-- Source: Aviso do Banco de Portugal 1/2002 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Where collection
by account debit already exists, debtors are notified at least 15 days before SDD collection starts. -/
def priorNoticeOk (notified sddStart : Date) : Bool := decide (notified.addDays 15 ≤ sddStart)

/-- Source: Aviso do Banco de Portugal 1/2002 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Amounts under a
contract subject to a reflection period may be presented for collection only after it has run, unless
the debtor expressly waived it. -/
def mayPresent (subjectToReflection reflectionElapsed waived : Bool) : Bool :=
  !subjectToReflection || reflectionElapsed || waived

/-- Source: Aviso do Banco de Portugal 1/2002 [corpo] art. 2 n.º 5 (vigor 1900-01-01). Creditor-entered
authorizations must be cancelled when the contract ended or was revoked in the reflection period. -/
def mustCancel (enteredByCreditor executionCeased revokedInReflection : Bool) : Bool :=
  enteredByCreditor && (executionCeased || revokedInReflection)

/-- Source: Aviso do Banco de Portugal 1/2002 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Debtors may annul
any SDD debit within the five working days following it. -/
def mayAnnul (workingDaysSinceDebit : Nat) : Bool := workingDaysSinceDebit ≤ 5

/-- Source: Aviso do Banco de Portugal 1/2002 [corpo] art. 3 n.º 4 (vigor 1900-01-01). An authorization
entered by the creditor stops counting as creditor-processed once the debtor set term/amount limits,
or once its existence and regularity were proven under art. 4 n.º 3. -/
def processedByCreditor (enteredByCreditor limitedByDebtor regularityProven : Bool) : Bool :=
  enteredByCreditor && !limitedByDebtor && !regularityProven

/-- Source: Aviso do Banco de Portugal 1/2002 [corpo] art. 4 n.º 3 (vigor 1900-01-01). On the debtor's
request the bank must credit back amounts debited under a creditor-processed authorization proven
inexistent or irregular. -/
def mustRefund (enteredByCreditor limitedByDebtor regularityProven inexistentOrIrregular : Bool) :
    Bool :=
  processedByCreditor enteredByCreditor limitedByDebtor regularityProven && inexistentOrIrregular

theorem refund_only_if_not_proven (e l i : Bool) : mustRefund e l true i = false := by
  cases e <;> cases l <;> cases i <;> rfl

/-- Source: Aviso do Banco de Portugal 1/2002 [corpo] art. 4 n.º 4 (vigor 1900-01-01). The creditor's
bank hands the authorizations to the debtor's bank within four working days of the request. -/
def deliveryOnTime (workingDaysSinceRequest : Nat) : Bool := workingDaysSinceRequest ≤ 4

/-! ## Decreto do Governo 45/1984 -/

/-- Source: Decreto do Governo 45/1984 [anexo] art. 7 c) (vigor 1984-08-31). If the letter rogatory is
not executed within 4 months of receipt, the requesting authority must be told why. -/
def mustInformDelay (received : Date) (executedOn : Option Date) (today : Date) : Bool :=
  match executedOn with
  | some d => decide (addMonths received 4 < d)
  | none => decide (addMonths received 4 < today)

/-- Source: Decreto do Governo 45/1984 [anexo] art. 7 d) e) (vigor 1984-08-31). Refusal is allowed only
when authenticity is unproven or the executing State deems it a threat to sovereignty or security;
execution never gives rise to reimbursement. -/
def refusalAllowed (authenticityUnproven threatsSovereignty : Bool) : Bool :=
  authenticityUnproven || threatsSovereignty

/-- Source: Decreto do Governo 45/1984 [anexo] art. 7 d) (vigor 1984-08-31). -/
def reimbursementDue : Bool := false

/-- Source: Decreto do Governo 45/1984 [anexo] art. 14 (vigor 1900-01-01). The denunciation takes effect
1 year after the notification is received. -/
def denunciationEffective (received : Date) : Date := addMonths received 12

/-- Source: Decreto do Governo 45/1984 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Whether the Agreement
governs an action: always before the effective date, and afterwards only for actions already pending
then. -/
def agreementApplies (received : Date) (actionStarted today : Date) : Bool :=
  decide (today < denunciationEffective received) || decide (actionStarted < denunciationEffective received)

theorem pending_action_unaffected (r s t : Date) (h : s < denunciationEffective r) :
    agreementApplies r s t = true := by
  unfold agreementApplies; simp [h]

/-! ## DLR 22/1994/M art. 4 -/

/-- Source: DLR 22/1994/M [corpo] art. 4 (vigor 2013-07-16). Port authority 60 %, Region 40 % of the
coimas (exact, scaled). Returns (port authority, Region). -/
def coimaSplit (x : Cents) : Int × Int := (scaled x 60000, scaled x 40000)

theorem coima_split_total (x : Cents) : (coimaSplit x).1 + (coimaSplit x).2 = scaled x 100000 := by
  unfold coimaSplit scaled; simp only; omega

/-! ## DLR 35/2006/M -/

/-- Source: DLR 35/2006/M [corpo] art. 8 n.º 3 (vigor 2019-03-20). Economic insufficiency: household
average monthly income ≤ 1,5 × IAS. -/
def insufficient (income ias : Cents) : Bool := decide (2 * income ≤ 3 * ias)

theorem insufficiency_inclusive (ias : Cents) : insufficient (3 * ias) (2 * ias) = true := by
  unfold insufficient Cents at *; simp only [decide_eq_true_eq]; omega

/-- Source: DLR 35/2006/M [corpo] art. 8 n.º 1 n.º 2 n.º 4 (vigor 2019-03-20). Emergency transport is
always free; non-urgent ambulance transport is free when clinically justified and either the patient is
economically insufficient or the regulation exempts the clinical situation from that condition. -/
def transportFree (emergency clinicallyJustified regulationClinicalException : Bool)
    (income ias : Cents) : Bool :=
  emergency || (clinicallyJustified && (insufficient income ias || regulationClinicalException))

inductive Offence | art12n1 | art12n2or3
  deriving DecidableEq, Repr

inductive Authority | iras | secRegSaude | drtt | directorRegTransportes
  deriving DecidableEq, Repr

/-- Source: DLR 35/2006/M [corpo] art. 10 n.º 1 n.º 2 (vigor 1900-01-01). (processing body, deciding
body) in Madeira, by the offence of DL 38/92 art. 12 concerned. -/
def competence : Offence → Authority × Authority
  | .art12n1 => (.iras, .secRegSaude)
  | .art12n2or3 => (.drtt, .directorRegTransportes)

inductive Beneficiary | srpcbMadeira | regiao
  deriving DecidableEq, Repr

/-- Source: DLR 35/2006/M [corpo] art. 10 n.º 3 (vigor 1900-01-01). Coimas applied by the health
secretariat go to the Serviço Regional de Proteção Civil e Bombeiros; all others to the Region. -/
def coimaBeneficiary (o : Offence) : Beneficiary :=
  if (competence o).2 = .secRegSaude then .srpcbMadeira else .regiao

/-! ## DLR 40/2023/M -/

/-- Source: DLR 40/2023/M [corpo] art. 2 n.º 3 (vigor 2026-05-04). Effective service days, reading A:
suspension absences above one third of the triennium are all excluded. -/
def effectiveA (present absences trienniumDays : Nat) : Nat :=
  if 3 * absences > trienniumDays then present else present + absences

/-- Source: DLR 40/2023/M [corpo] art. 2 n.º 3 (vigor 2026-05-04). Reading B: only the part above one
third of the triennium is excluded. -/
def effectiveB (present absences trienniumDays : Nat) : Nat :=
  present + min absences (trienniumDays / 3)

theorem absence_readings_differ : effectiveA 0 400 1096 = 0 ∧ effectiveB 0 400 1096 = 365 := by
  decide

/-- Source: DLR 40/2023/M [corpo] art. 2 n.º 1 n.º 7 (vigor 2026-05-04). Points (tenths) for the
2018–2020 or 2021–2023 triennium: 5,5 if effective service ≥ 9 months and 1 day (`minDays`), but a
«Não Satisfaz» evaluation gives its negative points (`negPoints`, from the evaluation regime). -/
def trienniumPoints (effectiveDays minDays : Nat) (naoSatisfaz : Bool) (negPoints : Int) : Int :=
  if naoSatisfaz then -negPoints
  else if minDays ≤ effectiveDays then 55 else 0

/-- Source: DLR 40/2023/M [corpo] art. 2 n.º 8 (vigor 2026-05-04). Points above those required for the
pay-position change carry over to the next change. -/
def carryOver (accumulated required : Int) : Int :=
  if accumulated > required then accumulated - required else 0

/-- Source: DLR 40/2023/M [corpo] art. 3 n.º 1 n.º 2 (vigor 1900-01-01). Triennial cycles start on
2018-01-01: first year of the cycle containing year `y ≥ 2018`. -/
def cycleStart (y : Nat) : Nat := 2018 + 3 * ((y - 2018) / 3)

/-- Art. 3's cycles are exactly art. 2's triennia 2018/2019/2020 and 2021/2022/2023. -/
theorem cycle_matches_art2 :
    (cycleStart 2018, cycleStart 2019, cycleStart 2020) = (2018, 2018, 2018) ∧
    (cycleStart 2021, cycleStart 2022, cycleStart 2023) = (2021, 2021, 2021) := by decide

/-- Source: DLR 40/2023/M [corpo] art. 6 n.º 1 n.º 2 (vigor 1900-01-01). One-off 2023 supplement for
SESARAM workers who in 2021 performed COVID-related acts continuously (≥ 30 days, rest/isolation
days included) in a relevant area: 60 % of the base monthly pay (exact, scaled). -/
def covidSupplement (directActs relevantArea : Bool) (days2021 : Nat) (basePay : Cents) : Int :=
  if directActs && relevantArea && 30 ≤ days2021 then scaled basePay 60000 else 0

/-! ## DL 56/1974 art. 7 -/

/-- Source: DL 56/1974 [corpo] art. 7 (vigor 1900-01-01). The abono para falhas is increased by 50 %
(exact, scaled). -/
def abonoFalhas (base : Cents) : Int := scaled base 150000

/-! ## DL 274/1977 -/

/-- Source: DL 274/1977 [corpo] art. 4 n.º 1 a) (vigor 1900-01-01). Isolated flights: at most one per
month for the carrier between the same country and part of Portuguese territory (`f i` = flights in
month `i`, over `n` months). -/
def isolated (f : Nat → Nat) (n : Nat) : Prop := ∀ i, i < n → f i ≤ 1

/-- Source: DL 274/1977 [corpo] art. 4 n.º 1 b) (vigor 1900-01-01). Small series: at most four in each
two consecutive calendar months. -/
def smallSeries (f : Nat → Nat) (n : Nat) : Prop := ∀ i, i + 1 < n → f i + f (i + 1) ≤ 4

/-- Source: DL 274/1977 [corpo] art. 4 n.º 1 c) (vigor 1900-01-01). Large series: exceeds the
small-series maximum. -/
def largeSeries (f : Nat → Nat) (n : Nat) : Prop := ∃ i, i + 1 < n ∧ f i + f (i + 1) > 4

theorem isolated_within_small (f : Nat → Nat) (n : Nat) (h : isolated f n) : smallSeries f n := by
  intro i hi; have := h i (by omega); have := h (i + 1) hi; omega

theorem large_iff_not_small (f : Nat → Nat) (n : Nat) : largeSeries f n ↔ ¬ smallSeries f n := by
  unfold largeSeries smallSeries
  constructor
  · rintro ⟨i, hi, hgt⟩ h; have := h i hi; omega
  · intro h
    apply Classical.byContradiction; intro hne
    apply h; intro i hi
    apply Classical.byContradiction; intro hle
    exact hne ⟨i, hi, by omega⟩

/-- Source: DL 274/1977 [corpo] art. 4 n.º 2 b) (vigor 1900-01-01). Taxi flight: occasional, on demand
to a user-chosen destination, at most ten passenger seats, no resale of spare capacity. -/
def taxiFlight (occasionalOnDemand noResale : Bool) (seats : Nat) : Bool :=
  occasionalOnDemand && noResale && seats ≤ 10

/-- Source: DL 274/1977 [corpo] art. 15 (vigor 1988-06-22). Accessory bans (a) on authorized flights,
b) on flights to/from Portugal) may be imposed on recidivism or when gravity justifies, for up to two
years (`months`). -/
def accessoryAllowed (recidivist gravityJustifies : Bool) (months : Nat) : Bool :=
  (recidivist || gravityJustifies) && months ≤ 24

theorem accessory_bounded (r g : Bool) (m : Nat) (h : accessoryAllowed r g m = true) : m ≤ 24 := by
  unfold accessoryAllowed at h; simp at h; exact h.2

/-! ## DL 263/1984 -/

/-- Publication of DL 263/84 (DB header: DR n.º 177/1984, 1984-08-01). -/
def dl263Published : Date := ⟨1984, 8, 1⟩

/-- Source: DL 263/1984 [corpo] art. 9 (vigor 1985-02-05). Effects from 1984-12-31, except art. 1 n.º 2
and art. 6 n.os 4 and 5, in force 5 days after publication. Returns (general, exceptions). -/
def dl263Dates : Date × Date := (⟨1984, 12, 31⟩, dl263Published.addDays 5)

/-- Source: DL 263/1984 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Posts created in the DGT: subdirector-
geral, director de serviços, chefe de divisão, motoristas. -/
def postsCreated : Nat × Nat × Nat × Nat := (1, 1, 1, 2)

/-- Source: DL 263/1984 [corpo] art. 6 n.º 5 (vigor 1900-01-01). The decreto regulamentar is due within
30 days of the entry into force, counted from `start` (see readings). -/
def decRegDeadline (start : Date) : Date := start.addDays 30

theorem decRegDeadline_readings :
    decRegDeadline dl263Dates.2 = ⟨1984, 9, 5⟩ ∧ decRegDeadline dl263Dates.1 = ⟨1985, 1, 30⟩ := by
  decide +kernel

/-! ## DL 138/1986 -/

/-- 1740 contos in escudos. -/
def capEsc : Int := 1740000

/-- Source: DL 138/1986 [corpo] art. 3 n.º 1 (vigor 1996-03-26). Exempt part for one successor, reading
"cap per successor": spouse or child, up to 1740 contos of its share of the deposits. -/
def exemptPerSuccessor (spouseOrChild : Bool) (share : Int) : Int :=
  if spouseOrChild then min share capEsc else 0

/-- Source: DL 138/1986 [corpo] art. 3 n.º 1 (vigor 1996-03-26). Reading "cap on the deposit": the
successor's quota (`num/den`) of min(deposit, 1740 contos), exact as num·cap/den scaled by `den`. -/
def exemptQuotaScaled (spouseOrChild : Bool) (deposit : Int) (num : Int) : Int :=
  if spouseOrChild then num * min deposit capEsc else 0

theorem exemption_readings_differ :
    -- deposit 3480 contos, two children each with half (1740 contos):
    exemptPerSuccessor true 1740000 = 1740000 ∧ exemptQuotaScaled true 3480000 1 = 1740000
      -- the second reading is scaled by den = 2: each child exempt only on 870 contos
      ∧ exemptQuotaScaled true 3480000 1 / 2 = 870000 := by decide

/-- Source: DL 138/1986 [corpo] art. 5 (vigor 1900-01-01). Interest on an instalment: the 181-day-to-
one-year deposit rate `rate`, proportional to the `days` held, scaled; divide by `yearDays` (basis not
stated). Paid at the end of each term, or on early withdrawal under the term-deposit regime. -/
def interestScaled (amount : Cents) (rate : Rate) (days : Nat) : Int := scaled amount rate * days

/-- Source: DL 138/1986 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Banks tell the BdP of the account
conditions and any change within eight working days. -/
def bdpNoticeOnTime (workingDays : Nat) : Bool := workingDays ≤ 8

end Law.Acts.Varios.P2003
