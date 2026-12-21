import Law.Common

/-!
# Varios batch 1999 — pharmacy duty rosters (Portaria 277/2012), end of transitional gas tariffs
(Portaria 59/2013), TGR payment for orphan waste (Portaria 229-A/2014), deep-sea landing ports
(Portaria 58/2014), electricity social tariff procedure (Portaria 278-C/2014), sports-betting
revenue shares (Portarias 315/2015, 314/2015), medicine reimbursement procedure (Portaria 195-A/2015),
fisheries-control operation types (Portaria 112/2016)

## Articles formalized
* Portaria 277/2012 arts. 3 (annual rosters: drafted by 30 Sep, ULS opinion by 30 Oct, municipalities
  15 days, valid on a favourable opinion or on silence past 30 Oct, sent by 10 Dec), 4 (revision grounds,
  20-day ULS opinion, 15-day municipal hearing, validity, 10-day communication, validity to year end),
  5 (closed door with a hatch after normal closing; surcharge at most EUR 2,50 per user, not for
  prescriptions dated the same or the previous day).
* Portaria 59/2013 art. 2 (last-resort supply to > 10 000 m³/year customers without a free-market
  contract ends on 31 Dec 2020).
* Portaria 229-A/2014 arts. 4 (30 days after coercive collection; one year after a court decision or
  impossibility), 6 (yearly report to the ANR by 31 March on the previous year).
* Portaria 58/2014 art. 2 (designated ports, keyed by region / island).
* Portaria 278-C/2014 arts. 2 (eligibility, authorisation, 5 + 5 working days, discount from the next
  billing cycle unless irregular, n.º 7 b) start), 4 (yearly September check, 5 + 5 working days,
  cessation at the next cycle), 6 (information to BT normal ≤ 6,9 kVA by 31 Mar 2015, electronic means
  by 31 May 2015, residence presumption), 7 (transitional regime while the means are not available).
* Portaria 315/2015 arts. 1 (3,5 % of revenue), 2 (split table), 3 (quarterly transfer by day 10,
  20-day distribution, regularised status).
* Portaria 314/2015 arts. 1 (37,5 % of IEJO), 2 (split table), 3 (same transfer rules).
* Portaria 195-A/2015 arts. 5 (20 / 10 working days, liminary rejection), 6 (≤ 180 working days,
  extinction), 7 (economic evaluation only if pharmacotherapeutic not unfavourable; CATS opinions;
  10-day objections), 9 (30 working days of negotiation, suspending the decision period),
  11 (30 / 75 / 180 calendar days plus suspensions), 12 (6-month bar on resubmission and its exception).
* Portaria 112/2016 anexo art. 4 (operation types a)–l); e) only with ≥ 60 % control use).

## Modelling choices and readings
* Working days depend on holidays not in the text: they are given as elapsed working-day counts (inputs).
  Calendar days use `Date.addDays`; months and years clamp the day to the month end.
* 277/2012 art. 3 n.º 3: an opinion received after 30 October counts as «não seja emitido até ao dia
  30 de outubro». Silence validates from 31 October. Art. 4 n.º 4 c) is read literally: the revision is
  valid once *any* opinion is received or the 20 days run out.
* Billing cycles in 278-C/2014 are indices; «ciclo imediatamente seguinte» = received cycle + 1.
  The income limit of DL 138-A/2010 art. 2 n.º 3 is a parameter.
* 314/315: shares in milli-percent of the amount of art. 1. «Scope» follows the order n.º 2 (pro
  league), n.º 3 (national teams), n.º 4 (multi-sport missions), then n.º 1 / n.º 5 by the status of
  the modality's federation (UPD, non-UPD, none).

## Findings
* `unfavourable_opinion_blocks_roster_not_revision` (depends on the reading): by Portaria 277/2012
  art. 4 n.º 4 c) a proposal to revise the rosters is valid «após a receção do parecer da ULS
  territorialmente competente», while art. 3 n.º 3 asks for the «parecer favorável» for the annual
  roster. If any opinion is enough in c), an unfavourable one blocks the annual roster but not a
  revision of it. If the opinion of c) is the favourable one of art. 3 n.º 3, it blocks both and the
  defect disappears. DL 53/2007 art. 14 n.º 1 supports this: rosters follow the «critérios mínimos
  previstos no artigo 11.º, e pareceres emitidos pelas ULS territorialmente competentes». No
  paragraph says which. The text is that of Portaria 209/2026/1, which is not in the DB.
* Portaria 314/2015 art. 2: depends on the reading. N.º 5 sends to the IPDJ the modalities under
  «federações não detentoras do estatuto de utilidade pública desportiva» and does not mention a
  modality with no federation at all. Portaria 315/2015 art. 2 n.º 5 does («incluindo quando não
  exista federação», `p315_no_gap`).
  - a contrario: n.º 5 requires a federation, so n.º 1 applies, and its 15 % for «a correspondente
    federação desportiva» has no recipient (`p314_no_federation_gap`);
  - by the same reason: where there is no federation with that estatuto, the whole amount goes to
    the IPDJ, as in Portaria 315/2015. No gap.
  `p314Split` encodes the first reading.

## Notes (not findings)
* 277/2012 art. 4 n.º 4: the municipalities have 15 days from the ULS request inside a 20-day ULS
  period, so a ULS that forwards late gives them a window ending after its own deadline
  (`municipal_window_can_outlast_uls_deadline`); the tacit-validity rule of c) resolves it.
* 315/2015 art. 2 n.os 1 and 5 are mutually residual («não abrangidas pelos números seguintes» /
  «não abrangidos pelos números anteriores»); n.º 5's positive condition decides it.
* 58/2014: «São Mateus» is designated both on Pico and on Terceira, so a port name alone is ambiguous
  (`saoMateus_two_islands`).
* 59/2013 art. 2: the obligation lapsed on 31 Dec 2020 (`p59_lapsed_at_snapshot`).

## Left out
277/2012 art. 3 n.º 5, art. 5 n.os 1, 3 (electronic form, compliance, adequate conditions);
229-A/2014 art. 4 n.º 3, art. 6 n.º 1 (information duties, ordinary reporting); 278-C/2014 art. 2
n.os 1, 3, 7 a), art. 6 n.º 4 (channels, protocol, forms, ERSE competence); 315/314 art. 3 n.os 4/5
(clarifications by the IPDJ); 195-A/2015 art. 5 n.º 4, art. 7 n.º 7, art. 12 n.os 1–3 (notifications).
-/

namespace Law.Acts.Varios.P1999

open Law

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Portaria 277/2012 — pharmacy duty rosters -/

/-- Source: Portaria 277/2012 [corpo] art. 3 n.º 1 (vigor 2026-06-06). Rosters for year `y+1` are drafted by 30 September of `y`. -/
def p277DraftDeadline (y : Nat) : Date := ⟨y, 9, 30⟩

/-- Source: Portaria 277/2012 [corpo] art. 3 n.º 1 (vigor 2026-06-06). The ULS opinion on rosters for `y+1` is due by 30 October of `y`. -/
def p277OpinionDeadline (y : Nat) : Date := ⟨y, 10, 30⟩

/-- Source: Portaria 277/2012 [corpo] art. 3 n.º 2 (vigor 2026-06-06). Municipalities (or mandated CIM) answer within 15 days of the ULS request. -/
def p277MunicipalDeadline (ulsRequest : Date) : Date := ulsRequest.addDays 15

inductive Opinion | favourable | unfavourable
  deriving DecidableEq, Repr

structure OpinionReceipt where
  date : Date
  content : Opinion
  deriving DecidableEq, Repr

/-- Source: Portaria 277/2012 [corpo] art. 3 n.º 3 (vigor 2026-06-06). The roster for `y+1` is valid on day `d` after receipt of a favourable ULS opinion, or once 30 October of `y` has passed without an opinion. -/
def p277RosterValid (y : Nat) (op : Option OpinionReceipt) (d : Date) : Bool :=
  match op with
  | some o =>
    if o.date ≤ p277OpinionDeadline y then o.content == .favourable && decide (o.date ≤ d)
    else decide (p277OpinionDeadline y < d)
  | none => decide (p277OpinionDeadline y < d)

/-- Source: Portaria 277/2012 [corpo] art. 3 n.º 4 (vigor 2026-06-06). Rosters for `y+1` are sent to INFARMED, ULS, municipalities and pharmacies by 10 December of `y`. -/
def p277SentInTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨y, 12, 10⟩)

/-- Causes of a new fact under art. 4 n.º 2. -/
inductive RevisionCause | opening | transfer | closure | hoursChange
  deriving DecidableEq, Repr

/-- Source: Portaria 277/2012 [corpo] art. 4 n.os 2, 3 (vigor 2026-06-06). A roster may be revised on a new fact from opening, transfer or closure of a pharmacy or changed hours that substantially alters its assumptions and interferes with it, or in the cases of DL 53/2007 art. 11 n.º 3 (an input). -/
def p277RevisionAllowed (cause : Option RevisionCause) (substantial interferes art11n3 : Bool) : Bool :=
  (cause.isSome && substantial && interferes) || art11n3

/-- Source: Portaria 277/2012 [corpo] art. 4 n.º 4 a) (vigor 2026-06-06). The ULS opinion on a revision is due 20 days after the request enters its services. -/
def p277RevisionOpinionDeadline (request : Date) : Date := request.addDays 20

/-- Source: Portaria 277/2012 [corpo] art. 4 n.º 4 b) (vigor 2026-06-06). Municipalities answer within 15 days of the ULS request. -/
def p277RevisionMunicipalDeadline (ulsRequest : Date) : Date := ulsRequest.addDays 15

/-- Source: Portaria 277/2012 [corpo] art. 4 n.º 4 c) (vigor 2026-06-06). The revision is valid on
day `d` after receipt of the ULS opinion (read as any opinion, whatever its content), or after the
20 days without one. -/
def p277RevisionValid (request : Date) (op : Option OpinionReceipt) (d : Date) : Bool :=
  match op with
  | some o =>
    if o.date ≤ p277RevisionOpinionDeadline request then decide (o.date ≤ d)
    else decide (p277RevisionOpinionDeadline request < d)
  | none => decide (p277RevisionOpinionDeadline request < d)

/-- Source: Portaria 277/2012 [corpo] art. 4 n.º 4 c) (vigor 2026-06-06). The revised roster is communicated within 10 days of becoming valid. -/
def p277RevisionCommunicatedInTime (validFrom sent : Date) : Bool :=
  decide (sent ≤ validFrom.addDays 10)

/-- Source: Portaria 277/2012 [corpo] art. 4 n.os 1, 5 (vigor 2026-06-06). A roster (or revision) for year `y` is in force on `d` iff `d` is in year `y` and no later revision replaced it. -/
def p277InForce (y : Nat) (d : Date) (laterRevision : Bool) : Bool := d.y == y && !laterRevision

/-- Source: Portaria 277/2012 [corpo] art. 5 n.º 2 (vigor 2026-06-06). A pharmacy on duty may bar entry from normal closing time if it has a dispensing hatch. -/
def p277MayBarEntry (onDuty afterNormalClosing hasHatch : Bool) : Bool :=
  onDuty && afterNormalClosing && hasHatch

/-- Source: Portaria 277/2012 [corpo] art. 5 n.º 4 (vigor 2026-06-06). Maximum duty surcharge per user: EUR 2,50. -/
def p277MaxSurcharge : Cents := 250

/-- Source: Portaria 277/2012 [corpo] art. 5 n.º 4 (vigor 2026-06-06). The surcharge `amount` may be charged by a pharmacy on duty, up to EUR 2,50, unless what is dispensed is prescribed on a prescription of the same or the previous day. -/
def p277SurchargeAllowed (onDuty : Bool) (dispense : Date) (prescription : Option Date) (amount : Cents) : Bool :=
  let recent := match prescription with
    | some p => dispense.toDays == p.toDays || dispense.toDays == p.toDays + 1
    | none => false
  onDuty && !recent && decide (0 ≤ amount) && decide (amount ≤ p277MaxSurcharge)

/-- Finding (depends on the reading): if art. 4 n.º 4 c) accepts any opinion, an unfavourable one
received in time blocks the annual roster forever, but makes a revision valid on receipt. There is
no defect if c) means the «parecer favorável» of art. 3 n.º 3. -/
theorem unfavourable_opinion_blocks_roster_not_revision :
    let o : OpinionReceipt := ⟨⟨2025, 10, 20⟩, .unfavourable⟩
    (∀ d : Date, p277RosterValid 2025 (some o) d = false) ∧
    p277RevisionValid ⟨2025, 10, 10⟩ (some o) ⟨2025, 10, 20⟩ = true := by
  refine ⟨fun d => ?_, by decide⟩
  show (if (⟨2025, 10, 20⟩ : Date) ≤ p277OpinionDeadline 2025 then
      (Opinion.unfavourable == .favourable && decide ((⟨2025, 10, 20⟩ : Date) ≤ d))
    else decide (p277OpinionDeadline 2025 < d)) = false
  rw [if_pos (by decide)]
  rfl

/-- Note: if the ULS forwards the revision to the municipalities 10 days after the request, their
15-day window ends after the ULS's own 20-day deadline. -/
theorem municipal_window_can_outlast_uls_deadline :
    p277RevisionOpinionDeadline ⟨2025, 3, 1⟩ < p277RevisionMunicipalDeadline ⟨2025, 3, 11⟩ := by decide

/-- A prescription of the previous day excludes the surcharge; one two days old does not. -/
theorem surcharge_prescription_cliff :
    p277SurchargeAllowed true ⟨2025, 3, 2⟩ (some ⟨2025, 3, 1⟩) 250 = false ∧
    p277SurchargeAllowed true ⟨2025, 3, 3⟩ (some ⟨2025, 3, 1⟩) 250 = true := by decide

/-! ## Portaria 59/2013 — end of last-resort gas supply -/

/-- Source: Portaria 59/2013 [corpo] art. 2 n.º 1 (vigor 2017-04-25). End date of the last-resort supply obligation: 31 December 2020. -/
def p59EndDate : Date := ⟨2020, 12, 31⟩

/-- Source: Portaria 59/2013 [corpo] art. 2 n.º 1 (vigor 2017-04-25). Last-resort suppliers must supply on `d` a customer consuming more than 10 000 m³ a year without a free-market contract, until 31 December 2020. -/
def p59MustSupply (annualM3 : Nat) (freeMarketContract : Bool) (d : Date) : Bool :=
  decide (10000 < annualM3) && !freeMarketContract && decide (d ≤ p59EndDate)

theorem p59_lapsed_at_snapshot (a : Nat) (f : Bool) : p59MustSupply a f snapshot = false := by
  have h : decide (snapshot ≤ p59EndDate) = false := by decide
  simp only [p59MustSupply, h, Bool.and_false]

/-! ## Portaria 229-A/2014 — TGR on orphan waste -/

inductive P229Trigger
  /-- n.º 1: coercive collection under DL 178/2006 art. 69 n.º 2 carried out. -/
  | collected
  /-- n.º 2: court decision compromising collection, or liability impossible to establish. -/
  | courtOrImpossible
  deriving DecidableEq, Repr

/-- Source: Portaria 229-A/2014 [corpo] art. 4 n.os 1, 2 (vigor 2020-12-31). The taxpayer liquidates the TGR and CCDR-N pays it within 30 days of collection, or within one year of the court decision / impossibility finding. -/
def p229PaymentDeadline (trigger : Date) : P229Trigger → Date
  | .collected => trigger.addDays 30
  | .courtOrImpossible => addMonths trigger 12

/-- Source: Portaria 229-A/2014 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Entities that landfilled the waste report the quantities of year `y` to the ANR by registered letter by 31 March of `y+1`. -/
def p229ReportInTime (landfilled : Bool) (y : Nat) (sent : Date) : Bool :=
  !landfilled || decide (sent ≤ ⟨y + 1, 3, 31⟩)

/-! ## Portaria 58/2014 — deep-sea species landing ports -/

inductive P58Place
  | continente | madeira | corvo | flores | faial | pico | saoJorge | graciosa | terceira | saoMiguel | santaMaria
  deriving DecidableEq, Repr

/-- Source: Portaria 58/2014 [decreto] art. 2 (vigor 2025-10-08). Designated ports per region / island. -/
def p58Ports : P58Place → List String
  | .continente => ["Viana do Castelo", "Póvoa do Varzim", "Matosinhos", "Aveiro", "Figueira da Foz", "Nazaré",
      "Peniche", "Sesimbra", "Setúbal", "Sines", "Sagres", "Portimão", "Olhão", "Vila Real de Santo António"]
  | .madeira => ["Funchal", "Caniçal", "Porto Moniz", "Paul do Mar", "Porto Santo"]
  | .corvo => ["Porto da Casa"]
  | .flores => ["Lajes das Flores", "Santa Cruz"]
  | .faial => ["Horta"]
  | .pico => ["São Roque", "Madalena", "Santa Cruz das Ribeiras", "Calheta de Nesquim", "São Caetano",
      "Calhau da Piedade", "São Mateus", "Lajes do Pico", "Santo Amaro"]
  | .saoJorge => ["Velas", "Calheta", "Topo", "Urzelina"]
  | .graciosa => ["Praia da Graciosa", "Folga", "Santa Cruz"]
  | .terceira => ["Praia da Vitória", "Porto de Pipas", "São Mateus", "Biscoitos", "Porto Judeu", "Vila Nova",
      "Porto Martins"]
  | .saoMiguel => ["Ponta Delgada", "Rabo de Peixe", "Lagoa", "Vila Franca do Campo", "Água de Pau",
      "Ribeira Quente", "Mosteiros", "Porto Formoso", "Maia"]
  | .santaMaria => ["Vila do Porto"]

/-- Source: Portaria 58/2014 [decreto] art. 2 (vigor 2025-10-08). A landing is lawful if it is not a deep-sea mix above the Reg. 2347/2002 art. 7 quantity caught in its art. 1 areas, or it is at a designated port. -/
def p58LandingAllowed (deepSeaMix aboveArt7 inArt1Areas : Bool) (place : P58Place) (port : String) : Bool :=
  !(deepSeaMix && aboveArt7 && inArt1Areas) || (p58Ports place).contains port

theorem saoMateus_two_islands :
    (p58Ports .pico).contains "São Mateus" = true ∧ (p58Ports .terceira).contains "São Mateus" = true ∧
    (p58Ports .faial).contains "São Mateus" = false := by decide

/-! ## Portaria 278-C/2014 — electricity social tariff -/

/-- Source: Portaria 278-C/2014 [decreto] art. 2 n.os 2, 3, 5 (vigor 1900-01-01). The discount is requested if the customer authorised data processing and receives a listed social benefit or has income below the DL 138-A/2010 art. 2 n.º 3 limit (a parameter). -/
def p278Eligible (authorised benefit : Bool) (income limit : Cents) : Bool :=
  authorised && (benefit || decide (income < limit))

/-- Source: Portaria 278-C/2014 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Social security / tax authority reply within 5 working days of the request. -/
def p278InfoInTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 5)

/-- What starts the supplier's 5 working days of art. 2 n.º 5. -/
inductive P278Start
  /-- n.º 5: receipt of the information of n.º 4. -/
  | infoReceived
  /-- n.º 7 b): delivery by the customer of a proof (anexos I, II). -/
  | customerProof
  deriving DecidableEq, Repr

/-- Source: Portaria 278-C/2014 [decreto] art. 2 n.os 5, 7 b) (vigor 1900-01-01). The supplier asks the BT network operator to apply the discount within 5 working days counted from the start event. -/
def p278SupplierRequestInTime (_start : P278Start) (workingDaysSinceStart : Nat) : Bool :=
  decide (workingDaysSinceStart ≤ 5)

/-- Source: Portaria 278-C/2014 [decreto] art. 2 n.º 6 (vigor 1900-01-01). The operator applies the discount from the billing cycle after receipt, unless it finds an irregularity (e.g. DL 138-A/2010 art. 5 n.º 2 unmet). -/
def p278DiscountFrom (receivedCycle : Nat) (irregularity : Bool) : Option Nat :=
  if irregularity then none else some (receivedCycle + 1)

/-- Source: Portaria 278-C/2014 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Suppliers request the yearly update in September. -/
def p278UpdateRequestInTime (year : Nat) (d : Date) : Bool := d.y == year && d.m == 9

/-- Source: Portaria 278-C/2014 [decreto] art. 4 n.os 2, 3 (vigor 1900-01-01). Reply within 5 working days; supplier notifies non-eligible customers to the operator within 5 working days of the reply. -/
def p278MaintenanceInTime (replyWd notifyWd : Nat) : Bool := decide (replyWd ≤ 5) && decide (notifyWd ≤ 5)

/-- Source: Portaria 278-C/2014 [decreto] art. 4 n.º 4 (vigor 1900-01-01). The discount stops in the billing cycle right after receipt of the notice. -/
def p278DiscountStops (noticeCycle : Nat) : Nat := noticeCycle + 1

/-- Source: Portaria 278-C/2014 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Suppliers inform customers in BT normal up to 6,9 kVA (power in tenths of kVA) by 31 March 2015. -/
def p278InfoDuty (btNormal : Bool) (kvaTenths : Nat) (informed : Option Date) : Bool :=
  !(btNormal && decide (kvaTenths ≤ 69)) ||
  match informed with
  | some d => decide (d ≤ ⟨2015, 3, 31⟩)
  | none => false

/-- Source: Portaria 278-C/2014 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Electronic means are made available by 31 May 2015. -/
def p278MeansDeadline : Date := ⟨2015, 5, 31⟩

/-- Source: Portaria 278-C/2014 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The address indicated by social security / tax authority is presumed to be the contract's consumption place and the permanent residence. -/
def p278ResidencePresumed (addressIndicatedBySSAT : Bool) : Bool := addressIndicatedBySSAT

/-- Source: Portaria 278-C/2014 [decreto] art. 7 n.os 1–4 (vigor 2015-08-13). Until the electronic means exist, communications are written, a sworn declaration (anexo III) is accepted, the supplier asks the operator within 5 working days, and the discount starts at the next cycle unless irregular. -/
def p278TransitionalDiscountFrom (meansAvailable sworn art5Met : Bool) (wd receivedCycle : Nat)
    (irregularity : Bool) : Option Nat :=
  if !meansAvailable && sworn && art5Met && decide (wd ≤ 5) && !irregularity then some (receivedCycle + 1)
  else none

/-- Source: Portaria 278-C/2014 [decreto] art. 7 n.º 5 (vigor 2015-08-13). Existing beneficiaries keep the tariff, subject to the yearly check of art. 4 n.º 1. -/
def p278ExistingKeeps (existingBeneficiary failedYearlyCheck : Bool) : Bool :=
  existingBeneficiary && !failedYearlyCheck

/-- From the SS/AT request to the operator's notice: at most 10 working days (art. 4 n.os 2, 3). -/
theorem maintenance_max_ten (r n : Nat) (h : p278MaintenanceInTime r n = true) : r + n ≤ 10 := by
  simp [p278MaintenanceInTime] at h; omega

/-! ## Sports-betting revenue shares (Portarias 315/2015 and 314/2015) -/

/-- Recipients of the shares. -/
inductive Recipient | clubsOrAthletes | updFederation | league | missionEntity | ipdj
  deriving DecidableEq, Repr

/-- Competition scope, in the order of the numbers of art. 2. -/
inductive BetScope | proLeague | nationalTeam | multiSport | other
  deriving DecidableEq, Repr

/-- Status of the modality's federation. -/
inductive FedStatus | upd | nonUpd | none
  deriving DecidableEq, Repr

/-- Source: Portaria 315/2015 [corpo] art. 1 (vigor 1900-01-01). The amount shared is 3,5 % of the revenue (art. 12 n.º 2 c) DL 67/2015 regime). -/
def p315Rate : Rate := 3500

def p315Amount (revenue : Cents) : Int := scaled revenue p315Rate

/-- Source: Portaria 315/2015 [corpo] art. 2 (vigor 2022-08-23). Shares (milli-percent): pro league 85/15 to clubs/league; national teams 100 to the UPD federation; multi-sport 100 to the mission entity; other with a UPD federation 85/15 clubs/federation; otherwise (non-UPD or no federation) 100 to the IPDJ. -/
def p315Split : BetScope → FedStatus → List (Recipient × Rate)
  | .proLeague, _ => [(.clubsOrAthletes, 85000), (.league, 15000)]
  | .nationalTeam, _ => [(.updFederation, 100000)]
  | .multiSport, _ => [(.missionEntity, 100000)]
  | .other, .upd => [(.clubsOrAthletes, 85000), (.updFederation, 15000)]
  | .other, _ => [(.ipdj, 100000)]

/-- Source: Portaria 314/2015 [corpo] art. 1 (vigor 1900-01-01). The amount shared is 37,5 % of the IEJO (RJO art. 90 n.º 9). -/
def p314Rate : Rate := 37500

def p314Amount (iejo : Cents) : Int := scaled iejo p314Rate

/-- Source: Portaria 314/2015 [corpo] art. 2 (vigor 2022-08-24). As 315/2015, except that n.º 5 sends to the IPDJ only modalities under a non-UPD federation; with no federation n.º 1 applies (85/15 clubs / UPD federation). -/
def p314Split : BetScope → FedStatus → List (Recipient × Rate)
  | .proLeague, _ => [(.clubsOrAthletes, 85000), (.league, 15000)]
  | .nationalTeam, _ => [(.updFederation, 100000)]
  | .multiSport, _ => [(.missionEntity, 100000)]
  | .other, .nonUpd => [(.ipdj, 100000)]
  | .other, _ => [(.clubsOrAthletes, 85000), (.updFederation, 15000)]

def total (s : List (Recipient × Rate)) : Rate := (s.map Prod.snd).foldl (· + ·) 0

/-- Share assigned to a UPD federation when the modality has none. -/
def missingShare (fed : FedStatus) (s : List (Recipient × Rate)) : Rate :=
  if fed == .upd then 0 else total (s.filter (fun p => p.1 == .updFederation))

theorem splits_are_complete (sc : BetScope) (f : FedStatus) :
    total (p315Split sc f) = 100000 ∧ total (p314Split sc f) = 100000 := by
  cases sc <;> cases f <;> decide

/-- Finding that depends on the reading: if n.º 5 of 314/2015 requires a federation, a modality with
none leaves 15 % to a federation that does not exist. If n.º 5 extends to it, the IPDJ gets the
whole amount. -/
theorem p314_no_federation_gap : missingShare .none (p314Split .other .none) = 15000 := by decide

theorem p315_no_gap (f : FedStatus) : missingShare f (p315Split .other f) = 0 := by
  cases f <;> decide

/-- Deadline for the transfer of quarter `q` (1..4) of year `y`: day 10 of the following month. -/
def quarterTransferDeadline (y q : Nat) : Date :=
  if q = 4 then ⟨y + 1, 1, 10⟩ else ⟨y, 3 * q + 1, 10⟩

/-- Source: Portaria 315/2015 [corpo] art. 3 n.os 1, 3 (vigor 2022-08-23). SCML transfers the quarter's amount in full by day 10 of the following month, only to a beneficiary with regularised tax and social-security status. -/
def p315TransferOk (y q : Nat) (sent : Date) (regularised : Bool) : Bool :=
  regularised && decide (sent ≤ quarterTransferDeadline y q)

/-- Source: Portaria 315/2015 [corpo] art. 3 n.os 2, 3 (vigor 2022-08-23). Federations and leagues distribute within 20 days of receipt, only to regularised beneficiaries. -/
def p315DistributionOk (received sent : Date) (regularised : Bool) : Bool :=
  regularised && decide (sent ≤ received.addDays 20)

/-- Source: Portaria 314/2015 [corpo] art. 3 n.os 1, 4 (vigor 2022-08-24). SRIJ transfers the IEJO collected in the quarter in full by day 10 of the following month, only to a regularised beneficiary. -/
def p314TransferOk (y q : Nat) (sent : Date) (regularised : Bool) : Bool :=
  regularised && decide (sent ≤ quarterTransferDeadline y q)

/-- Source: Portaria 314/2015 [corpo] art. 3 n.os 3, 4 (vigor 2022-08-24). Federations and leagues distribute within 20 days of receipt, only to regularised beneficiaries. -/
def p314DistributionOk (received sent : Date) (regularised : Bool) : Bool :=
  regularised && decide (sent ≤ received.addDays 20)

/-! ## Portaria 195-A/2015 — reimbursement and prior evaluation of medicines -/

/-- Source: Portaria 195-A/2015 [corpo] art. 5 n.º 1 (vigor 1900-01-01). INFARMED screens the application within 20 working days. -/
def p195ScreeningInTime (wd : Nat) : Bool := decide (wd ≤ 20)

/-- Source: Portaria 195-A/2015 [corpo] art. 5 n.os 2, 3 (vigor 1900-01-01). Liminary rejection: requested elements not delivered within 10 working days of notice, application not perfected after notice, or INFARMED models not used. -/
def p195LiminaryRejection (elementsRequested : Bool) (replyWd : Option Nat)
    (notPerfectedAfterNotice usedModels : Bool) : Bool :=
  let late := match replyWd with
    | some k => decide (10 < k)
    | none => true
  (elementsRequested && late) || notPerfectedAfterNotice || !usedModels

/-- Source: Portaria 195-A/2015 [corpo] art. 6 n.os 1, 2 (vigor 1900-01-01). INFARMED fixes a period of at most 180 working days; failing to deliver within it extinguishes the procedure. -/
def p195Extinguished (fixedWd : Nat) (deliveredWd : Option Nat) : Option Bool :=
  if 180 < fixedWd then none   -- the period itself is unlawful
  else some (match deliveredWd with
    | some k => decide (fixedWd < k)
    | none => true)

/-- Source: Portaria 195-A/2015 [corpo] art. 7 n.º 1 (vigor 2017-09-13). Economic evaluation takes place only if the pharmacotherapeutic evaluation is not unfavourable. -/
def p195EconomicEvaluation (pharmaUnfavourable : Bool) : Bool := !pharmaUnfavourable

/-- Source: Portaria 195-A/2015 [corpo] art. 7 n.os 2–4 (vigor 2017-09-13). CATS gives the pharmacotherapeutic opinion when the DCI or indication is not yet reimbursed / authorised, and the economic opinion when a pharmaco-economic study is presented; otherwise INFARMED services, who may refer to CATS. -/
def p195CatsOpinion (newDciOrIndication studyPresented referred : Bool) : Bool × Bool :=
  (newDciOrIndication || referred, studyPresented || referred)

/-- Source: Portaria 195-A/2015 [corpo] art. 7 n.º 8 (vigor 2017-09-13). Applicants may comment on favourable opinions within 10 working days. -/
def p195ObjectionInTime (wd : Nat) : Bool := decide (wd ≤ 10)

/-- Source: Portaria 195-A/2015 [corpo] art. 9 n.os 1, 2 (vigor 1900-01-01). Negotiation lasts at most 30 working days and suspends the decision period. -/
def p195NegotiationInTime (wd : Nat) : Bool := decide (wd ≤ 30)

inductive P195Class
  /-- a) generics and biosimilars. -/
  | genericOrBiosimilar
  /-- b) non-generics whose DCI or indication is already reimbursed / authorised. -/
  | knownDci
  /-- c) DCI or indication not yet reimbursed / authorised. -/
  | newDci
  deriving DecidableEq, Repr

/-- Source: Portaria 195-A/2015 [corpo] art. 11 n.º 1 (vigor 2017-09-13). Decision period in calendar days: 30, 75 or 180. -/
def p195DecisionDays : P195Class → Nat
  | .genericOrBiosimilar => 30 | .knownDci => 75 | .newDci => 180

/-- Source: Portaria 195-A/2015 [corpo] art. 11 n.os 1, 2 (vigor 2017-09-13). Decision deadline: start + period + calendar days suspended while the applicant was notified under arts. 5, 6 and 9. -/
def p195DecisionDeadline (start : Date) (c : P195Class) (suspendedDays : Nat) : Date :=
  start.addDays (p195DecisionDays c + suspendedDays)

theorem decision_days_increasing :
    p195DecisionDays .genericOrBiosimilar < p195DecisionDays .knownDci ∧
    p195DecisionDays .knownDci < p195DecisionDays .newDci := by decide

/-- Grounds of a rejection relevant to art. 12 n.º 4. -/
structure P195Rejection where
  date : Date
  /-- only "não demonstração de vantagem económica e/ou comportabilidade financeira". -/
  onlyEconomicGrounds : Bool
  deriving Repr

/-- Source: Portaria 195-A/2015 [corpo] art. 12 n.º 4 (vigor 2015-07-01). After a rejection the application may be resubmitted only after 6 months, unless it was rejected for lack of economic advantage / affordability and the MA holder brings a new price or contract proposal. -/
def p195MayResubmit (r : P195Rejection) (newPriceProposal : Bool) (d : Date) : Bool :=
  (r.onlyEconomicGrounds && newPriceProposal) || decide (addMonths r.date 6 ≤ d)

theorem resubmit_economic_exception :
    p195MayResubmit ⟨⟨2025, 1, 10⟩, true⟩ true ⟨2025, 1, 11⟩ = true ∧
    p195MayResubmit ⟨⟨2025, 1, 10⟩, false⟩ true ⟨2025, 7, 9⟩ = false ∧
    p195MayResubmit ⟨⟨2025, 1, 10⟩, false⟩ true ⟨2025, 7, 10⟩ = true := by decide

/-! ## Portaria 112/2016 anexo art. 4 — fisheries-control operation types -/

inductive P112Op | a | b | c | d | e | f | g | h | i | j | k | l
  deriving DecidableEq, Repr

/-- Source: Portaria 112/2016 [anexo] art. 4 (vigor 1900-01-01). An operation of types a)–l) is eligible; type e) (vessels and similar equipment) only if used for fisheries control at least 60 % of its total yearly use time (milli-percent). -/
def p112OperationEligible (t : Option P112Op) (controlUseShare : Rate) : Bool :=
  match t with
  | some .e => decide (60000 ≤ controlUseShare)
  | some _ => true
  | none => false

end Law.Acts.Varios.P1999
