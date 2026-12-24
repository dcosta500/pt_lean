import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting

/-!
# Varios batch 1785: DL 24/2024 (waste transitional rules), DL 20/2013 (pharmacovigilance transition),
# DL 74/2006 arts. 79, Lei 11/1990 (reprivatisations), DL 10-A/2020 (COVID-19 measures),
# DL 92/2017 art. 7 (ITUR / infrastructure transition), DL 81/2008 (PROMAR support)

## Validity
DL 107/2008 art. 6 b) revoked art. 79 of DL 74/2006, from 2008-06-26 (art. 9), with no saving
clause for that article. The DB still prints it as in force. For that article this module
formalizes the text before the revocation.

## Articles formalized
* DL 24/2024 arts. 12 (n.º 2: 90-day deadline for the compensation portaria), 13 (2023 waste-management fee under
  the new art. 111 RGGR; 3-month notification deadline from publication), 14 (temporal application of the new art. 18
  RJDRA by start of the licensing procedure; one-year deadline to update the financial guarantee), 15 (one-year
  compliance deadline; pending applications excluded; the 30-day-before referral to the Government; fee waiver;
  marking of reusable packaging within one year of publicitation), 16 (12-month deferral; transitional despacho/CAGER
  powers; 15-day payment deadline), 17 (SDR start; 30-day rules deadline; 120-day adhesion deadline; packaging
  placed before operation; 3-year review and the candidate-scope thresholds).
* DL 20/2013 art. 7 (first audit by 2013-09-21; risk-management system for pre-2012-07-21 authorisations only on
  INFARMED's imposition; 30-day hearing request; PSUR periodicity until a)-c); master file from the earlier of
  renewal and 2015-07-21; post-2012-07-21 studies; Eudravigilance +6 months; 15-day notifications while it is not
  functional; repository +12 months; n.º 15 effects from entry into force; n.º 16).
* DL 74/2006 art. 79 (30 business days, refusal only for illegality, tacit approval).
* Lei 11/1990 arts. 2 (49 % privatisation cap), 20 (n.º 7 attendance fees: 10 % of TRU level 2 plus subsistence;
  cumulation only if the despacho says so; n.º 6 nomination), 27-A (90-day deadline).
* DL 10-A/2020 arts. 16 (acceptance of expired documents), 35-O (patient-transport vehicles until 2022-12-31),
  35-Y (cogeneration derogations a), b), f) ii), g)), 37-A (sunset dates of arts. 20, 26, 28-A, 28-B).
* DL 92/2017 art. 7 (prospective prior-communication regime; 150/60(+60)/30-day deadlines; option of n.º 5;
  breach-to-alínea mapping of n.º 8).
* DL 81/2008 arts. 5 (admissibility: not started before application, with the three exceptions), 8 (minimum score,
  −50 points for repeated offences, funding by descending score within the budget, later rejection), 9 (60-day
  signature, caducity, dispensed contract deemed concluded 5 days after notification), 11 (f: three years after
  PROMAR closes; g: five years after completion or end of repayment if later; l), 13 (n.º 4 bar on new
  applications), 17 (120-day reformulation, withdrawal, 180-day window), 17-A (120-day reformulation).

Triaged: DL 74/2006 art. 83 (spent transitional rule, superseded).

## Modelling choices and readings
* "No prazo de N dias a contar de X": the day of X is not counted, the last day is X + N calendar days. Months and
  years are added on the calendar, the day clamped to the target month (`addMonths`). An end on a
  Sunday or a holiday is not moved, except in DL 20/2013.
* DL 20/2013 art. 7 n.os 4 and 10: the periods for an act end on `art7PeriodEnd`. They are
  «fixados em dias consecutivos, obedecendo o seu cômputo ao disposto no artigo 279.º do Código
  Civil» (DL 176/2006 art. 196 n.º 1, republished in DL 20/2013 [anexo2]); CC art. 296 leads to
  the same rule. An end on a Sunday or a holiday moves to the first working day (e)), and the 15
  days of n.º 10 are two weeks (d)); counted to the letter, they end one day later. The date of
  n.º 1, 21 September 2013, was a Saturday and does not move.
* Entry-into-force dates come from the acts' own articles read from the DB: DL 24/2024 art. 21 (day after
  publication 2024-03-26 → 2024-03-27), DL 10-A/2020 art. 36 (day after 2020-03-13 → 2020-03-14), DL 92/2017 art. 10
  (first day of the month after publication 2017-07-31 → 2017-08-01), DL 20/2013 art. 9 (day after 2013-02-14 →
  2013-02-15), DL 81/2008 art. 18 (day after 2008-05-16 → 2008-05-17). Each is defined locally with its source.
* Lei 11/1990 art. 27-A: "a partir da entrada em vigor da presente lei" in an inserted article: the start date is a
  parameter. DL 81/2008 art. 17-A "presente aditamento": parameter. DL 74/2006 art. 79: the business-day calendar is
  an input `isBD`.
* DL 24/2024 art. 17: n.º 1 starts the SDR "em funcionamento" at entry into force, while n.os 4 and 5 use "entrada em
  operação do SDR"; the operation date is kept as a separate parameter.
* DL 81/2008 art. 8 n.º 3: "resulte em três decisões definitivas" read as at least three, in the two calendar years
  before the application year. N.º 4: projects are taken in descending score and funded while the cumulative amount
  fits the budget (`fundedPrefix`); ties and skipping a project that does not fit are not settled by the text.
* DL 81/2008 art. 5 n.º 1 a): "realizados até 12 meses antes" = no earlier than 12 months before the application.
* Judgement facts (risk concerns, "motivo devidamente justificado", "razões imputáveis", substantial renovation,
  complexity proven to ANACOM) are `Bool` inputs.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* DL 10-A/2020 [corpo] art. 16 n.os 1 and 3 (depends on the reading): n.º 1 makes public authorities
  accept renewable documents «cujo prazo de validade expire a partir da data de entrada em vigor do
  presente decreto-lei ou nos 15 dias imediatamente anteriores» with no end date for the acceptance
  and no upper bound on the expiry date, while n.º 3 says that the documents «referidos nos números
  anteriores» (n.os 1 and 2) «continuam a ser aceites nos mesmos termos após 31 de dezembro de 2021,
  desde que» renewal has been scheduled, which presupposes that the n.º 1 documents stop being
  accepted at 2021-12-31. If n.º 1 is read on its own words (`Reading.literal`), a renewable
  document outside n.os 2, 4, 6, 7, 8 that expired in 2025 must still be accepted in 2030 without
  any scheduling (`art16_generic_literal_unbounded`). If n.º 3 brings the 2021-12-31 limit of n.º 2
  into n.º 1 (`Reading.limitFromN3`), the document needs a scheduled renewal after that date and the
  defect disappears. The two readings give opposite answers (`art16_readings_differ`).

## Notes (not findings)
* DL 24/2024 art. 14 n.º 1 covers procedures started «após» entry into force and those started «antes dessa data»;
  a procedure started on 2024-03-27 itself falls in neither branch (`art14_entry_day_gap`). The general rule on
  the application of laws in time fills it; one day, recorded as a note.
* DL 24/2024 art. 15 counts from publication (2024-03-26), arts. 14 and 16 from entry into force (2024-03-27).
* DL 81/2008 art. 13 n.º 3 extends «o disposto nos n.os 1 e 2», both revoked: n.º 3 is dead (harmless).
* DL 81/2008 art. 17 n.º 3 «contados da primeira daquelas datas»: read as the first date mentioned (entry into force
  of the support regime). The chronological reading (the earliest date, 2007-01-01) would close the window on
  2007-06-30, before DL 81/2008 was even published (`art17_chronological_reading_absurd`), so it is rejected.
* DL 10-A/2020 art. 16 n.º 10 excludes the Ukraine temporary-protection documents from n.os 8 and 9 only; the model
  gives them no special acceptance (whether n.º 1 picks them up is not decided here).
* DL 10-A/2020 art. 37 makes arts. 14-16 produce effects from 2020-03-09, but art. 16 counts from «entrada em vigor»
  (2020-03-14), which is what is encoded.
* DL 20/2013 art. 7 n.os 12 and 16 cite DL 176/2006 «na redação dada pelo Decreto-Lei n.º 128/2013»; n.º 16 refers
  to «o período a que se refere o n.º 11» (no period is defined in n.º 11 other than "enquanto" the database is not
  functional, which is what is encoded).

## Left out
The content of the cross-referenced provisions (RGGR art. 111, RJDRA arts. 18, 20, 21, DL 152-D/2017, DL 176/2006,
DL 123/2009 art. 89 coima frames, DL 23/2010) and the TRU level-2 amount (parameter).
-/

namespace Law.Acts.Varios.P1785

open Law
open Law.Prazos (ccEnd dentroDeDiasUteis mesesAntes porData pt)

/-! ## Shared helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `act` is on or before the last day of a period of `n` days counted from `event` (day of `event` not counted). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-! ## DL 24/2024 -/

/-- Source: DL 24/2024 [decreto] art. 21 (vigor 1900-01-01). Entry into force the day after publication (2024-03-26). -/
def dl24EntryIntoForce : Date := ⟨2024, 3, 27⟩

/-- Publication date of DL 24/2024 (DR n.º 61/2024, 2024-03-26), as shown in the DB header of every article. -/
def dl24Publication : Date := ⟨2024, 3, 26⟩

/-- Source: DL 24/2024 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Last day for the finance and environment ministers to approve the compensation portaria: 90 days from entry into force. -/
def art12PortariaDeadline : Date := dl24EntryIntoForce.addDays 90

/-- Wording of art. 111 RGGR under which a waste-management fee is liquidated. -/
inductive Wording | previous | dl24_2024
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 13 n.º 1 (vigor 1900-01-01). The fee owed by SGRU and treatment plants for calendar year 2023 is liquidated under art. 111 RGGR as worded by DL 24/2024; other years are not addressed (`none`). -/
def art13FeeWording (year : Nat) : Option Wording :=
  if year = 2023 then some .dl24_2024 else none

/-- Source: DL 24/2024 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Notifications of art. 6-A RGGR for articles placed on the market before entry into force are due within three months of publication. -/
def art13NotificationTimely (placedBeforeEntry : Bool) (submitted : Date) : Option Bool :=
  if placedBeforeEntry then some (decide (submitted ≤ addMonths dl24Publication 3)) else none

/-- Rules governing a landfill licensing procedure. -/
inductive LandfillRules | newArt18 | rulesAtSubmission
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 14 n.º 1 (vigor 1900-01-01). New art. 18 RJDRA for procedures started after entry into force; rules in force at submission for those started before; a procedure started on the entry day itself is in neither branch (`none`). -/
def art14Rules (started : Date) : Option LandfillRules :=
  if dl24EntryIntoForce < started then some .newArt18
  else if started < dl24EntryIntoForce then some .rulesAtSubmission
  else none

/-- The text leaves the entry day itself uncovered (note, not a finding). -/
theorem art14_entry_day_gap : art14Rules dl24EntryIntoForce = none := by decide

/-- Source: DL 24/2024 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Landfills licensed at entry into force update their financial guarantee within one year of entry into force (without prejudice to art. 20 n.º 3 RJDRA, an input). -/
def art14GuaranteeUpdateOk (licensedAtEntry art20n3Applies : Bool) (updated : Option Date) : Bool :=
  !licensedAtEntry || art20n3Applies ||
    match updated with
    | some d => decide (d ≤ addMonths dl24EntryIntoForce 12)
    | none => false

/-- Source: DL 24/2024 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Managing entities comply with art. 11 n.º 2 DL 152-D/2017 within one year of publication. -/
def art15ComplianceDeadline : Date := addMonths dl24Publication 12

/-- Source: DL 24/2024 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Art. 16 n.º 18 DL 152-D/2017 does not apply to licensing applications under analysis by APA and DGAE at publication. -/
def art15n18Applies (underAnalysisAtPublication : Bool) : Bool := !underAnalysisAtPublication

/-- Source: DL 24/2024 [decreto] art. 15 n.º 3 (vigor 1900-01-01). In case of APA/DGAE divergence, the Government members are called in at least 30 days before the final issuing date. -/
def art15ReferralTimely (referral finalIssuingDate : Date) : Bool :=
  decide (referral.toDays + 30 ≤ finalIssuingDate.toDays)

/-- Source: DL 24/2024 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Fee for a new licence application: waived if the entity already paid the appraisal fee of art. 3 a) Portaria 213/2021. -/
def art15NewLicenceFee (fee : Cents) (paidUnderPortaria213 : Bool) : Cents :=
  if paidUnderPortaria213 then 0 else fee

/-- Source: DL 24/2024 [decreto] art. 15 n.º 5 (vigor 1900-01-01). Reusable packaging placed on the market must carry the art. 28 n.º 7 marking from one year after the marking rules were published on the APA and DGAE sites. -/
def art15MarkingRequired (rulesPublicised today : Date) : Bool :=
  decide (addMonths rulesPublicised 12 < today)

/-- Source: DL 24/2024 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Arts. 18 n.os 2, 9, 10 and 30 n.º 5 DL 152-D/2017 apply to the packaging managing entities 12 months after entry into force. -/
def art16PackagingRulesApply (today : Date) : Bool :=
  decide (addMonths dl24EntryIntoForce 12 ≤ today)

/-- Who fixes the SGRU financial counterparts / allocation and compensation during the period. -/
inductive Authority | despachoMinisters | cager | ordinaryRegime
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 16 n.os 2-4 (vigor 1900-01-01). During the 12 months, counterparts are set by ministerial despacho (n.º 2) and allocation/compensation by CAGER (n.º 3, supporting ERSAR, n.º 4); afterwards the ordinary regime. -/
def art16CounterpartAuthority (today : Date) : Authority :=
  if art16PackagingRulesApply today then .ordinaryRegime else .despachoMinisters

/-- Source: DL 24/2024 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Compensation payments are due within 15 days of CAGER's communication of the amount. -/
def art16PaymentTimely (communicated paid : Date) : Bool := withinDays communicated paid 15

/-- Source: DL 24/2024 [decreto] art. 17 n.º 1 (vigor 2024-05-18). The SDR starts operating on entry into force. -/
def art17SdrStart : Date := dl24EntryIntoForce

/-- Source: DL 24/2024 [decreto] art. 17 n.º 3 (vigor 2024-05-18). Marking rules and technical specifications are approved by APA and DGAE within 30 days of the confirmation of the first SDR licence. -/
def art17RulesTimely (firstLicence rulesPublished : Date) : Bool := withinDays firstLicence rulesPublished 30

/-- Source: DL 24/2024 [decreto] art. 17 n.º 2 (vigor 2024-05-18). Packers file adhesion and registration of packaging already sold within 120 days of the publication of the marking rules and specifications. -/
def art17AdhesionTimely (rulesPublished filed : Date) : Bool := withinDays rulesPublished filed 120

/-- If the rules come out in time, a timely adhesion is filed at most 150 days after the first licence. -/
theorem art17_adhesion_within_150 (lic pub filed : Date) (h : art17RulesTimely lic pub = true)
    (h2 : art17AdhesionTimely pub filed = true) : filed.toDays ≤ lic.toDays + 150 := by
  simp only [art17RulesTimely, art17AdhesionTimely, withinDays, decide_eq_true_eq] at h h2
  omega

/-- Management channel for a package. -/
inductive Channel | sdr | sigreOrIndividual
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 17 n.º 4 (vigor 2024-05-18). Packaging placed on the market before the SDR starts operating is managed through the integrated system or an individual system. -/
def art17Channel (sdrOperation placed : Date) : Channel :=
  if placed < sdrOperation then .sigreOrIndividual else .sdr

/-- Source: DL 24/2024 [decreto] art. 17 n.º 5 (vigor 2024-05-18). The scope review is due three years after the SDR starts operating; candidates named: beverages with more than 25 % dairy ingredients, 3 litres or more, or sold as service packaging (dairy share in milli-percent, volume in ml). -/
def art17ReviewDue (sdrOperation today : Date) : Bool := decide (addMonths sdrOperation 36 ≤ today)

/-- Source: DL 24/2024 [decreto] art. 17 n.º 5 (vigor 2024-05-18). Packaging types named as candidates for inclusion at the review. -/
def art17ReviewCandidate (dairyShare : Rate) (volumeMl : Nat) (servicePackaging : Bool) : Bool :=
  decide (25000 < dairyShare) || decide (3000 ≤ volumeMl) || servicePackaging

/-! ## DL 20/2013 -/

/-- Source: DL 20/2013 [decreto] art. 9 (vigor 1900-01-01). Entry into force the day after publication (2013-02-14). -/
def dl20EntryIntoForce : Date := ⟨2013, 2, 15⟩

/-- Cut-off date used throughout art. 7. -/
def cutoff2012 : Date := ⟨2012, 7, 21⟩

/-- Source: DL 20/2013 [decreto] art. 7 n.º 1 (vigor 2013-09-06). The first audit of art. 167 n.º 1 DL 176/2006 is carried out by 2013-09-21. -/
def art7FirstAuditTimely (audit : Date) : Bool := decide (audit ≤ ⟨2013, 9, 21⟩)

/-- Source: DL 20/2013 [decreto] art. 7 n.os 2, 3, 5 (vigor 2013-09-06). A risk-management system is required for an authorisation granted before 2012-07-21 only if INFARMED imposed it (risk concerns, reasoned notice) and did not revoke it after the hearing; `none` for later authorisations (general regime). -/
def art7RmsRequired (granted : Date) (riskConcerns imposed revokedAfterHearing : Bool) : Option Bool :=
  if granted < cutoff2012 then some (riskConcerns && imposed && !revokedAfterHearing) else none

/-- Last day of a period of `n` days for an act under art. 7, counted from `trigger`.

Source: DL 20/2013 [anexo2] art. 196 n.º 1 (vigor 1900-01-01).

Source: DL 47344/1966 [anexo] arts. 279 and 296 (vigor 1900-01-01). -/
def art7PeriodEnd (trigger : Date) (n : Nat) : Date := Date.ofDays (ccEnd pt trigger.toDays n)

/-- Source: DL 20/2013 [decreto] art. 7 n.º 4 (vigor 2013-09-06). INFARMED must grant a written hearing when the holder asks within 30 days of the notification. -/
def art7HearingOwed (notified : Date) (request : Option Date) : Bool :=
  match request with
  | some r => decide (notified ≤ r) && decide (r ≤ art7PeriodEnd notified 30)
  | none => false

/-- Source: DL 20/2013 [decreto] art. 7 n.º 6 (vigor 2013-09-06). Pre-2012-07-21 authorisations without PSUR conditions follow art. 173-A n.º 2 until another periodicity, other dates, or a decision under art. 173-A n.os 3-4. -/
def art7PsurUnder173A (granted : Date) (hasPsurConditions otherPeriodicity otherDates decision173A : Bool) : Bool :=
  decide (granted < cutoff2012) && !hasPsurConditions && !(otherPeriodicity || otherDates || decision173A)

/-- Source: DL 20/2013 [decreto] art. 7 n.º 7 (vigor 2013-09-06). For pre-2012-07-21 authorisations the master-file duty applies from the earlier of renewal and 2015-07-21. -/
def art7MasterFileStart (renewal : Option Date) : Date :=
  match renewal with
  | some r => if r ≤ ⟨2015, 7, 21⟩ then r else ⟨2015, 7, 21⟩
  | none => ⟨2015, 7, 21⟩

theorem art7_masterFile_by_2015 (r : Option Date) : art7MasterFileStart r ≤ ⟨2015, 7, 21⟩ := by
  unfold art7MasterFileStart
  split
  · split
    · assumption
    · show (⟨2015, 7, 21⟩ : Date).key ≤ (⟨2015, 7, 21⟩ : Date).key; exact Nat.le_refl _
  · show (⟨2015, 7, 21⟩ : Date).key ≤ (⟨2015, 7, 21⟩ : Date).key; exact Nat.le_refl _

/-- Source: DL 20/2013 [decreto] art. 7 n.º 8 (vigor 2013-09-06). Arts. 175-C to 175-H apply only to studies started after 2012-07-21. -/
def art7StudyProcedureApplies (studyStart : Date) : Bool := decide (cutoff2012 < studyStart)

/-- Source: DL 20/2013 [decreto] art. 7 n.º 9 (vigor 2013-09-06). Electronic transmission to Eudravigilance applies six months after the Agency announced the functionalities. -/
def art7EudravigilanceApplies (announced : Option Date) (today : Date) : Bool :=
  match announced with
  | some a => decide (addMonths a 6 ≤ today)
  | none => false

/-- Recipient of a serious suspected adverse reaction while Eudravigilance is not functional. -/
inductive Recipient | infarmed | agency | agencyAndOnRequestMS
  deriving DecidableEq, Repr

/-- Source: DL 20/2013 [decreto] art. 7 n.º 10 (vigor 2013-09-06). While Eudravigilance is not functional, serious suspected reactions go to INFARMED (national territory) or the Agency (third country, and on request the member states) within 15 days of knowledge. -/
def art7SeriousRecipient (nationalTerritory memberStateRequest : Bool) : Recipient :=
  if nationalTerritory then .infarmed else if memberStateRequest then .agencyAndOnRequestMS else .agency

/-- Source: DL 20/2013 [decreto] art. 7 n.º 10 (vigor 2013-09-06). 15-day notification deadline from knowledge. -/
def art7SeriousTimely (knowledge notified : Date) : Bool :=
  decide (notified ≤ art7PeriodEnd knowledge 15)

/-- Notified on 15 May 2015, the 30 days end on Sunday, 14 June, and a request on Monday is in time.
Known on Monday, 2 March 2015, a reaction is notified until Monday, the 16th. -/
example :
    art7HearingOwed ⟨2015, 5, 15⟩ (some ⟨2015, 6, 15⟩) = true ∧
    art7HearingOwed ⟨2015, 5, 15⟩ (some ⟨2015, 6, 16⟩) = false ∧
    art7SeriousTimely ⟨2015, 3, 2⟩ ⟨2015, 3, 16⟩ = true ∧
    art7SeriousTimely ⟨2015, 3, 2⟩ ⟨2015, 3, 17⟩ = false := by
  decide +kernel

/-- Source: DL 20/2013 [decreto] art. 7 n.º 11 (vigor 2013-09-06). Non-serious national reactions are notified to INFARMED only on its request, while Eudravigilance is not functional. -/
def art7NonSeriousDuty (eudraFunctional infarmedRequested : Bool) : Bool := !eudraFunctional && infarmedRequested

/-- Source: DL 20/2013 [decreto] art. 7 n.os 13, 14 (vigor 2013-09-06). PSURs go to the Agency 12 months after the repository was announced; before that, to INFARMED. -/
def art7PsurToAgency (repositoryAnnounced : Option Date) (today : Date) : Bool :=
  match repositoryAnnounced with
  | some a => decide (addMonths a 12 ≤ today)
  | none => false

/-- Source: DL 20/2013 [decreto] art. 7 n.º 15 (vigor 2013-09-06). Art. 159 n.os 5-7 DL 176/2006 produce effects only from entry into force. -/
def art7Art159Effective (d : Date) : Bool := decide (dl20EntryIntoForce ≤ d)

/-- Source: DL 20/2013 [decreto] art. 7 n.º 16 (vigor 2013-09-06). While Eudravigilance is not functional, INFARMED makes the notification of art. 172 n.º 7 b) only if the Agency asks. -/
def art7InfarmedNotifies (eudraFunctional agencyAsked : Bool) : Bool := eudraFunctional || agencyAsked

/-! ## DL 74/2006 art. 79 -/

/-- Outcome of an alteration-registration request. -/
inductive Outcome | registered | refused | pending | tacitlyApproved
  deriving DecidableEq, Repr

/-- Source: DL 74/2006 [corpo] art. 79 (vigor 1900-01-01). Decision within 30 business days of receipt; refusal only when legal rules are violated (n.º 2); past the deadline without a decision the request is tacitly approved (n.º 4). `decision = some refuse?`. -/
def art79Outcome (isBD : Date → Bool) (receipt today : Date) (decision : Option (Date × Bool))
    (violatesLaw : Bool) : Outcome :=
  let late (d : Date) := !dentroDeDiasUteis (porData isBD) receipt 30 d
  match decision with
  | some (d, refuse) =>
      if late d then .tacitlyApproved
      else if refuse && violatesLaw then .refused else .registered
  | none => if late today then .tacitlyApproved else .pending

/-- Received on Friday, 9 January 2026: the last day is Friday, 20 February. On Saturday the request
is tacitly approved, and a registration comes too late. -/
example :
    let util := fun t : Date => decide (t.weekday < 5)
    [⟨2026, 2, 20⟩, ⟨2026, 2, 21⟩].map (art79Outcome util ⟨2026, 1, 9⟩ · none false) =
      [.pending, .tacitlyApproved] ∧
    [⟨2026, 2, 20⟩, ⟨2026, 2, 21⟩].map (fun d => art79Outcome util ⟨2026, 1, 9⟩ d
      (some (d, false)) false) = [.registered, .tacitlyApproved] := by
  decide +kernel

/-- A refusal is never the outcome when there is no violation of the law. -/
theorem art79_no_refusal_without_violation (isBD : Date → Bool) (r t : Date) (dec : Option (Date × Bool)) :
    art79Outcome isBD r t dec false ≠ .refused := by
  rcases dec with _ | ⟨d, rf⟩
  · simp only [art79Outcome]
    split <;> simp
  · simp only [art79Outcome, Bool.and_false]
    split <;> simp

/-! ## Lei 11/1990 -/

/-- Source: Lei 11/1990 [corpo] art. 2 (vigor 2011-09-14). Companies of art. 86 n.º 3 CRP whose main activity is in a reserved sector may be privatised only up to 49 % of the capital (share in milli-percent). -/
def art2PrivatisationAllowed (reservedSector : Bool) (share : Rate) : Bool :=
  !reservedSector || decide (share ≤ 49000)

/-- In a reserved sector the public side always keeps a majority (at least 51 %). -/
theorem art2_public_majority (s : Rate) (h : art2PrivatisationAllowed true s = true) : 51000 ≤ 100000 - s := by
  simp [art2PrivatisationAllowed] at h; unfold Rate at *; omega

/-- Source: Lei 11/1990 [corpo] art. 20 n.º 7 (vigor 2011-09-14). Attendance fee per meeting: 10 % of TRU level 2 (parameter), in units of 10⁻⁵ cent, plus subsistence allowances. -/
def art20AttendanceFee (truLevel2 allowances : Cents) : Int := scaled truLevel2 10000 + allowances * 100000

/-- Source: Lei 11/1990 [corpo] art. 20 n.os 6, 7 (vigor 2011-09-14). Members are appointed by despacho of the Prime Minister on the Finance Minister's proposal; cumulation with the origin salary only if the despacho so determines. -/
def art20MayCumulate (despachoAllows : Bool) : Bool := despachoAllows

/-- Source: Lei 11/1990 [corpo] art. 27-A (vigor 2011-09-14). The Government sets the strategic-assets regime within 90 days of entry into force (start date a parameter). -/
def art27ADeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-! ## DL 10-A/2020 -/

/-- Source: DL 10-A/2020 [corpo] art. 36 (vigor 1900-01-01). Entry into force the day after publication (2020-03-13). -/
def dl10AEntryIntoForce : Date := ⟨2020, 3, 14⟩

/-- Kinds of document distinguished by art. 16. -/
inductive DocKind
  | genericRenewable      -- n.º 1
  | civilRegistry         -- n.º 2: cartão de cidadão, certidões, certificados, licenças, autorizações
  | adseCard              -- n.º 4
  | fishingMonthlyAnnual  -- n.º 6
  | drivingLicence        -- n.º 7
  | residence             -- n.º 8
  | residenceUkraine      -- n.º 10
  deriving DecidableEq, Repr

/-- Source: DL 10-A/2020 [corpo] art. 16 n.º 1 (vigor 2024-06-29). Expiry from entry into force or in the 15 days immediately before. -/
def art16Covered (expiry : Date) : Bool := decide (dl10AEntryIntoForce.toDays ≤ expiry.toDays + 15)

/-- Literal or "n.º 3 limit" reading of n.º 1 (see Findings). -/
inductive Reading | literal | limitFromN3
  deriving DecidableEq, Repr

/-- Source: DL 10-A/2020 [corpo] art. 16 (vigor 2024-06-29). Whether an expired document must be accepted on `today`; `none` when the article does not govern it (driving licences: EU Reg. 2021/267, n.º 7; Ukraine documents excluded from n.os 8-9, n.º 10). Fishing licences valid on the n.º 1 date are extended by the ban period (n.º 6). -/
def art16Accepted (rd : Reading) (k : DocKind) (expiry today : Date) (scheduled : Bool)
    (validAtEntry : Bool) (banDays : Nat) : Option Bool :=
  match k with
  | .genericRenewable =>
      match rd with
      | .literal => some (art16Covered expiry)
      | .limitFromN3 => some (art16Covered expiry && (decide (today ≤ ⟨2021, 12, 31⟩) || scheduled))
  | .civilRegistry => some (art16Covered expiry && (decide (today ≤ ⟨2021, 12, 31⟩) || scheduled))
  | .adseCard => some (art16Covered expiry && decide (today ≤ ⟨2021, 12, 31⟩))
  | .fishingMonthlyAnnual => some (validAtEntry && decide (today.toDays ≤ expiry.toDays + banDays))
  | .drivingLicence => none
  | .residence => some (art16Covered expiry && (decide (today ≤ ⟨2025, 6, 30⟩) || scheduled))
  | .residenceUkraine => none

/-- Finding (depends on the reading): if n.º 1 has no end date, a generic renewable document that
expired in 2025 must still be accepted in 2030, unscheduled. Under the limit of n.º 3 it need
not. -/
theorem art16_generic_literal_unbounded :
    art16Accepted .literal .genericRenewable ⟨2025, 1, 1⟩ ⟨2030, 1, 1⟩ false false 0 = some true := by decide

/-- The two readings of n.os 1 and 3 give opposite answers for a generic renewable document after
2021-12-31, unscheduled: the defect exists only in the literal one. -/
theorem art16_readings_differ :
    art16Accepted .literal .genericRenewable ⟨2021, 6, 1⟩ ⟨2022, 1, 1⟩ false false 0 ≠
    art16Accepted .limitFromN3 .genericRenewable ⟨2021, 6, 1⟩ ⟨2022, 1, 1⟩ false false 0 := by decide

/-- The 15-day look-back starts on 2020-02-28 (2020 is a leap year). -/
theorem art16_window_start : art16Covered ⟨2020, 2, 28⟩ = true ∧ art16Covered ⟨2020, 2, 27⟩ = false := by decide

/-- Source: DL 10-A/2020 [corpo] art. 35-O (vigor 1900-01-01). Patient-transport vehicles may circulate without IMT prior licensing, with only the inspection certificate, until 2022-12-31. -/
def art35OMayCirculateUnlicensed (hasInspectionCertificate : Bool) (today : Date) : Bool :=
  hasInspectionCertificate && decide (today ≤ ⟨2022, 12, 31⟩)

/-- Source: DL 10-A/2020 [corpo] art. 35-Y a) (vigor 2021-12-23). Existing cogeneration plants with injection power ≤ 20 MW (in kW), substantially renovated without changing the injection power, may access the special remuneration modality, keeping their control title. -/
def art35YSpecialAccess (existing : Bool) (injectionKW : Nat) (substantialRenovation injectionChanged : Bool) : Bool :=
  existing && decide (injectionKW ≤ 20000) && substantialRenovation && !injectionChanged

/-- Source: DL 10-A/2020 [corpo] art. 35-Y b) (vigor 2021-12-23). Supply under art. 4-B n.º 6 b) DL 23/2010 that does not use the RESP is exempt from network access tariffs. -/
def art35YAccessTariff (tariff : Cents) (usesRESP : Bool) : Cents := if usesRESP then tariff else 0

/-- Source: DL 10-A/2020 [corpo] art. 35-Y f) (vigor 2021-12-23). Energy from the new units of e) is metered per unit and may not exceed the allotted RESP injection capacity (ii). -/
def art35YInjectionOk (injectedKW allottedKW : Nat) : Bool := decide (injectedKW ≤ allottedKW)

/-- Source: DL 10-A/2020 [corpo] art. 35-Y g) (vigor 2021-12-23). The stay in the general modality before returning to the special modality lasts at most one year. -/
def art35YReturnDeadline (enteredGeneral : Date) : Date := addMonths enteredGeneral 12

/-- Source: DL 10-A/2020 [corpo] art. 37-A (vigor 1900-01-01). Arts. 26, 28-A and 28-B are in force until 2020-12-31 and art. 20 until 2022-09-30 (n.º 3 revoked); `none` for other articles. -/
def art37AInForce (article : String) (d : Date) : Option Bool :=
  if article = "26" || article = "28-A" || article = "28-B" then some (decide (d ≤ ⟨2020, 12, 31⟩))
  else if article = "20" then some (decide (d ≤ ⟨2022, 9, 30⟩))
  else none

/-! ## DL 92/2017 art. 7 -/

/-- Source: DL 92/2017 [decreto] art. 10 (vigor 1900-01-01). Entry into force on the first day of the month after publication (2017-07-31). -/
def dl92EntryIntoForce : Date := ⟨2017, 8, 1⟩

/-- Source: DL 92/2017 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The prior-communication regime of art. 7 DL 123/2009 applies only to procedures started after entry into force. -/
def art7PriorCommunicationApplies (started : Date) : Bool := decide (dl92EntryIntoForce < started)

/-- Source: DL 92/2017 [decreto] art. 7 n.º 2 (vigor 1900-01-01). ANACOM approves the art. 19 n.º 4 regulation within 150 days of entry into force. -/
def art7AnacomDeadline : Date := dl92EntryIntoForce.addDays 150

/-- Source: DL 92/2017 [decreto] art. 7 n.º 4 (vigor 1900-01-01). SIIA information within 60 days of entry into force, or 60 more days in cases of high extent or complexity proven to ANACOM. -/
def art7SiiaDeadline (complexProven : Bool) : Date :=
  dl92EntryIntoForce.addDays (if complexProven then 120 else 60)

/-- Source: DL 92/2017 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Entities that acquire suitable infrastructure within 60 days of entry into force may opt for the n.º 4 deadline. -/
def art7MayUseN4Deadline (acquired : Date) : Bool :=
  decide (dl92EntryIntoForce ≤ acquired) && withinDays dl92EntryIntoForce acquired 60

/-- Source: DL 92/2017 [decreto] art. 7 n.os 6, 7 (vigor 1900-01-01). Communications to ANACOM within 30 days of entry into force. -/
def art7CommunicationDeadline : Date := dl92EntryIntoForce.addDays 30

/-- Obligation of art. 7 whose breach is an offence. -/
inductive Obligation | siia | infrastructureEntities | ecCompanies
  deriving DecidableEq, Repr

/-- Source: DL 92/2017 [decreto] art. 7 n.º 8 (vigor 1900-01-01). Breach of n.os 4, 6, 7 is punished under art. 89 n.º 1 d), g), m) DL 123/2009 respectively. -/
def art7OffenceAlinea : Obligation → Char
  | .siia => 'd' | .infrastructureEntities => 'g' | .ecCompanies => 'm'

/-- Source: DL 92/2017 [decreto] art. 7 n.os 4, 6, 7, 8 (vigor 1900-01-01). Whether an obligation was breached (performed after its deadline or not at all). -/
def art7Breached (o : Obligation) (complexProven : Bool) (done : Option Date) : Bool :=
  let dl := match o with
    | .siia => art7SiiaDeadline complexProven
    | _ => art7CommunicationDeadline
  match done with
  | some d => decide (dl < d)
  | none => true

/-! ## DL 81/2008 -/

/-- Source: DL 81/2008 [corpo] art. 18 (vigor 1900-01-01). Entry into force the day after publication (2008-05-16). -/
def dl81EntryIntoForce : Date := ⟨2008, 5, 17⟩

/-- Publication date of DL 81/2008 (DR n.º 95/2008, 2008-05-16), from the DB header. -/
def dl81Publication : Date := ⟨2008, 5, 16⟩

/-- An item of the project that started before the application date. -/
inductive EarlyItem
  | study (done : Date)                                   -- n.º 1 a)
  | advance (paid : Date) (amount value : Cents) (delivered : Bool)  -- n.º 1 b)
  | other
  deriving Repr

/-- Source: DL 81/2008 [corpo] art. 5 n.º 1 a), b) (vigor 2014-11-07); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. An item begun before the application is tolerated:
studies done at most 12 months before; advances paid at most 6 months before, at most 40 % of the
item value, goods not yet delivered. -/
def art5ItemExcepted (application : Date) : EarlyItem → Bool
  | .study d => decide (mesesAntes application 12 ≤ d)
  | .advance p a v dlv => decide (mesesAntes application 6 ≤ p) && decide (100 * a ≤ 40 * v) && !dlv
  | .other => false

/-- Application of 31 August: an advance paid on 28 February is tolerated, one of the 27th is not.
-/
example :
    art5ItemExcepted ⟨2026, 8, 31⟩ (.advance ⟨2026, 2, 28⟩ 40 100 false) = true ∧
    art5ItemExcepted ⟨2026, 8, 31⟩ (.advance ⟨2026, 2, 27⟩ 40 100 false) = false := by decide

/-- Application of 29 February 2028: a study of 28 February 2027 is tolerated, one of the 27th is
not. -/
example :
    art5ItemExcepted ⟨2028, 2, 29⟩ (.study ⟨2027, 2, 28⟩) = true ∧
    art5ItemExcepted ⟨2028, 2, 29⟩ (.study ⟨2027, 2, 27⟩) = false := by decide

/-- Source: DL 81/2008 [corpo] art. 5 (vigor 2014-11-07). General admissibility: the project did not start before the application except for the n.º 1 items, or it started while calls were closed (c); not applicable to art. 3 n.º 1 e) applications (n.º 3) or art. 17 n.º 3 cases (n.º 2); fishing vessels must not be on an IUU list at application (n.º 4). -/
def art5Admissible (application : Date) (earlyItems : List EarlyItem) (startedWhileClosed art3e art17n3
    isFishingVessel onIUUList : Bool) : Bool :=
  (art3e || art17n3 || startedWhileClosed || earlyItems.all (art5ItemExcepted application)) &&
    !(isFishingVessel && onIUUList)

/-- Source: DL 81/2008 [corpo] art. 8 n.º 3 (vigor 2014-11-07). Final score: −50 points when the vessel was used in at least three final coima decisions (art. 21-A n.os 1-2 DL 278/87) in the two calendar years before the application. `decisionYears` lists the years of those decisions. -/
def art8FinalScore (baseScore : Int) (isVessel : Bool) (applicationYear : Nat) (decisionYears : List Nat) : Int :=
  let n := (decisionYears.filter fun y => decide (applicationYear - 2 ≤ y ∧ y < applicationYear)).length
  if isVessel && decide (3 ≤ n) then baseScore - 50 else baseScore

/-- Source: DL 81/2008 [corpo] art. 8 n.os 2, 5 (vigor 2014-11-07). Excluded when below the regime's minimum score or when a situation of art. 4 n.º 2 g), h), i) arises after application. -/
def art8Excluded (finalScore : Int) (minScore : Option Int) (laterGHI : Bool) : Bool :=
  laterGHI || match minScore with | some m => decide (finalScore < m) | none => false

/-- Source: DL 81/2008 [corpo] art. 8 n.º 4 (vigor 2014-11-07). Projects listed by descending score are funded while the cumulative amount fits the PROMAR allocation. -/
def fundedPrefix : List Cents → Cents → List Cents
  | [], _ => []
  | a :: as, budget => if a ≤ budget then a :: fundedPrefix as (budget - a) else []

/-- The funded projects never exceed the allocation (for non-negative amounts). -/
theorem fundedPrefix_within_budget (l : List Cents) (b : Cents) (hb : 0 ≤ b) :
    (fundedPrefix l b).foldr (· + ·) 0 ≤ b := by
  unfold Cents at *
  induction l generalizing b with
  | nil => simp [fundedPrefix]; omega
  | cons a as ih =>
    unfold fundedPrefix
    split
    · rename_i hab
      have hab' : a ≤ b := hab
      have := ih (b - a) (by omega); simp only [List.foldr]; omega
    · simp; omega

/-- Source: DL 81/2008 [corpo] art. 9 n.os 4, 5 (vigor 2010-04-25). The signed draft is returned within 60 calendar days of notification; failure for reasons imputable to the beneficiary makes the decision lapse. -/
def art9Lapses (notified : Date) (returned : Option Date) (imputable : Bool) : Bool :=
  imputable && match returned with
    | some r => !withinDays notified r 60
    | none => true

/-- Source: DL 81/2008 [corpo] art. 9 n.º 7 (vigor 2010-04-25). When the formal contract is dispensed, it is deemed concluded with IFAP five days after notification of approval. -/
def art9DeemedConcluded (notified : Date) : Date := notified.addDays 5

/-- Source: DL 81/2008 [corpo] art. 11 f) (vigor 2014-11-07). Project documentation is kept until three years after PROMAR closes. -/
def art11KeepDocsUntil (promarClosing : Date) : Date := addMonths promarClosing 36

/-- Source: DL 81/2008 [corpo] art. 11 g) (vigor 2014-11-07). No disposal or encumbrance of supported assets without authorisation for five years after completion (date of payment of the last invoice), or until the end of the repayment period if later. -/
def art11LockUntil (lastInvoicePaid : Date) (repaymentEnd : Option Date) : Date :=
  let five := addMonths lastInvoicePaid 60
  match repaymentEnd with
  | some r => if five < r then r else five
  | none => five

/-- Source: DL 81/2008 [corpo] art. 11 g), l) (vigor 2014-11-07). A disposal on `d` breaches the obligations unless authorised or after the lock; l) access conditions g)-i) of art. 4 n.º 2 must hold until completion. -/
def art11DisposalBreach (lastInvoicePaid : Date) (repaymentEnd : Option Date) (authorised : Bool) (d : Date) : Bool :=
  !authorised && decide (d ≤ art11LockUntil lastInvoicePaid repaymentEnd)

/-- Source: DL 81/2008 [corpo] art. 13 n.º 4 (vigor 2014-11-07). After resolution, the promoter (alone or jointly in a dominant position) may not apply during PROMAR, never less than three years, unless the resolution is for non-execution with due justification and everything received was repaid. -/
def art13BarredUntil (resolution promarEnd : Date) (nonExecutionJustified fullyRepaid : Bool) : Option Date :=
  if nonExecutionJustified && fullyRepaid then none
  else
    let three := addMonths resolution 36
    some (if three < promarEnd then promarEnd else three)

/-- Source: DL 81/2008 [corpo] art. 13 n.º 4 (vigor 2014-11-07). Whether an application on `d` is barred. -/
def art13Barred (resolution promarEnd : Date) (justified repaid dominantOrIndividual : Bool) (d : Date) : Bool :=
  dominantOrIndividual &&
    match art13BarredUntil resolution promarEnd justified repaid with
    | some u => decide (resolution ≤ d) && decide (d ≤ u)
    | none => false

/-- The bar, when it applies, ends no earlier than three years after the resolution. -/
theorem art13_at_least_three_years (r e u : Date) (j p : Bool) (h : art13BarredUntil r e j p = some u) :
    addMonths r 36 ≤ u := by
  unfold art13BarredUntil at h
  split at h
  · cases h
  · simp only [Option.some.injEq] at h
    subst h
    split
    · rename_i hlt; show (addMonths r 36).key ≤ e.key; exact Nat.le_of_lt hlt
    · show (addMonths r 36).key ≤ (addMonths r 36).key; exact Nat.le_refl _

/-- Source: DL 81/2008 [corpo] art. 17 n.os 1, 2 (vigor 2010-04-25). QCA III/IFOP applications not decided for lack of funds, with expenses after 2007-01-01, must be reformulated within 120 days of the publication of the support regime; otherwise they are deemed withdrawn. -/
def art17Withdrawn (regimePublished : Date) (reformulated : Option Date) : Bool :=
  match reformulated with
  | some r => !withinDays regimePublished r 120
  | none => true

/-- Source: DL 81/2008 [corpo] art. 17 n.º 1 (vigor 2010-04-25). Scope: undecided for lack of funds, expenses after 2007-01-01. -/
def art17InScope (undecidedForLackOfFunds : Bool) (firstExpense : Date) : Bool :=
  undecidedForLackOfFunds && decide (⟨2007, 1, 1⟩ < firstExpense)

/-- Source: DL 81/2008 [corpo] art. 17 n.º 3 (vigor 2010-04-25). Derogating art. 5 n.º 1: projects started after 2007-01-01 and before the regime's entry into force are admissible if the application is filed within 180 days of that entry into force (the first date named). -/
def art17n3Admissible (regimeEntry projectStart application : Date) : Bool :=
  decide (⟨2007, 1, 1⟩ < projectStart) && decide (projectStart < regimeEntry) && withinDays regimeEntry application 180

/-- Under the chronological reading of «primeira daquelas datas» (2007-01-01), the window would close before
DL 81/2008 was published. -/
theorem art17_chronological_reading_absurd : (Date.addDays ⟨2007, 1, 1⟩ 180) < dl81Publication := by decide

/-- Source: DL 81/2008 [corpo] art. 17-A (vigor 2010-04-25). Portaria 165-B/2009 aquaculture applications undecided for lack of funds, with expenses after 2007-01-01, may move to PROMAR if reformulated within 120 days of the addition's entry into force (parameter). -/
def art17AMayTransition (additionEntry : Date) (undecidedForLackOfFunds : Bool) (firstExpense : Date)
    (reformulated : Option Date) : Bool :=
  undecidedForLackOfFunds && decide (⟨2007, 1, 1⟩ < firstExpense) &&
    match reformulated with
    | some r => withinDays additionEntry r 120
    | none => false

end Law.Acts.Varios.P1785
