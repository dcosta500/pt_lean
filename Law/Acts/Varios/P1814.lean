import Law.Common

/-!
# Varios batch 1814: Lei 53/2007, DL 198/90, DL 411/98, DL 16/99, DL 180/2009, Lei 12-A/2010,
# Portaria 320-A/2011, DL 139/2012

## Validity
DL 55/2018 art. 37 a) revoked DL 139/2012 in stages (art. 38 n.º 1), by year of schooling: from
2018/2019 for the 1st, 5th, 7th and 10th; 2019/2020 for the 2nd, 6th, 8th and 11th; 2020/2021 for
the 3rd, 9th and 12th; 2021/2022 for the 4th. In the schools under Despacho 5908/2017, each stage
after the first came one year earlier (n.º 2). Art. 36 keeps the rules on adult education and
training courses and on ensino recorrente. For art. 4 of DL 139/2012 this module formalizes the
text before the revocation.

## Articles formalized
* Lei 53/2007 art. 59 (PSP intermediate 2nd-grade directors: three-year commission, intendentes or funcionários,
  only intendentes for technical-police services, renewal per art. 56 n.º 2-4), art. 68 (entry into force: 30 days,
  art. 65 the day after publication).
* DL 198/90 art. 6: VAT exemption of sales to exporters, 30-day certificate deadline, contents and customs visa,
  liquidation on failure, purchaser's diversion only with VAT invoice, seller may demand the VAT and must restitute it.
* DL 411/98 art. 2 (police / judicial authority, early neonatal period of 168 hours, cemetery administrator), art. 8
  (24 h / 6 h minimum periods, maximum burial periods, 30-day burial of unclaimed bodies, health-authority override,
  fetuses excluded), art. 9 (prior death record, police death bulletin, 48 h remittance, foetal deaths >= 22 weeks),
  art. 21 (three-year closure, successive two-year periods), art. 25 (coima frames), art. 29 (distribution of the
  fines), art. 33 (entry into force 60 days after publication).
* DL 16/99 art. 13 (corridor, stair and door widths), 18 (emergency generator, >= 20 % of sockets), 19 (lifts),
  38 (dining room, 2 m² per user for 50 % of users), 54 (offices >= 10 m², 2 m² per user in activities, toilets),
  66 (entry into force 30 days after publication).
* DL 180/2009 art. 11 (registration within 30 days), 19 (two / seven years), 24 (30-day notice, three-yearly
  report), 26 (60 days for the metadata manager; the three-year report cycle starts 2010-05-15).
* Lei 12-A/2010 art. 8: 85 % of the regulators' 2009 accumulated balances become 2010 State revenue.
* Portaria 320-A/2011 art. 39 (at least one tax office per municipality, section caps 4 / 6 / 3, deputies capped
  by sections), art. 44 (revision one year after entry into force).
* DL 139/2012 art. 4: school year 1 September - 31 August, school term at least 180 effective days.

## Modelling choices and readings
* «No prazo de N dias» / «N dias após a publicação» is `Date.addDays pub N`. Year additions keep the day of month.
* DL 411/98 art. 8 times are whole hours. n.º 1 and n.º 2 are separate minima: n.º 1 covers burial, cremation and
  zinc coffin (24 h after death), n.º 2 the cold room (6 h after signs of certain death). n.º 5 lifts only n.º 1.
  n.º 3 periods are read as maxima counted from the trigger each sub-paragraph names.
* DL 411/98 art. 25: frames in cents, by agent type. Negligence and attempt (n.º 4) are punishable; the article does
  not reduce the frame for them, so none is modelled.
* DL 411/98 art. 29 n.º 1 b): the 20 % is split among freguesias pro rata to the number of cemeteries each administers
  (integer division in 10⁻⁵ cent units; the text does not say how to round).
* DL 16/99 lengths in cm, areas in dm² (1 m² = 100 dm²). Art. 38 «no mínimo, 50 % dos utentes» rounds the number of
  users up for an odd total. Art. 18 c) «no mínimo 20 % das tomadas» is a share of the sockets outside the nursing
  and treatment rooms.
* DL 198/90 art. 6 n.º 4: the CIVA art. 35 n.º 1 period (not in the batch) is a parameter in days.
* Entry-into-force dates not in the batch (DL 180/2009, Portaria 320-A/2011) and the approval date of the
  implementing provisions (DL 180/2009 art. 19) are parameters. Publication dates are from the DB headers.
* Judgment facts («perigo para a saúde pública», «sempre que se mostre justificável», «predominantemente
  técnico-policiais», «se os vários tipos de abastecimentos o justificarem») are `Bool` inputs.

## Findings
* `cold_room_lawful_but_fined` (depends on the reading): DL 411/98 art. 25 n.º 1 e) punishes
  «colocação em câmara frigorífica de cadáver antes de decorridas vinte e quatro horas sobre o
  óbito», while art. 8 n.º 2 only forbids the cold room «antes de decorridas seis horas após a
  constatação de sinais de certeza de morte» (and n.º 1, the 24 h rule, lists burial, cremation and
  zinc coffin but not the cold room). If e) is a self-standing offence (it cites no article) and
  art. 8 n.º 2 permits what it does not forbid, conduct lawful under art. 8 (cold room between 6 h
  after signs of death and 24 h after death) is a coima of 500-7000 / 1000-15000 EUR. The defect
  disappears if e) only punishes a breach of the periods of art. 8, or if the two minima add up, so
  that the six hours only matter when the death is ascertained late. `offenceN1e` encodes the first
  reading; no definition encodes the others.

## Notes (not findings)
* DL 411/98 art. 25 n.º 1 f) punishes burial or cremation «fora dos prazos previstos no n.º 2 do artigo 8.º», but
  art. 8 n.º 2 is the six-hour cold-room minimum and sets no burial period; the maximum periods are in n.º 3, whose
  breach n.º 2 c) already fines (200-2500 / 400-5000 EUR). Read literally f) never applies (`f_literal_never_applies`)
  and late burial falls under n.º 2 c) (`late_burial_lower_frame`); harmless except that the corrected reading would
  give two frames. A consequence of the same numbering: no paragraph of art. 25 cites art. 8 n.º 4 (no cremation of
  an unclaimed body), so its breach has no coima of its own (`n4_breach_unfined`).
* DL 411/98 art. 25 n.º 1 e) has no exception for the written health-authority order of art. 8 n.º 5; such an order
  is a justification, so not modelled as a conflict.
* DL 411/98 art. 25 n.º 1 p) repeats art. 21 n.º 1. Art. 29 shares add to 100 % in both cases (`art29_n1_total`,
  `art29_n2_total`).
* Lei 53/2007 art. 59 n.º 3 applies art. 58 n.º 3 (portaria fixing services with «policiais» attributions) to a rule
  phrased with «técnico-policiais», same slip as art. 58. Art. 59 n.º 1 does not say «renovável», but n.º 3 applies
  art. 56 n.º 2-4 on renewal.
* Lei 12-A/2010 art. 8 concerns the 2009 balances and 2010 revenue only: spent rule.

## Left out
DL 411/98 art. 2 b), d)-k), n) (descriptive definitions); art. 9 n.º 3, 5-7 (forms, remissions to the CRC, archive);
DL 16/99 art. 13 n.º 1, art. 19 n.º 2-3 equipment, art. 38 n.º 2 finishes; DL 180/2009 art. 19 n.º 3-4, art. 24 n.º 1
contents; Portaria 320-A/2011 art. 39 n.º 1, 3-4, 10-13 (competences, who creates units). No article is triaged.
-/

namespace Law.Acts.Varios.P1814

open Law

/-- Same day `k` years later (no 29 February normalisation). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Lei 53/2007 -/

inductive Candidate | intendente | funcionario | other
  deriving DecidableEq, Repr

/-- Source: Lei 53/2007 [corpo] art. 59 n.º 1-2 (vigor 1900-01-01). Intermediate 2nd-grade directors are chosen
among intendentes or funcionários; for services with exclusively or predominantly technical-police attributions only
among intendentes. -/
def intermediate2Eligible (c : Candidate) (technicalPolice : Bool) : Bool :=
  match c with
  | .intendente => true
  | .funcionario => !technicalPolice
  | .other => false

/-- Source: Lei 53/2007 [corpo] art. 59 n.º 1 (vigor 1900-01-01). The commission lasts three years. -/
def intermediate2CommissionEnd (start : Date) : Date := addYears start 3

/-- Facts at the end of a commission (day numbers). -/
structure RenewalFacts where
  endDay : Nat
  entityInformedDay : Option Nat     -- competent entity informed of the coming end
  holderCommunicatedDay : Option Nat -- renewal communicated to the holder

/-- Source: Lei 53/2007 [corpo] art. 56 n.º 2-3 (vigor 1900-01-01). Renewal requires the entity to be informed at
least 90 days before the end and the renewal to be communicated to the holder at least 30 days before; otherwise the
commission ceases automatically at the end of the period. -/
def renewedArt56 (f : RenewalFacts) : Bool :=
  (match f.entityInformedDay with
   | some d => decide (d + 90 ≤ f.endDay)
   | none => false) &&
  (match f.holderCommunicatedDay with
   | some d => decide (d + 30 ≤ f.endDay)
   | none => false)

/-- Source: Lei 53/2007 [corpo] art. 59 n.º 3 (vigor 1900-01-01). Art. 56 n.º 2-4 applies to 2nd-grade directors;
a commission may also be ended at any time (art. 56 n.º 4). -/
def intermediate2Continues (f : RenewalFacts) (endedByDispatch : Bool) : Bool :=
  renewedArt56 f && !endedByDispatch

/-- Funcionários are excluded exactly from technical-police services. -/
theorem funcionario_excluded_iff (tp : Bool) :
    intermediate2Eligible .funcionario tp = false ↔ tp = true := by
  cases tp <;> decide

/-- Publication of Lei 53/2007 (DR n.º 168/2007, 2007-08-31). -/
def pub53 : Date := ⟨2007, 8, 31⟩

/-- Source: Lei 53/2007 [corpo] art. 68 (vigor 1900-01-01). The law enters into force within 30 days. -/
def eiv53 : Date := pub53.addDays 30

/-- Source: Lei 53/2007 [corpo] art. 68 (vigor 1900-01-01). Art. 65 enters into force the day after publication. -/
def eiv53art (art : Nat) : Date := if art = 65 then pub53.addDays 1 else eiv53

theorem eiv53_dates : eiv53 = ⟨2007, 9, 30⟩ ∧ eiv53art 65 = ⟨2007, 9, 1⟩ := by decide +kernel

/-! ## DL 198/90 art. 6 -/

/-- How the goods reached export without being delivered to the exporter (n.º 1 a)-d)). -/
inductive ExportRoute | portOrAirport | loadedUnderCustoms | exportWarehouse | groupage
  deriving DecidableEq, Repr

structure ExportSale where
  route : Option ExportRoute
  exportedSameState : Bool
  deliveryDay : Nat
  /-- day the seller holds the certificate (if ever) -/
  certificateDay : Option Nat
  /-- the certificate has all items a)-g) of n.º 2 -/
  certificateComplete : Bool
  /-- visa of the customs office of exit (n.º 3) -/
  customsVisa : Bool

/-- Source: DL 198/1990 [corpo] art. 6 n.º 1 (vigor 2015-01-01). VAT exemption with deduction right for sales to
national exporters of goods exported in the same state by one of the four routes. -/
def exempt6 (s : ExportSale) : Bool := s.route.isSome && s.exportedSameState

/-- Source: DL 198/1990 [corpo] art. 6 n.º 2-3 (vigor 2015-01-01). Within 30 days of delivery the seller must hold
a complete certificate visaed by the customs office of exit. -/
def certificateOnTime (s : ExportSale) : Bool :=
  match s.certificateDay with
  | some d => decide (d ≤ s.deliveryDay + 30) && s.certificateComplete && s.customsVisa
  | none => false

/-- Source: DL 198/1990 [corpo] art. 6 n.º 4 (vigor 2015-01-01). Without the certificate at the end of the 30 days the
seller must liquidate VAT, charging it to the exporter by invoice. -/
def mustLiquidate (s : ExportSale) : Bool := exempt6 s && !certificateOnTime s

/-- Source: DL 198/1990 [corpo] art. 6 n.º 4 (vigor 2015-01-01). Last day of liquidation: the CIVA art. 35 n.º 1
period (parameter, days) counted after the 30-day window. -/
def liquidationDeadline (s : ExportSale) (civa35Days : Nat) : Nat := s.deliveryDay + 30 + civa35Days

/-- Source: DL 198/1990 [corpo] art. 6 n.º 5 (vigor 2015-01-01). Within the 30 days the purchaser may divert the goods
from export only once holding the supplier's invoice with the VAT. -/
def diversionAllowed (s : ExportSale) (day : Nat) (holdsVatInvoice : Bool) : Bool :=
  if day ≤ s.deliveryDay + 30 then holdsVatInvoice else true

/-- Source: DL 198/1990 [corpo] art. 6 n.º 6 (vigor 2015-01-01). The seller may demand the VAT amount; it must be
restituted once the export certificate is delivered. Returns the amount the seller may keep. -/
def vatHeldBySeller (demanded : Cents) (certificateDelivered : Bool) : Cents :=
  if certificateDelivered then 0 else demanded

theorem on_time_no_liquidation (s : ExportSale) (h : certificateOnTime s = true) :
    mustLiquidate s = false := by
  simp [mustLiquidate, h]

/-- A certificate obtained on day 31 is late even if complete and visaed. -/
theorem day31_late (s : ExportSale) (h : s.certificateDay = some (s.deliveryDay + 31)) :
    certificateOnTime s = false := by
  simp [certificateOnTime, h]

/-! ## DL 411/98 -/

/-- Source: DL 411/1998 [decreto] art. 2 a) (vigor 2010-12-13). Police authorities: GNR, PSP, Polícia Marítima. -/
inductive PoliceAuthority | gnr | psp | policiaMaritima
  deriving DecidableEq, Repr

/-- Source: DL 411/1998 [decreto] art. 2 l) (vigor 2010-12-13). Early neonatal period: the first 168 hours of life. -/
def earlyNeonatal (hoursOfLife : Nat) : Bool := decide (hoursOfLife < 168)

inductive CemeteryOwner | municipio | freguesia | concessionaire
  deriving DecidableEq, Repr

/-- Source: DL 411/1998 [decreto] art. 2 m) (vigor 2010-12-13). Entity administering a cemetery: the câmara municipal
or junta de freguesia according to ownership, or the public-service concessionaire. -/
def cemeteryAdministrator : CemeteryOwner → String
  | .municipio => "câmara municipal"
  | .freguesia => "junta de freguesia"
  | .concessionaire => "concessionário"

/-- Acts subject to minimum periods. -/
inductive BodyAct | inumar | cremar | caixaoZinco | camaraFrigorifica
  deriving DecidableEq, Repr

structure Body where
  hoursSinceDeath : Nat
  hoursSinceCertainSigns : Nat
  fetus : Bool
  medicoLegalAutopsy : Bool
  publicHealthDanger : Bool
  writtenHealthOrder : Bool

/-- Source: DL 411/1998 [decreto] art. 8 n.º 1, 2, 5, 6 (vigor 2000-07-18). Whether the act may be performed now:
burial, cremation, zinc coffin only after 24 h from death (unless, without a medico-legal autopsy and with danger to
public health, the health authority orders it in writing); cold room only 6 h after signs of certain death; none of
this applies to fetuses. -/
def art8Allows (b : Body) : BodyAct → Bool
  | .camaraFrigorifica => b.fetus || decide (6 ≤ b.hoursSinceCertainSigns)
  | _ => b.fetus || decide (24 ≤ b.hoursSinceDeath) ||
      (!b.medicoLegalAutopsy && b.publicHealthDanger && b.writtenHealthOrder)

/-- The cases of art. 8 n.º 3. -/
inductive BurialCase
  | deliveredImmediately   -- a) delivered right after death to an art. 3 person
  | fromAbroad             -- b) brought from abroad
  | afterAutopsy           -- c) medico-legal or clinical autopsy
  | art5Delivered          -- d) art. 5 n.º 1 case, later delivered to an art. 3 person
  deriving DecidableEq, Repr

/-- Source: DL 411/1998 [decreto] art. 8 n.º 3 (vigor 2000-07-18). Maximum hours for burial or cremation, counted from
the trigger of each case (death verification, entry into Portugal, end of autopsy, delivery). -/
def maxBurialHours : BurialCase → Nat
  | .deliveredImmediately => 72
  | .fromAbroad => 72
  | .afterAutopsy => 48
  | .art5Delivered => 24

/-- Source: DL 411/1998 [decreto] art. 8 n.º 3, 6 (vigor 2000-07-18). Burial or cremation is late. -/
def burialLate (c : BurialCase) (fetus : Bool) (hoursSinceTrigger : Nat) : Bool :=
  !fetus && decide (maxBurialHours c < hoursSinceTrigger)

/-- Source: DL 411/1998 [decreto] art. 8 n.º 4 (vigor 2000-07-18). An art. 5 n.º 1 body not delivered to an art. 3
person may not be cremated; it is buried once 30 days have passed since death verification. -/
def unclaimedAllowed (act : BodyAct) (daysSinceVerification : Nat) : Bool :=
  match act with
  | .cremar => false
  | .inumar => decide (30 ≤ daysSinceVerification)
  | _ => true

/-- Source: DL 411/1998 [decreto] art. 9 n.º 1, 2 (vigor 2010-12-13). Burial, cremation, zinc coffin or cold room only
after the death record (assento / auto) or, outside registry hours, the police death bulletin. -/
def art9Allows (recordDrawn bulletinIssued : Bool) : Bool := recordDrawn || bulletinIssued

/-- Source: DL 411/1998 [decreto] art. 9 n.º 2 (vigor 2010-12-13). The police issue the bulletin outside the registry's
working hours (including weekends and holidays). -/
def policeIssuesBulletin (registryOpen : Bool) : Bool := !registryOpen

/-- Source: DL 411/1998 [decreto] art. 9 n.º 4 (vigor 2010-12-13). The police send the bulletin copy to the registry
within 48 hours. -/
def bulletinRemittedOnTime (hoursAfterIssue : Nat) : Bool := decide (hoursAfterIssue ≤ 48)

/-- Source: DL 411/1998 [decreto] art. 9 n.º 8 (vigor 2010-12-13). The article applies to foetal deaths of 22 complete
weeks of gestation or more. -/
def art9AppliesToFoetalDeath (completeWeeks : Nat) : Bool := decide (22 ≤ completeWeeks)

/-- Source: DL 411/1998 [decreto] art. 21 n.º 1 (vigor 1900-01-01). A grave may be opened only three years after the
burial, unless by judicial warrant. -/
def mayOpenGrave (yearsSinceBurial : Nat) (judicialWarrant : Bool) : Bool :=
  judicialWarrant || decide (3 ≤ yearsSinceBurial)

/-- Source: DL 411/1998 [decreto] art. 21 n.º 2 (vigor 1900-01-01). If decomposition is not complete at opening, the
body is re-covered for successive two-year periods: the k-th re-opening (k = 0 the first) is at year 3 + 2k. -/
def regularOpeningYear (k : Nat) : Nat := 3 + 2 * k

theorem regular_openings_allowed (k : Nat) : mayOpenGrave (regularOpeningYear k) false = true := by
  simp [mayOpenGrave, regularOpeningYear]

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

inductive Agent | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 411/1998 [decreto] art. 25 n.º 1 (vigor 2010-12-13). EUR 500-7000 (singular), EUR 1000-15000
(colectiva). -/
def frameN1 : Agent → Frame
  | .singular => ⟨50000, 700000⟩
  | .colectiva => ⟨100000, 1500000⟩

/-- Source: DL 411/1998 [decreto] art. 25 n.º 2 (vigor 2010-12-13). EUR 200-2500 (singular), EUR 400-5000
(colectiva). -/
def frameN2 : Agent → Frame
  | .singular => ⟨20000, 250000⟩
  | .colectiva => ⟨40000, 500000⟩

/-- Source: DL 411/1998 [decreto] art. 25 n.º 1 e) (vigor 2010-12-13). Burial, cremation, zinc coffin or cold room
before 24 hours from death (no reference to art. 8). -/
def offenceN1e (b : Body) (_act : BodyAct) : Bool := decide (b.hoursSinceDeath < 24)

/-- Source: DL 411/1998 [decreto] art. 8 n.º 2 (vigor 2000-07-18) as cited by art. 25 n.º 1 f) (vigor 2010-12-13).
Burial/cremation periods laid down in a given paragraph of art. 8: only n.º 3 sets any. -/
def art8BurialPeriodIn (paragraph : Nat) (c : BurialCase) : Option Nat :=
  if paragraph = 3 then some (maxBurialHours c) else none

/-- Source: DL 411/1998 [decreto] art. 25 n.º 1 f) (vigor 2010-12-13). Burial or cremation outside «os prazos
previstos no n.º 2 do artigo 8.º», with the cited paragraph as a parameter (2 literally, 3 corrected). -/
def offenceN1f (cited : Nat) (c : BurialCase) (hoursSinceTrigger : Nat) : Bool :=
  match art8BurialPeriodIn cited c with
  | some h => decide (h < hoursSinceTrigger)
  | none => false

/-- Source: DL 411/1998 [decreto] art. 25 n.º 2 c) (vigor 2010-12-13). Breach of art. 8 n.º 3 (maximum periods). -/
def offenceN2c (c : BurialCase) (hoursSinceTrigger : Nat) : Bool :=
  burialLate c false hoursSinceTrigger

/-- Source: DL 411/1998 [decreto] art. 25 n.º 1 l), r), n.º 2 d) (vigor 2010-12-13). Zinc sheet thinner than 0,4 mm
(thickness in hundredths of a mm). -/
def zincTooThin (hundredthsMm : Nat) : Bool := decide (hundredthsMm < 40)

/-- Source: DL 411/1998 [decreto] art. 25 n.º 1 p) (vigor 2010-12-13). Opening a grave before three years without a
judicial warrant. -/
def offenceN1p (yearsSinceBurial : Nat) (warrant : Bool) : Bool := !mayOpenGrave yearsSinceBurial warrant

/-- Source: DL 411/1998 [decreto] art. 25 n.º 2 e) (vigor 2010-12-13). Breach of a cemetery regulation is fined under
n.º 2 only if no graver sanction of the article applies. -/
def regulationFrame (a : Agent) (graverApplies : Bool) : Option Frame :=
  if graverApplies then none else some (frameN2 a)

/-- Source: DL 411/1998 [decreto] art. 25 n.º 4 (vigor 2010-12-13). Negligence and attempt are punishable. -/
def punishable (intent negligence attempt : Bool) : Bool := intent || negligence || attempt

/-- **Finding (depends on the reading).** If art. 25 n.º 1 e) is a self-standing offence, a body
placed in a cold room 10 h after death and 8 h after signs of certain death is lawful under art. 8
n.º 2 (and art. 8 n.º 1 does not cover the cold room), yet it is an offence. If e) only punishes a
breach of art. 8, or if the two minima add up, there is no such conflict. -/
theorem cold_room_lawful_but_fined :
    let b : Body := ⟨10, 8, false, false, false, false⟩
    art8Allows b .camaraFrigorifica = true ∧ offenceN1e b .camaraFrigorifica = true ∧
      frameN1 .singular = ⟨50000, 700000⟩ := by decide

/-- In that reading, the gap is the whole interval: any non-fetal body between 6 h after signs and
24 h after death. -/
theorem cold_room_gap (b : Body) (h6 : 6 ≤ b.hoursSinceCertainSigns) (h24 : b.hoursSinceDeath < 24) :
    art8Allows b .camaraFrigorifica = true ∧ offenceN1e b .camaraFrigorifica = true := by
  simp [art8Allows, offenceN1e, h6, h24]

/-- Note: read literally, art. 25 n.º 1 f) never applies. -/
theorem f_literal_never_applies (c : BurialCase) (h : Nat) : offenceN1f 2 c h = false := by
  simp [offenceN1f, art8BurialPeriodIn]

/-- Note: a late burial is then fined only under n.º 2 c); under the corrected reading both frames would apply. -/
theorem late_burial_lower_frame (c : BurialCase) (h : Nat) (hl : maxBurialHours c < h) :
    offenceN1f 2 c h = false ∧ offenceN2c c h = true ∧ offenceN1f 3 c h = true := by
  simp [offenceN1f, offenceN2c, burialLate, art8BurialPeriodIn, hl]

/-- Note: art. 8 n.º 4 bars cremating an unclaimed body, but neither f) (literal) nor n.º 2 c) (n.º 3) covers it. -/
theorem n4_breach_unfined (c : BurialCase) :
    unclaimedAllowed .cremar 40 = false ∧ offenceN1f 2 c 0 = false ∧ offenceN2c c 0 = false := by
  cases c <;> decide

theorem frames_ordered (a : Agent) :
    (frameN2 a).lo < (frameN1 a).lo ∧ (frameN2 a).hi < (frameN1 a).hi := by
  cases a <;> decide

/-! ### Art. 29: distribution of the fines -/

/-- Who applied the fine. -/
inductive Applier | municipio | freguesia
  deriving DecidableEq, Repr

/-- Shares of the fine proceeds, as rates (milli-percent). -/
structure Shares where
  applier : Rate
  freguesiasOrMunicipio : Rate  -- n.º 1 b): freguesias (pro rata) or the municipality
  gnr : Rate
  psp : Rate
  deriving DecidableEq, Repr

/-- Source: DL 411/1998 [decreto] art. 29 n.º 1-2 (vigor 2010-12-13). 40/20/20/20 %; if the municipality applied the
fine and no cemetery in its area is administered by a freguesia, 50/0/25/25 %. -/
def art29Shares (who : Applier) (freguesiaCemeteriesInMunicipality : Nat) : Shares :=
  match who with
  | .municipio =>
    if freguesiaCemeteriesInMunicipality = 0 then ⟨50000, 0, 25000, 25000⟩
    else ⟨40000, 20000, 20000, 20000⟩
  | .freguesia => ⟨40000, 20000, 20000, 20000⟩

/-- Source: DL 411/1998 [decreto] art. 29 n.º 1 b) (vigor 2010-12-13). A freguesia's part of the 20 % when the
municipality applied the fine: pro rata to the cemeteries it administers (10⁻⁵ cent, rounded down). -/
def freguesiaPart (fine : Cents) (ownCemeteries totalCemeteries : Nat) : Int :=
  if totalCemeteries = 0 then 0 else fine * 20000 * ownCemeteries / totalCemeteries

def Shares.total (s : Shares) : Rate := s.applier + s.freguesiasOrMunicipio + s.gnr + s.psp

theorem art29_n1_total (who : Applier) (n : Nat) (h : n ≠ 0) : (art29Shares who n).total = 100000 := by
  cases who <;> simp [art29Shares, Shares.total, h]

theorem art29_n2_total : (art29Shares .municipio 0).total = 100000 := by decide

/-- Publication of DL 411/98 (DR n.º 300/1998, 1998-12-30). -/
def pub411 : Date := ⟨1998, 12, 30⟩

/-- Source: DL 411/1998 [decreto] art. 33 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def eiv411 : Date := pub411.addDays 60

theorem eiv411_date : eiv411 = ⟨1999, 2, 28⟩ := by decide +kernel

/-! ## DL 16/99 (lengths in cm, areas in dm²) -/

/-- Source: DL 16/1999 [decreto] art. 13 n.º 2, 4, 5 (vigor 2016-11-09). Corridors to rooms >= 1,40 m; stairs used by
stretchers in emergencies >= 1,40 m; room doors >= 90 cm useful width and pivoting. -/
def art13Ok (corridorCm stretcherStairCm doorCm : Nat) (pivoting : Bool) : Bool :=
  decide (140 ≤ corridorCm) && decide (140 ≤ stretcherStairCm) && decide (90 ≤ doorCm) && pivoting

/-- Source: DL 16/1999 [decreto] art. 13 n.º 3 (vigor 2016-11-09). Several floors: a main staircase, plus a service
staircase if supplies justify it. -/
def stairsRequired (floors : Nat) (suppliesJustify : Bool) : Nat :=
  if floors > 1 then (if suppliesJustify then 2 else 1) else 0

/-- Source: DL 16/1999 [decreto] art. 18 n.º 1-2 (vigor 1900-01-01). A generator feeding general lighting, all sockets
of the nursing and treatment rooms, at least 20 % of the other sockets, telephone and security systems. -/
def art18Ok (hasGenerator lighting nursingSockets phoneSecurity : Bool) (otherOnGen otherTotal : Nat) : Bool :=
  hasGenerator && lighting && nursingSockets && phoneSecurity && decide (otherTotal * 20 ≤ otherOnGen * 100)

/-- Source: DL 16/1999 [decreto] art. 19 n.º 1 (vigor 2016-11-09). Lifts are needed when the building has more than one
floor and lacks ramps at least 1,40 m wide with at most 6 % slope (slope in tenths of a percent). -/
def liftsRequired (floors : Nat) (rampWidthCm : Option Nat) (rampSlopeTenthPct : Nat) : Bool :=
  decide (floors > 1) &&
    !(match rampWidthCm with
      | some w => decide (140 ≤ w) && decide (rampSlopeTenthPct ≤ 60)
      | none => false)

/-- Source: DL 16/1999 [decreto] art. 19 n.º 1 (vigor 2016-11-09). The stretcher lift is at least 2,40 x 1,40 x 2,10 m. -/
def stretcherLiftOk (lengthCm widthCm heightCm : Nat) : Bool :=
  decide (240 ≤ lengthCm) && decide (140 ≤ widthCm) && decide (210 ≤ heightCm)

/-- Source: DL 16/1999 [decreto] art. 38 n.º 2 (vigor 2016-11-09). Dining room of at least 2 m² per user for
simultaneous use by at least 50 % of users (rounded up). -/
def diningRoomOk (areaDm2 users : Nat) : Bool := decide (200 * ((users + 1) / 2) ≤ areaDm2)

/-- Source: DL 16/1999 [decreto] art. 54 n.º 2 (vigor 2016-11-09). Each office has at least 10 m². -/
def officeOk (areaDm2 : Nat) : Bool := decide (1000 ≤ areaDm2)

/-- Source: DL 16/1999 [decreto] art. 54 n.º 4 (vigor 2016-11-09). In each activity session at least 2 m² per user. -/
def activitySessionOk (roomDm2 participants : Nat) : Bool := decide (200 * participants ≤ roomDm2)

/-- Source: DL 16/1999 [decreto] art. 54 n.º 5-6 (vigor 2016-11-09). Separate toilets for users and staff, adapted,
with emergency call; users' toilets separated by gender with outward-opening or sliding doors. -/
def toiletsOk (separateStaff adapted emergencyCall byGender doorsOk : Bool) : Bool :=
  separateStaff && adapted && emergencyCall && byGender && doorsOk

/-- The dining room needs about 1 m² per user: an even population of `2n` needs exactly `2n` m². -/
theorem dining_even (n a : Nat) : diningRoomOk a (2 * n) = true ↔ 200 * n ≤ a := by
  simp [diningRoomOk]
  constructor <;> intro h <;> omega

/-- Publication of DL 16/99 (DR n.º 20/1999, 1999-01-25). -/
def pub16 : Date := ⟨1999, 1, 25⟩

/-- Source: DL 16/1999 [decreto] art. 66 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def eiv16 : Date := pub16.addDays 30

theorem eiv16_date : eiv16 = ⟨1999, 2, 24⟩ := by decide +kernel

/-! ## DL 180/2009 -/

/-- Which art. 10 n.º 1 item the data falls under. -/
inductive GeoKind | datasetsOrCartographyAB | cartographyC
  deriving DecidableEq, Repr

/-- Source: DL 180/2009 [decreto] art. 11 n.º 1-2 (vigor 1900-01-01). The rights holder registers within 30 days of
the reference date (art. 10 n.º 1 a)-b)) or of the homologation date (c)). -/
def registrationDeadline (k : GeoKind) (referenceDate homologationDate : Date) : Date :=
  match k with
  | .datasetsOrCartographyAB => referenceDate.addDays 30
  | .cartographyC => homologationDate.addDays 30

/-- Source: DL 180/2009 [decreto] art. 19 n.º 1-2 (vigor 2017-03-17). Conformity deadline after approval of the
implementing provisions: two years for newly collected or extensively restructured data, seven for the rest. -/
def conformityDeadline (approval : Date) (newOrRestructured : Bool) : Date :=
  addYears approval (if newOrRestructured then 2 else 7)

/-- Source: DL 180/2009 [decreto] art. 24 n.º 2 (vigor 1900-01-01). The IGP notifies at least 30 days before the data
are due. -/
def noticeOnTime (noticeDate dueDate : Date) : Bool := decide (noticeDate.toDays + 30 ≤ dueDate.toDays)

/-- Source: DL 180/2009 [decreto] art. 24 n.º 3 and art. 26 n.º 2 (vigor 1900-01-01). Three-yearly reports; the period
starts on 15 May 2010, so the k-th report (k >= 1) closes on 15 May of 2010 + 3k. -/
def reportDue (k : Nat) : Date := addYears ⟨2010, 5, 15⟩ (3 * k)

/-- Source: DL 180/2009 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Metadata manager designated and registered within
60 days of entry into force (parameter). -/
def metadataManagerDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

theorem first_report : reportDue 1 = ⟨2013, 5, 15⟩ := by decide

theorem conformity_new_earlier (a : Date) :
    conformityDeadline a true < conformityDeadline a false := by
  show Date.key _ < Date.key _
  simp [conformityDeadline, addYears, Date.key]

/-! ## Lei 12-A/2010 art. 8 -/

/-- Source: Lei 12-A/2010 [decreto] art. 8 n.º 1 (vigor 1900-01-01). 85 % of the accumulated 2009 balances of the
regulators are 2010 general State revenue (10⁻⁵ cent units). -/
def revenue2010 (balances : List Cents) : Int := scaled balances.sum 85000

/-- Source: Lei 12-A/2010 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Special rules in the regulators' organic laws
prevail: an entity with such a rule contributes the amount that rule gives instead. -/
def entityContribution (balance : Cents) (specialRule : Option Int) : Int :=
  specialRule.getD (scaled balance 85000)

theorem revenue_below_balances (bs : List Cents) (h : 0 ≤ bs.sum) :
    revenue2010 bs ≤ scaled bs.sum 100000 := by
  unfold revenue2010 scaled Cents at *
  omega

/-! ## Portaria 320-A/2011 -/

inductive TaxOfficeLevel | nivelI | nivelII
  deriving DecidableEq, Repr

/-- Source: Portaria 320-A/2011 [corpo] art. 39 n.º 5-7 (vigor 1900-01-01). Maximum number of sections: level I 4
(6 in directorates of group I), level II 3. -/
def maxSections : TaxOfficeLevel → Bool → Nat
  | .nivelI, true => 6
  | .nivelI, false => 4
  | .nivelII, _ => 3

/-- Source: Portaria 320-A/2011 [corpo] art. 39 n.º 8-9 (vigor 1900-01-01). The dispatch must respect the caps and the
chief has at most as many deputies as sections. -/
def officeConfigOk (lvl : TaxOfficeLevel) (groupI : Bool) (sections deputies : Nat) : Bool :=
  decide (sections ≤ maxSections lvl groupI) && decide (deputies ≤ sections)

/-- Source: Portaria 320-A/2011 [corpo] art. 39 n.º 2 (vigor 1900-01-01). At least one tax office in each municipality. -/
def networkOk (officesPerMunicipality : List Nat) : Bool := officesPerMunicipality.all (· ≥ 1)

/-- Source: Portaria 320-A/2011 [corpo] art. 44 (vigor 1900-01-01). Revision due one year after entry into force
(parameter). -/
def revisionDue (entryIntoForce : Date) : Date := addYears entryIntoForce 1

theorem deputies_at_most_six (l : TaxOfficeLevel) (g : Bool) (s d : Nat)
    (h : officeConfigOk l g s d = true) : d ≤ 6 := by
  cases l <;> cases g <;> simp [officeConfigOk, maxSections] at h <;> omega

/-! ## DL 139/2012 art. 4 -/

/-- Source: DL 139/2012 [decreto] art. 4 n.º 1 (vigor 2016-04-05). The school year starting in year `y` runs from
1 September of `y` to 31 August of `y + 1`. -/
def inSchoolYear (y : Nat) (d : Date) : Bool :=
  decide ((⟨y, 9, 1⟩ : Date) ≤ d) && decide (d ≤ (⟨y + 1, 8, 31⟩ : Date))

/-- Source: DL 139/2012 [decreto] art. 4 n.º 2 (vigor 2016-04-05). The school term lies within the school year and has
at least 180 effective days. -/
def schoolTermOk (y : Nat) (start finish : Date) (effectiveDays : Nat) : Bool :=
  inSchoolYear y start && inSchoolYear y finish && decide (180 ≤ effectiveDays)

/-- Every valid date belongs to the school year that starts in its own year (from September) or the year before. -/
theorem school_year_of (d : Date) (hm : 1 ≤ d.m ∧ d.m ≤ 12) (hd : 1 ≤ d.d ∧ d.d ≤ 31) (hy : 1 ≤ d.y) :
    inSchoolYear (if 9 ≤ d.m then d.y else d.y - 1) d = true := by
  simp only [inSchoolYear, decide_eq_true_eq, Bool.and_eq_true]
  show Date.key _ ≤ Date.key _ ∧ Date.key _ ≤ Date.key _
  simp only [Date.key]
  split <;> omega

end Law.Acts.Varios.P1814
