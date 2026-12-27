import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Varios batch 1980: local-authority accounts (POCAL, DL 54-A/99), SNS debt collection (DL 218/99), professional
# traineeships (DL 326/99), audiotext advertising (DL 175/99), sports medical exams (DL 345/99), SEF career
# availability (DL 290-A/2001), crimes on board aircraft (DL 254/2003), flight-duty limits (DL 139/2004)

## Validity
* DL 192/2015 art. 17 n.º 1 b) revoked DL 54-A/1999, except points 2.9, 3.3 and 8.3.1 of its
  accounting plan, which are not formalized here. For the local administration the effect was put
  off from 2018-01-01 (art. 18 n.º 1) to 2020-01-01 (DL 33/2018 art. 79 n.º 1, DL 84/2019 art. 86
  n.º 1).
* DL 18/2010 art. 22 revoked DL 326/1999, from 2010-03-20 (art. 23). It still governs the
  traineeships under way on that date, until they end (art. 21 n.º 1). In the wording in force
  since 2014-10-01, art. 21 n.º 2 also keeps it for the purposes of DL 94/2006 art. 1 n.º 2, which
  is not in the DB, and of DL 18/2010 art. 2 n.º 3, on the traineeships of the autonomous regions
  and the local administration.
* The DB still prints the articles of both acts that are formalized here as in force. Outside
  those exceptions this module formalizes the text before the revocation.

## Articles formalized
* DL 54-A/1999 art. 6 (copy to the CCR within 30 days of approval; seat rule for several CCRs), 7 (INE, 30 days),
  8 (DGO: budgets and quarterly accounts within 30 days; annual account after approval), 10 (transitional option
  until 2002-01-01; POCAL mandatory from the 2002 exercise; early adopters' prerequisites), 13 (entry into force).
* DL 218/1999 art. 2 (payment within 30 days of the interpelação), 3 (three-year prescription from the end of the
  service), 6 (SNS civil-party request within 20 days of the notified accusation / pronúncia), 13 (art. 9 only for
  accidents from 0 h of the entry-into-force day).
* DL 326/1999 art. 4 (traineeship eligibility: age 18–30, qualification levels III–V, situation; priority when
  registered more than three months).
* DL 175/1999 art. 2 (advertising requirements and bans), 3 (coima frames, negligence, liable agents), 4 n.º 3
  (60 % / 40 % split of coimas), 6 (entry into force).
* DL 345/1999 art. 8 (age-step overclassification), 9 (appeal: 8 working days, deposit, three-doctor board, 15 / 5
  working days, costs), 12 (entry into force; six-month deferral for medical training).
* DL 290-A/2001 [anexo] art. 70 (availability: mandatory at 60, voluntary at 55 or 36 years of service; pay = 1/36 per
  year of service, at most 36).
* DL 254/2003 art. 4 (aggravation by one third, caps 25 years / 900 days; disobedience and false information
  frames), 9 (entry into force).
* DL 139/2004 [decreto] art. 10 (reinforced crew: quadro 3 limit, landings, weekly 8-hour excess), 11 (split duty:
  conditions for the quadro 4 increase, interval counting, rest place, two per seven days), 13 (standby 12 h,
  start of flight duty on short notice in the WOCL, 25 % counting).

## Modelling choices and readings
* Durations in minutes (`Nat`); day counts as day numbers (`Nat`, e.g. `Date.toDays`) or `Date.addDays`, trigger
  day excluded; working days via `Law.Prazos.addC` with a caller-supplied working-day predicate. Month and year
  periods use `addMonths` (day clamped to the end of the target month). The minimum notice of DL
  345/1999 art. 9 n.º 4 is counted back: at least five working days from the day of the notice,
  which counts, to the eve of the meeting.
* DL 218/1999 art. 3: the creditor claims by an act, so the end of the three years passes from a
  Sunday or holiday (Código Civil, arts. 279 e) and 296). The other reading: a prescription is a
  duration, and its end does not pass.
* The quadros n.os 1, 3, 4 and 5 of DL 139/2004 are not in the batch text: their values are parameters.
* Money as in the texts (escudos, `Nat`): DL 175/1999 art. 3 (vigor 2001-08-25) and DL 345/1999 art. 9 n.º 2 still
  state amounts in escudos.
* DL 290-A/2001 art. 70 n.º 3: «multiplicada pela expressão em anos do número de meses de serviço … o qual não pode
  ser superior a 36» is read as years of service capped at 36 (`availabilityPay`), so 36 years give the full pay.
  The literal alternative (months capped at 36, i.e. at most 3/36 of the pay) is `availabilityPayMonthsCap`;
  `art70_readings_differ` shows the gap.
* DL 326/1999 art. 4 n.º 1: «recém-saídos dos sistemas … à procura do primeiro emprego ou desempregados à procura de
  novo emprego» is read with «recém-saídos» qualifying both groups (`traineeEligible`); the alternative where only
  first-job seekers must be recent leavers is `traineeEligibleAlt` (`art4_readings_differ`). Age «entre os 18 e os 30
  anos» is read inclusive of 30.
* DL 254/2003 art. 4 n.º 2: limits in thirds of the unit (months of prison, days of fine) so «agravada de um terço» is
  exact; the 25-year / 900-day cap applies to both limits.
* DL 139/2004 art. 10 n.º 5–6: «não podem ser efectuadas mais de três aterragens dentro dos limites … do quadro n.º 3»
  plus «caso se efectuem quatro aterragens, os limites … são reduzidos em duas horas» are read together: up to three
  landings with the full quadro 3 limit, four with the limit minus 2 h, five or more not allowed.
* DL 139/2004 art. 11 n.º 3: «o tempo do intervalo superior a oito horas é contado a 50%» is read as the whole interval
  at 50 % (`intervalCountedX2`); the marginal reading (first 8 h at 100 %, excess at 50 %) is
  `intervalCountedX2Marginal`. Under the whole-interval reading the counted time drops from 8 h to 4 h 0,5 min when
  the interval passes 8 h (`interval_cliff`).
* Judgment ("equitativamente", "alojamento adequado", "casos especiais", "dúvidas fundamentadas") is a `Bool` input.

## Findings
None.

## Notes (not findings)
* DL 139/2004 art. 11 n.º 3 and art. 13 n.º 3 count time «para efeitos dos limites semanais, mensais, trimestrais e
  anuais previstos no artigo 15.º»; in the DB, art. 15 is «Deslocação do tripulante como passageiro» and the limits
  are in art. 16 («Limites semanais, mensais, trimestrais e anuais … quadro n.º 5»). The intent is clear; a
  cross-reference slip.
* In the DB, DL 139/2004 arts. 9, 12, 14, 15, 16 and 17 are marked revoked (vigor 2022-04-14) while arts. 10, 11 and
  13 are not; arts. 10 and 11 still refer to art. 9's quadro n.º 1, art. 14 n.º 1 and art. 17. Not resolved here.
* DL 218/1999 art. 13 governs only the temporal reach of art. 9, which the DB marks as revoked (version vigor
  2012-01-01); the entry-into-force date of DL 218/1999 is not in the batch and is a parameter.
* DL 345/1999 art. 9 still names the IND (art. 8 was updated to IPDJ, I. P.).
* DL 175/1999 art. 3: the frames for natural and legal persons overlap between 1 500 000$00 and 2 000 000$00
  (`coima_frames_overlap`); this is the usual design, not an error.
* DL 254/2003 art. 4 n.º 2: for a crime whose maximum exceeds 18 years and 9 months the cap absorbs the aggravation of
  the maximum, wholly at 25 years (`cap_absorbs_aggravation`).

## Left out
DL 54-A/1999 art. 6 n.º 3–4 (organisational); DL 218/1999 art. 6 n.º 1 beyond the Bool; DL 175/1999 art. 4 n.º 1–2
(competence); DL 345/1999 art. 8 n.º 2, 6, 9 (models, publicity) and art. 12 n.º 2; DL 139/2004 art. 10 n.º 3 as a
Bool. Triaged: DL 326/1999 art. 9 (preference factor without weight).
-/

namespace Law.Acts.Varios.P1980

open Law
open Law.Prazos (passaFim)

/-- Add `k` months to a date, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DL 54-A/1999 — POCAL -/

/-- Source: DL 54-A/1999 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Copy of the listed accounting documents sent to the
CCR «até 30 dias após a sua aprovação e independentemente da apreciação pelo órgão deliberativo» (day numbers; the
deliberative body's appreciation does not move the deadline, hence is not an input). -/
def ccrCopyTimely (approvalDay sentDay : Nat) : Bool := decide (sentDay ≤ approvalDay + 30)

/-- Source: DL 54-A/1999 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Recipient CCR: the only CCR covering the authority's
area, or, when its area spans more than one, the CCR where its seat lies. -/
def ccrRecipient {α : Type} (ccrsCovering : List α) (seatCcr : α) : α :=
  match ccrsCovering with
  | [c] => c
  | _ => seatCcr

/-- Source: DL 54-A/1999 [corpo] art. 7 (vigor 1900-01-01). Accounts sent to the INE within 30 days of approval. -/
def ineTimely (approvalDay sentDay : Nat) : Bool := decide (sentDay ≤ approvalDay + 30)

/-- Documents a municipality sends to the DGO, with the day that starts the period. -/
inductive DgoDoc
  | budget (approvalDay : Nat)
  | quarterlyAccount (quarterEndDay : Nat)
  | annualAccount (approvalDay : Nat)

/-- Source: DL 54-A/1999 [corpo] art. 8 n.º 1 e 2 (vigor 2006-01-01). Budgets within 30 days of approval, quarterly
accounts within 30 days after the quarter, the annual account after approval (no deadline stated); all by the DGO's
software file. -/
def dgoTimely (doc : DgoDoc) (sentDay : Nat) (viaDgoFile : Bool) : Bool :=
  viaDgoFile &&
  match doc with
  | .budget a => decide (a ≤ sentDay) && decide (sentDay ≤ a + 30)
  | .quarterlyAccount e => decide (e ≤ sentDay) && decide (sentDay ≤ e + 30)
  | .annualAccount a => decide (a ≤ sentDay)

/-- Accounting regime used for a set of accounts. -/
inductive Regime | previous | pocal
  deriving DecidableEq, Repr

/-- Source: DL 54-A/1999 [corpo] art. 10 n.º 1, 3 e 4 (vigor 2000-12-07). A regime choice is lawful: the POCAL is
mandatory for the 2002 exercise onwards; before 1 January 2002 the authority may choose, but an early POCAL adopter
must first approve the inventory, its valuation, the opening balance, forecast documents and internal control. -/
def regimeLawful (exerciseYear : Nat) (r : Regime) (prerequisitesApproved : Bool) : Bool :=
  if 2002 ≤ exerciseYear then r == .pocal
  else match r with
    | .previous => true
    | .pocal => prerequisitesApproved

/-- Source: DL 54-A/1999 [corpo] art. 10 n.º 2 (vigor 2000-12-07). The prerequisites must be approved before
1 January 2002. -/
def prerequisitesTimely (approved : Date) : Bool := decide (approved < (⟨2002, 1, 1⟩ : Date))

/-- Source: DL 54-A/1999 [corpo] art. 13 (vigor 1900-01-01). Entry into force 60 days after publication
(1999-02-22). -/
def eif54A : Date := Date.addDays ⟨1999, 2, 22⟩ 60

theorem eif54A_date : eif54A = ⟨1999, 4, 23⟩ := by decide +kernel

theorem pocal_mandatory_from_2002 (y : Nat) (p : Bool) (h : 2002 ≤ y) :
    regimeLawful y .previous p = false := by
  simp [regimeLawful, h]

/-! ## DL 218/1999 — SNS debt collection -/

/-- Source: DL 218/1999 [corpo] art. 2 (vigor 1900-01-01). Payment due within 30 days of the interpelação (made in any
form of CPA art. 70). -/
def paymentTimely (interpellationDay paidDay : Nat) : Bool := decide (paidDay ≤ interpellationDay + 30)

/-- The claim is prescribed once three years have run from the end of the service that gave rise to
it; the end passes from a Sunday or holiday.

Source: DL 218/1999 [corpo] art. 3 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def claimPrescribed (serviceEnd today : Date) : Bool :=
  decide (passaFim (addMonths serviceEnd 36) < today)

/-- Source: DL 218/1999 [corpo] art. 6 n.º 1 e 2 (vigor 1900-01-01). An SNS institution's civil claim in criminal
proceedings is timely if filed within 20 days of the notification of the accusation or, failing one, of the
pronúncia (`notifiedDay` is the notification of whichever exists). -/
def civilClaimTimely (accusationExists : Bool) (accusationNotified pronunciaNotified filed : Nat) : Bool :=
  let notifiedDay := if accusationExists then accusationNotified else pronunciaNotified
  decide (notifiedDay ≤ filed) && decide (filed ≤ notifiedDay + 20)

/-- Source: DL 218/1999 [corpo] art. 13 (vigor 1900-01-01). Art. 9 (insurer payment regardless of liability) applies
only to accidents occurring from 0 h of the diploma's entry-into-force day (`eif`, a parameter). -/
def art9Applies (accident eif : Date) : Bool := decide (eif ≤ accident)

theorem prescription_example : claimPrescribed ⟨2020, 2, 29⟩ ⟨2023, 2, 28⟩ = false ∧
    claimPrescribed ⟨2020, 2, 29⟩ ⟨2023, 3, 1⟩ = true := by decide +kernel

/-- The service ended on 9 March 2022: the three years end on Sunday, 9 March 2025. -/
example : [10, 11].map (fun d => claimPrescribed ⟨2022, 3, 9⟩ ⟨2025, 3, d⟩) = [false, true] := by
  decide +kernel

/-! ## DL 326/1999 — professional traineeships -/

/-- Qualification levels. -/
inductive QualLevel | V | IV | III | other
  deriving DecidableEq, Repr

/-- Source: DL 326/1999 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Eligible: aged 18 to 30, with a licenciatura or
bacharelato (levels V, IV) or a level-III qualification course, recently out of the education and training
systems and either seeking a first job or unemployed seeking a new one. -/
def traineeEligible (age : Nat) (q : QualLevel) (recentLeaver firstJobSeeker unemployedSeekingNew : Bool) : Bool :=
  decide (18 ≤ age) && decide (age ≤ 30) && q != .other &&
  recentLeaver && (firstJobSeeker || unemployedSeekingNew)

/-- Source: DL 326/1999 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Alternative reading: only first-job seekers must be
recent leavers. -/
def traineeEligibleAlt (age : Nat) (q : QualLevel) (recentLeaver firstJobSeeker unemployedSeekingNew : Bool) : Bool :=
  decide (18 ≤ age) && decide (age ≤ 30) && q != .other &&
  ((recentLeaver && firstJobSeeker) || unemployedSeekingNew)

/-- Source: DL 326/1999 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Priority for job seekers registered at the job
centre «há mais de três meses». -/
def traineePriority (registered today : Date) : Bool := decide (addMonths registered 3 < today)

theorem art4_readings_differ :
    traineeEligible 25 .V false false true = false ∧ traineeEligibleAlt 25 .V false false true = true := by decide

/-! ## DL 175/1999 — audiotext services advertising -/

/-- An advertisement for an audiotext service. -/
structure Ad where
  identifiesProvider : Bool
  showsConditionsContentPrice : Bool
  aimedAtMinors : Bool
  erotic : Bool
  outdoor : Bool
  press : Bool
  specialisedPublication : Bool
  hasImages : Bool
  mayAffectVulnerable : Bool
  tvOrRadio : Bool
  startMin : Nat            -- minutes after midnight
  endMin : Nat
  priceSameTypeAsPhone : Bool
  tv : Bool
  priceShownWholeTime : Bool
  markedCommercial : Bool
  looksPersonal : Bool

/-- Source: DL 175/1999 [corpo] art. 2 n.º 1 a 8 (vigor 2009-04-09). The advertisement is lawful: provider and
conditions identified (content, price); never aimed at minors; erotic services never on outdoor media, in the press
only in specialised publications or without images and texts that may affect vulnerable readers, on TV or radio only
between 0 h and 6 h; price in the same type and size as the phone number, and on TV during the whole message;
expressly marked as commercial and not posing as personal. -/
def adLawful (a : Ad) : Bool :=
  a.identifiesProvider && a.showsConditionsContentPrice && !a.aimedAtMinors &&
  (!a.erotic || (!a.outdoor &&
    (!a.press || a.specialisedPublication || (!a.hasImages && !a.mayAffectVulnerable)) &&
    (!a.tvOrRadio || (decide (a.startMin ≤ a.endMin) && decide (a.endMin ≤ 360))))) &&
  a.priceSameTypeAsPhone && (!a.tv || a.priceShownWholeTime) &&
  a.markedCommercial && !a.looksPersonal

/-- Who committed the contra-ordenação. -/
inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 175/1999 [corpo] art. 3 n.º 1 (vigor 2001-08-25). Coima frame in escudos: 500 000$00 to 2 000 000$00
(natural person), 1 500 000$00 to 10 000 000$00 (legal person). -/
def coimaFrame : Person → Nat × Nat
  | .singular => (500000, 2000000)
  | .colectiva => (1500000, 10000000)

/-- Source: DL 175/1999 [corpo] art. 3 n.º 1 a 3 (vigor 2001-08-25). A coima is lawful: a violation of art. 2,
intentional or negligent (negligence always punishable), by one of the listed agents (provider, advertiser,
professional, agency or other advertising entity, medium owner or concessionaire, any other participant), within
the frame. -/
def coimaLawful (p : Person) (violatedArt2 listedAgent : Bool) (amount : Nat) : Bool :=
  violatedArt2 && listedAgent && decide ((coimaFrame p).1 ≤ amount) && decide (amount ≤ (coimaFrame p).2)

/-- Source: DL 175/1999 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Proceeds: 60 % to the State, 40 % to the Instituto do
Consumidor (exact shares in hundredths of the currency unit). -/
def coimaSplit (amount : Nat) : Nat × Nat := (60 * amount, 40 * amount)

theorem coima_split_total (a : Nat) : (coimaSplit a).1 + (coimaSplit a).2 = 100 * a := by
  simp [coimaSplit]; omega

theorem coima_frames_overlap (x : Nat) (h1 : 1500000 ≤ x) (h2 : x ≤ 2000000) :
    coimaLawful .singular true true x = true ∧ coimaLawful .colectiva true true x = true := by
  simp [coimaLawful, coimaFrame]; omega

/-- Source: DL 175/1999 [corpo] art. 6 (vigor 1900-01-01). Entry into force 30 days after publication (1999-05-21). -/
def eif175 : Date := Date.addDays ⟨1999, 5, 21⟩ 30

theorem eif175_date : eif175 = ⟨1999, 6, 20⟩ := by decide +kernel

/-! ## DL 345/1999 — sports medical exams -/

/-- Inputs to an age-step overclassification decision. -/
structure Overclass where
  onOwnFicha : Bool            -- n.º 1, decision recorded on the proper form
  generalExamApt : Bool        -- n.º 4, general exam specifying the target step
  specialCase : Bool           -- n.º 5, «casos especiais»
  specificExamDone : Bool
  atIpdjCentre : Bool
  bySportsMedSpecialist : Bool
  protocolMet : Bool           -- anexo I protocol
  homologated : Bool           -- n.º 7, needed when not done at an IPDJ centre

/-- Source: DL 345/1999 [decreto] art. 8 n.º 1, 3, 4, 5 e 7 (vigor 2012-11-30). May an athlete of age step `ageStep`
compete in `targetStep` (steps numbered upwards)? Own step or below: decisions refer to the age step; one step up:
general exam declaring fitness for that step; further up: special case with a specific exam at an IPDJ centre or by a
recognised sports-medicine specialist following the protocol, homologated if done outside the IPDJ. Any decision is
ineffective unless on the proper form. -/
def mayCompete (ageStep targetStep : Nat) (o : Overclass) : Bool :=
  o.onOwnFicha &&
  (if targetStep ≤ ageStep then true
   else if targetStep = ageStep + 1 then o.generalExamApt
   else o.specialCase && o.specificExamDone && (o.atIpdjCentre || o.bySportsMedSpecialist) && o.protocolMet &&
     (o.atIpdjCentre || o.homologated))

/-- Source: DL 345/1999 [decreto] art. 8 n.º 7 e 8 (vigor 2012-11-30). Outside an IPDJ centre, the dossier must reach
the IPDJ director within 5 working days of the exam; the director may, within 10 working days (of receipt), ask for a
new specific exam. `wd` is the working-day predicate on day numbers. -/
def dossierTimely (wd : Nat → Bool) (examDay sentDay : Nat) : Bool :=
  decide (sentDay ≤ Law.Prazos.addC wd examDay 5)

/-- Source: DL 345/1999 [decreto] art. 8 n.º 8 (vigor 2012-11-30). Request for a new exam, on «dúvidas fundamentadas»,
within 10 working days. -/
def newExamRequestLawful (wd : Nat → Bool) (receivedDay requestDay : Nat) (groundedDoubts : Bool) : Bool :=
  groundedDoubts && decide (requestDay ≤ Law.Prazos.addC wd receivedDay 10)

theorem two_steps_need_specific (a : Nat) (o : Overclass) (h : mayCompete a (a + 2) o = true) :
    o.specificExamDone = true ∧ o.protocolMet = true := by
  simp [mayCompete] at h
  rcases h.2 with h2 | h2
  · omega
  · exact ⟨h2.1.1.1.2, h2.1.2⟩

/-- Source: DL 345/1999 [decreto] art. 9 n.º 1 e 2 (vigor 1900-01-01). The appeal is admissible if filed within 8
working days of the decision, with allegations and conclusions, the appellant's doctor named, and the 50 000$00
deposit made on filing (amounts in escudos). -/
def appealAdmissible (wd : Nat → Bool) (decisionDay filedDay : Nat) (allegations doctorNamed : Bool)
    (deposit : Nat) : Bool :=
  decide (filedDay ≤ Law.Prazos.addC wd decisionDay 8) && allegations && doctorNamed && decide (50000 ≤ deposit)

/-- The board (three doctors: one named by the president, the examining doctor, the appellant's
doctor) meets within 15 working days (of the appeal), with notice by registered letter at least 5
working days before, counted back from the meeting.

Source: DL 345/1999 [decreto] art. 9 n.º 3 e 4 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def boardTimely (wd : Nat → Bool) (appealDay noticeDay meetingDay members : Nat) : Bool :=
  members == 3 && decide (meetingDay ≤ Law.Prazos.addC wd appealDay 15) &&
  decide (Law.Prazos.addC wd (noticeDay - 1) 5 < meetingDay)

/-- Appeal on Tuesday 10 March 2026 and meeting on Friday the 20th: a notice on Sunday the 15th is
too late and one on Friday the 13th is in time. -/
example :
    let noticed := fun day : Date =>
      boardTimely Law.Prazos.pt.biz (Date.toDays ⟨2026, 3, 10⟩) day.toDays
        (Date.toDays ⟨2026, 3, 20⟩) 3
    noticed ⟨2026, 3, 15⟩ = false ∧ noticed ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Who bears the board's costs. -/
inductive Payer | appellant | ind
  deriving DecidableEq, Repr

/-- Source: DL 345/1999 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Costs borne by the appellant if the board confirms
the decision, otherwise by the IND. -/
def boardCostsPayer (confirmed : Bool) : Payer := if confirmed then .appellant else .ind

/-- Source: DL 345/1999 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Entry into force the day after publication
(1999-08-27). -/
def eif345 : Date := Date.addDays ⟨1999, 8, 27⟩ 1

/-- Source: DL 345/1999 [decreto] art. 12 n.º 1 (vigor 1900-01-01). The medical-training requirements of art. 1 n.º 4,
art. 6 n.º 2 and art. 11 n.º 1 apply only six months after entry into force. -/
def trainingRulesApply (today : Date) : Bool := decide (addMonths eif345 6 ≤ today)

theorem training_rules_from : addMonths eif345 6 = ⟨2000, 2, 28⟩ := by decide +kernel

/-! ## DL 290-A/2001 — investigation and inspection career: availability -/

/-- Source: DL 290-A/2001 [anexo] art. 70 n.º 1 a) e 2 (vigor 1900-01-01). Mandatory passage at 60, unless the
official is serving a management commission (he may finish it) or has expressly renounced (then the general
retirement regime applies). -/
def mandatoryAvailability (age : Nat) (inManagementCommission renounced : Bool) : Bool :=
  decide (60 ≤ age) && !inManagementCommission && !renounced

/-- Source: DL 290-A/2001 [anexo] art. 70 n.º 1 b) (vigor 1900-01-01). On request, by ministerial despacho after
hearing the director-general, once 55 years of age or 36 years of service are completed. -/
def voluntaryAvailability (age serviceYears : Nat) (requested ministerGrants : Bool) : Bool :=
  requested && ministerGrants && (decide (55 ≤ age) || decide (36 ≤ serviceYears))

/-- Source: DL 290-A/2001 [anexo] art. 70 n.º 3 (vigor 1900-01-01). Availability pay, as an exact numerator over
36 × 12: remuneration × min(months of service for retirement, 36 × 12), i.e. 1/36 per year, at most 36 years. -/
def availabilityPay (remuneration : Cents) (months : Nat) : Int := remuneration * (min months 432 : Nat)

def availabilityPayDen : Int := 432

/-- Source: DL 290-A/2001 [anexo] art. 70 n.º 3 (vigor 1900-01-01). Literal alternative: the number of months capped at
36 (numerator over 432). -/
def availabilityPayMonthsCap (remuneration : Cents) (months : Nat) : Int := remuneration * (min months 36 : Nat)

theorem availability_pay_le_full (r : Cents) (hr : 0 ≤ r) (m : Nat) :
    availabilityPay r m ≤ r * availabilityPayDen := by
  unfold availabilityPay availabilityPayDen
  have : ((min m 432 : Nat) : Int) ≤ 432 := by omega
  exact Int.mul_le_mul_of_nonneg_left this hr

theorem art70_readings_differ :
    availabilityPay 100000 432 = 100000 * 432 ∧ availabilityPayMonthsCap 100000 432 = 100000 * 36 := by decide

/-! ## DL 254/2003 — crimes on board civil aircraft -/

/-- Source: DL 254/2003 [corpo] art. 4 n.º 2 (vigor 1900-01-01). A limit aggravated by one third, capped, in thirds of
the unit: min(4 × limit, 3 × cap). Prison in months (cap 25 years = 300), fine in days (cap 900). -/
def aggravatedThirds (limit cap : Nat) : Nat := min (4 * limit) (3 * cap)

/-- Penalty kind. -/
inductive Penalty | prison | fine
  deriving DecidableEq, Repr

/-- Source: DL 254/2003 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Cap per penalty kind: 300 months of prison, 900 days of
fine. -/
def capOf : Penalty → Nat
  | .prison => 300
  | .fine => 900

/-- Source: DL 254/2003 [corpo] art. 4 n.º 1 e 2 (vigor 1900-01-01). Frame (in thirds) for a listed crime (life,
physical integrity, personal liberty, sexual freedom, honour, property) on board a commercial flight: the crime's own
frame, aggravated by one third in both limits when it endangers the aircraft. -/
def onboardFrameThirds (k : Penalty) (minL maxL : Nat) (listedCrime endangersAircraft : Bool) : Option (Nat × Nat) :=
  if !listedCrime then none
  else if endangersAircraft then some (aggravatedThirds minL (capOf k), aggravatedThirds maxL (capOf k))
  else some (3 * minL, 3 * maxL)

/-- Source: DL 254/2003 [corpo] art. 4 n.º 3 e 4 (vigor 1900-01-01). Maximum penalties, (prison months, fine days):
disobeying a lawful safety order of the commander or crew: 2 years or 240 days; spreading false flight information
causing alarm: 1 year or 120 days. -/
def onboardOffenceMax (disobedience : Bool) : Nat × Nat := if disobedience then (24, 240) else (12, 120)

theorem cap_absorbs_aggravation (m : Nat) (h : 225 ≤ m) : aggravatedThirds m 300 = 900 := by
  unfold aggravatedThirds; omega

theorem aggravation_keeps_order (a b c : Nat) (h : a ≤ b) : aggravatedThirds a c ≤ aggravatedThirds b c := by
  unfold aggravatedThirds; omega

/-- Source: DL 254/2003 [corpo] art. 9 (vigor 1900-01-01). Entry into force 30 days after publication (2003-10-18). -/
def eif254 : Date := Date.addDays ⟨2003, 10, 18⟩ 30

theorem eif254_date : eif254 = ⟨2003, 11, 17⟩ := by decide +kernel

/-! ## DL 139/2004 — flight duty periods (minutes) -/

/-- Source: DL 139/2004 [decreto] art. 10 n.º 1, 5 e 6 (vigor 1900-01-01). Reinforced-crew FDP limit: the quadro n.º 3
value `q3` with up to three landings, `q3` − 2 h with four, none (not allowed) with more. -/
def reinforcedLimit (q3 landings : Nat) : Option Nat :=
  if landings ≤ 3 then some q3 else if landings = 4 then some (q3 - 120) else none

/-- Source: DL 139/2004 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Per crew member and week, the sum over reinforced
FDPs of (planned − quadro n.º 1 limit) may not exceed eight hours (pairs `(planned, q1)`), without prejudice to the
quadro n.º 5 limits (`q5ok`). -/
def weeklyExcessOK (fdps : List (Nat × Nat)) (q5ok : Bool) : Bool :=
  q5ok && decide ((fdps.map (fun p => p.1 - p.2)).foldr (· + ·) 0 ≤ 480)

/-- Source: DL 139/2004 [decreto] art. 10 n.º 1 a 6 (vigor 1900-01-01). A reinforced-crew FDP complies: within the
limit for its landings, with the art. 17 rest facilities on board, controls time and rest shared equitably, and the
weekly excess rule met. -/
def reinforcedOK (q3 landings fdp : Nat) (restFacilities equitable weeklyOK : Bool) : Bool :=
  restFacilities && equitable && weeklyOK &&
  match reinforcedLimit q3 landings with
  | some l => decide (fdp ≤ l)
  | none => false

theorem five_landings_never (q3 l f : Nat) (r e w : Bool) (h : 5 ≤ l) : reinforcedOK q3 l f r e w = false := by
  simp [reinforcedOK, reinforcedLimit]
  intro _ _ _
  have h1 : ¬ l ≤ 3 := by omega
  have h2 : ¬ l = 4 := by omega
  simp [h1, h2]

/-- Source: DL 139/2004 [decreto] art. 11 n.º 1 e 2 (vigor 1900-01-01). The quadro n.º 4 increase `inc` applies to the
quadro n.º 1 limit `q1` only if the sector(s) before the interval and the sector after each stay within 10 h, the
whole split FDP within 20 h, and the art. 14 n.º 1 extension is not also used. -/
def splitLimit (q1 inc beforeMin afterMin totalMin : Nat) (art14Extension : Bool) : Nat :=
  if beforeMin ≤ 600 && afterMin ≤ 600 && totalMin ≤ 1200 && !art14Extension then q1 + inc else q1

/-- Source: DL 139/2004 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Interval time counted for cumulative limits, in
half-minutes: an interval up to 8 h counts in full, a longer one at 50 % (whole interval). -/
def intervalCountedX2 (interval : Nat) : Nat := if interval ≤ 480 then 2 * interval else interval

/-- Source: DL 139/2004 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Marginal reading, in half-minutes: the first 8 h
at 100 %, the excess at 50 %. -/
def intervalCountedX2Marginal (interval : Nat) : Nat :=
  if interval ≤ 480 then 2 * interval else 960 + (interval - 480)

theorem interval_cliff : intervalCountedX2 480 = 960 ∧ intervalCountedX2 481 = 481 ∧
    intervalCountedX2Marginal 481 = 961 := by decide

/-- Inputs for the operational conditions of a split FDP. -/
structure SplitDuty where
  plannedLandingsAfter : Nat
  sectors : Nat
  timeZoneDiff : Nat
  intervalMin : Nat
  restNonPublicComfortable : Bool  -- n.º 7
  restOnAircraft : Bool
  passengersOnBoard : Bool
  adequateAccommodation : Bool     -- n.º 9
  includesWocl : Bool
  planned : Bool
  woclSplitsInLast7Days : Nat      -- including this one
  localNightRestSincePrevious : Bool

/-- Source: DL 139/2004 [decreto] art. 11 n.º 4 a 10 (vigor 1900-01-01). For a crew member on duty: one planned landing
after the interval, at most two sectors, at most two time zones between start and interval point; interval < 6 h:
rest in a non-public, comfortable place (on the aircraft only without passengers), ≥ 6 h: adequate accommodation;
splits touching the WOCL only by planning, at most two in seven consecutive days, with a rest including a local night
between them. -/
def splitDutyOK (s : SplitDuty) : Bool :=
  decide (s.plannedLandingsAfter ≤ 1) && decide (s.sectors ≤ 2) && decide (s.timeZoneDiff ≤ 2) &&
  (if s.intervalMin < 360 then s.restNonPublicComfortable && (!s.restOnAircraft || !s.passengersOnBoard)
   else s.adequateAccommodation) &&
  (!s.includesWocl || (s.planned && decide (s.woclSplitsInLast7Days ≤ 2) && s.localNightRestSincePrevious))

/-- Source: DL 139/2004 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Standby lasts at most twelve consecutive hours. -/
def standbyOK (standbyMin : Nat) : Bool := decide (standbyMin ≤ 720)

/-- Source: DL 139/2004 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Start of the FDP: from the notification when the
flight falls in the WOCL and notice-to-report is ≤ 2 h; otherwise the ordinary start `ordinaryStart` (not set here). -/
def fdpStart (inWocl : Bool) (notifiedAt reportAt ordinaryStart : Nat) : Nat :=
  if inWocl && reportAt - notifiedAt ≤ 120 then notifiedAt else ordinaryStart

/-- Source: DL 139/2004 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Standby counted at 25 % as FDP, only for the
weekly, monthly, quarterly and annual limits, in quarter-minutes (exact). -/
def standbyCountedX4 (standbyMin : Nat) : Nat := standbyMin

theorem standby_max_counts_3h : standbyCountedX4 720 = 4 * 180 := by decide

end Law.Acts.Varios.P1980
