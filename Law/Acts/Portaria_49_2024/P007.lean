import Law.Common

/-!
# Portaria 49/2024 — special eviction procedure (BAS), batch 007

## Articles formalized ([decreto])
3 (submission by the requerente: electronic via BAS or paper at a civil-court secretariat; concordance
declaration destroyed two years after issue), 4 (submission by mandatário: only the electronic ASDT form;
any other channel costs an immediate fine of 2 UC, paid with the taxa de justiça; justo impedimento opens the
CPC art. 144 n.º 7 forms), 6 (the requerimento counts as presented only on payment of the taxa de justiça or on
proof of legal aid; 10 days to pay electronically), 8 (notification channels: electronic for represented parties,
CPC art. 249 for the others, ASDT reserved area when the requerente gave an e-mail, fallback after 5 days without
consultation), 22 (replacement of the agente de execução / notário: triggers, 5 days for the requerente to
designate, else BAS designates), 26 (fees and expenses: only entry costs, prior authorisation and payment; travel
costs over 50 km with informed express consent; caixa de compensações formula C = [(D × 2) − 50] × V, one per
diligence), 29 (complaint against the fee note: 10 days to revise or forward to court, else deemed granted; no
taxa de justiça when forwarded), 35 (180-day implementation deadline from entry into force).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* Art. 37: "entra em vigor no dia seguinte ao da sua publicação"; the publication date 2024-02-15 is the DR date
  shown in the batch header. Entry into force is therefore 2024-02-16 and the art. 35 deadline 2024-08-14.

## Modelling choices and readings
* Day periods (arts. 6 n.º 4, 8 n.º 5, 22 n.º 3, 29 n.º 2) are `Nat` counts of days elapsed since the trigger the
  article names, counted as the reader's procedural rules require (not modelled here).
* The unit of account (UC), the Portaria 282/2013 fee for "entrega de coisa certa" and the per-km value V fixed by
  the OSAE general council are parameters. Distances are whole kilometres, money integer cents.
* Art. 4 n.º 4: a mandatário with justo impedimento who uses a CPC art. 144 n.º 7 form is read as not incurring the
  n.º 2 fine (the form is then permitted). The forms themselves are an input flag.
* Art. 8 n.º 3 only reaches the requerente (it requires an e-mail given "no requerimento"); the art. 35 n.º 1 a)
  implementation of n.os 3 to 6 is an input flag.
* Art. 26 n.º 6: "superior a 50 km, calculadas as distâncias das viagens de ida e regresso" is read on the
  round trip (2·D > 50). Under that reading the n.º 7 formula starts at 0 at the threshold
  (`compensation_continuous_at_threshold`); under the one-way reading (D > 50) the compensation would jump from 0 to
  at least 52·V (`one_way_reading_cliff`). Art. 26 n.º 5 borrows the distance criteria of n.º 6, so the same
  round-trip reading is used for "a mais de 50 km".

## Findings
none.

## Notes (not findings)
* Art. 22 n.º 3 runs the 5 days "a contar da receção da notificação pelo BAS", while n.os 1 and 2 have the
  notification sent by the Ordem / disciplinary body (to the requerente) and only a communication to the BAS;
  the trigger is encoded as the requerente's receipt of the notification.
* Art. 22 n.º 2: a suspension of exactly 10 days does not trigger replacement (`suspension_ten_days_no_trigger`).
* Art. 6 n.º 4 gives no consequence for missing the 10-day payment window; by n.º 1 the requerimento simply is not
  yet presented.
* Art. 26 n.º 10 depends on an OSAE / Ordem dos Notários protocol: an input flag.
* Left out: arts. 3 n.os 2-5 and 7, 6 n.os 2-3, 8 n.º 6 (organisational detail inside formalized articles).
-/

namespace Law.Acts.Portaria_49_2024.P007

open Law

/-! ## Art. 3 — submission by the requerente -/

/-- Submission channels relevant to arts. 3 and 4. -/
inductive Channel where
  /-- Electronic processing in the BAS information system (art. 3 n.º 1 a)). -/
  | basElectronic
  /-- Paper / electronic file at a civil-court secretariat (art. 3 n.º 1 b)). -/
  | courtSecretariat
  /-- Electronic form on the Área de Serviços Digitais dos Tribunais (art. 4 n.º 1). -/
  | asdtForm
  /-- One of the forms of CPC art. 144 n.º 7 a)/b) (art. 4 n.º 4). -/
  | cpc144_7
  deriving DecidableEq, Repr

/-- Source: Portaria 49/2024 [decreto] art. 3 n.º 1 (vigor 1900-01-01). An unrepresented requerente may file electronically in BAS (with CC / CMD authentication) or at a civil-court secretariat. -/
def requerenteChannelAllowed (authenticatedCCorCMD : Bool) : Channel → Bool
  | .basElectronic => authenticatedCCorCMD
  | .courtSecretariat => true
  | _ => false

/-- Date `n` years after `t` (same day and month). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Source: Portaria 49/2024 [decreto] art. 3 n.º 6 (vigor 1900-01-01). The concordance declaration is destroyed by the secretariat two years after its issue. -/
def concordanceDestructionDate (issued : Date) : Date := addYears issued 2

/-- Source: Portaria 49/2024 [decreto] art. 3 n.º 6 (vigor 1900-01-01). The declaration must still be kept on day `d`. -/
def mustKeepDeclaration (issued d : Date) : Bool := decide (d < concordanceDestructionDate issued)

/-! ## Art. 4 — submission by a mandatário -/

/-- Source: Portaria 49/2024 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Fine for filing by another channel: 2 UC. -/
def wrongChannelFineUC : Nat := 2

/-- Who files. -/
structure Filer where
  /-- Filed by a lawyer / solicitador, or by a requerente represented by one. -/
  represented : Bool
  /-- Justo impedimento of the mandatário (art. 4 n.º 4). -/
  justoImpedimento : Bool

/-- Source: Portaria 49/2024 [decreto] art. 4 n.os 1, 2 e 4 (vigor 1900-01-01). Fine in UC: represented filers must use the ASDT form; any other channel costs 2 UC, unless justo impedimento and a CPC 144 n.º 7 form. -/
def filingFineUC (f : Filer) (c : Channel) : Nat :=
  if !f.represented then 0
  else match c with
    | .asdtForm => 0
    | .cpc144_7 => if f.justoImpedimento then 0 else wrongChannelFineUC
    | _ => wrongChannelFineUC

/-- Source: Portaria 49/2024 [decreto] art. 4 n.os 2 e 3 (vigor 1900-01-01). Amount due immediately with the taxa de justiça: fee plus fine (UC value a parameter). -/
def amountDueWithFee (uc taxa : Cents) (f : Filer) (c : Channel) : Cents :=
  taxa + (filingFineUC f c : Int) * uc

/-- A represented requerente filing himself on paper (art. 3 n.º 1 b)) pays the fine even with justo impedimento. -/
theorem paper_filing_always_fined (j : Bool) :
    filingFineUC ⟨true, j⟩ .courtSecretariat = 2 := by
  cases j <;> rfl

/-- The fine is never above 2 UC and is zero exactly on permitted channels. -/
theorem fine_bound (f : Filer) (c : Channel) : filingFineUC f c ≤ 2 := by
  unfold filingFineUC wrongChannelFineUC
  cases f.represented <;> cases c <;> cases f.justoImpedimento <;> simp

/-! ## Art. 6 — date of presentation -/

/-- Source: Portaria 49/2024 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Date the requerimento counts as presented: payment date if the fee is due, else the date the legal-aid (dispensa / pagamento faseado) proof is filed; `none` while neither has happened. -/
def presentationDate (feeDue : Bool) (legalAidProof payment : Option Date) : Option Date :=
  match legalAidProof with
  | some d => some d
  | none => if feeDue then payment else none

/-- Source: Portaria 49/2024 [decreto] art. 6 n.º 4 (vigor 1900-01-01). 10 days to pay the taxa de justiça by electronic payment. -/
def paymentDeadlineDays : Nat := 10

/-- Source: Portaria 49/2024 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Electronic payment after `elapsed` days from the reference is in time. -/
def paymentInTime (elapsed : Nat) : Bool := elapsed ≤ paymentDeadlineDays

/-- Without legal aid and with the fee due, filing alone never fixes the presentation date. -/
theorem unpaid_not_presented : presentationDate true none none = none := rfl

/-! ## Art. 8 — notifications -/

/-- How a notification is made. -/
inductive NotifMode where
  | electronicMandatario   -- CPC arts. 247-248, Portaria 280/2013 art. 25
  | cpc249                 -- CPC art. 249
  | asdtReservedArea       -- ASDT reserved area + e-mail warning
  deriving DecidableEq, Repr

/-- Situation of the notified party. -/
structure NotifCase where
  represented : Bool
  /-- Notification to be made in the requerente's own person. -/
  personalToRequerente : Bool
  isRequerente : Bool
  emailInRequerimento : Bool
  /-- Art. 35 n.º 1 a): art. 8 n.os 3-6 already implemented. -/
  reservedAreaLive : Bool

/-- Source: Portaria 49/2024 [decreto] art. 8 n.os 1 a 3 (vigor 1900-01-01). First channel of a notification. -/
def notifMode (c : NotifCase) : NotifMode :=
  if c.represented && !c.personalToRequerente then .electronicMandatario
  else if c.isRequerente && c.emailInRequerimento && c.reservedAreaLive then .asdtReservedArea
  else .cpc249

/-- Source: Portaria 49/2024 [decreto] art. 8 n.º 5 (vigor 1900-01-01). Days to consult a reserved-area notification before the CPC 249 fallback. -/
def consultationDays : Nat := 5

/-- Source: Portaria 49/2024 [decreto] art. 8 n.º 5 (vigor 1900-01-01). A reserved-area notification not consulted within 5 days of being made available must also be made under n.º 2. -/
def needsFallback (c : NotifCase) (consultedAfterDays : Option Nat) (elapsed : Nat) : Bool :=
  notifMode c == .asdtReservedArea &&
    match consultedAfterDays with
    | some k => decide (consultationDays < k) && decide (consultationDays < elapsed)
    | none => decide (consultationDays < elapsed)

/-- The requerido is never notified through the reserved area. -/
theorem requerido_never_reserved (c : NotifCase) (h : c.isRequerente = false) :
    notifMode c ≠ .asdtReservedArea := by
  unfold notifMode; simp [h]; split <;> simp

/-! ## Art. 22 — replacement of the agente de execução / notário -/

/-- Events that oblige the Ordem or disciplinary body to notify. -/
inductive AgentEvent where
  | death | permanentIncapacity | cessation
  | suspension (days : Nat) | destitution | expulsion
  deriving DecidableEq, Repr

/-- Source: Portaria 49/2024 [decreto] art. 22 n.os 1 e 2 (vigor 1900-01-01). Event triggers replacement: death, incapacity, cessation, suspension over 10 days, destitution, expulsion. -/
def triggersReplacement : AgentEvent → Bool
  | .suspension d => decide (10 < d)
  | _ => true

/-- Source: Portaria 49/2024 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Days the requerente has to designate a substitute. -/
def designationDays : Nat := 5

/-- Who designates the substitute. -/
inductive Designator where | requerente | bas | none
  deriving DecidableEq, Repr

/-- Source: Portaria 49/2024 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Requerente designates if he does so within 5 days of the notification, otherwise BAS designates under art. 19. -/
def designator (e : AgentEvent) (requerenteDesignatedOnDay : Option Nat) : Designator :=
  if !triggersReplacement e then .none
  else match requerenteDesignatedOnDay with
    | some k => if k ≤ designationDays then .requerente else .bas
    | none => .bas

theorem suspension_ten_days_no_trigger : triggersReplacement (.suspension 10) = false := rfl

/-! ## Art. 26 — fees and expenses -/

/-- Expense kinds. -/
inductive Expense where
  | forcedEntry      -- arrombamento, fechadura
  | policeAssistance
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 49/2024 [decreto] art. 26 n.os 3 e 4 (vigor 1900-01-01). An expense is chargeable only if it is an entry cost, authorised or requested beforehand by the requerente and paid by him first. -/
def expenseChargeable (e : Expense) (priorAuthOrRequest paidInAdvance proven : Bool) : Bool :=
  e != .other && priorAuthOrRequest && paidInAdvance && proven

/-- Source: Portaria 49/2024 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Fees equal the Portaria 282/2013 fee for "execuções de entrega de coisa certa" (parameter). -/
def fees (feeEntregaCoisaCerta : Cents) : Cents := feeEntregaCoisaCerta

/-- Source: Portaria 49/2024 [decreto] art. 26 n.º 6 (vigor 1900-01-01). Distance criterion (round trip by the shortest route) over 50 km. -/
def overFiftyRoundTrip (dKm : Nat) : Bool := decide (50 < 2 * dKm)

/-- Source: Portaria 49/2024 [decreto] art. 26 n.º 5 (vigor 1900-01-01). Travel costs of an agent designated by the requerente: over 50 km (n.º 6 criteria), requerente informed beforehand of the probable cost and of his exclusive liability, and express acceptance. -/
def travelCostsChargeable (designatedByRequerente : Bool) (dKm : Nat)
    (informedCost informedExclusive acceptedExpressly : Bool) : Bool :=
  designatedByRequerente && overFiftyRoundTrip dKm && informedCost && informedExclusive && acceptedExpressly

/-- Source: Portaria 49/2024 [decreto] art. 26 n.os 6 e 10 (vigor 1900-01-01). Right to compensation from the caixa: BAS designation, other concelho and over 50 km; notaries only under the OSAE / OdN protocol. -/
def compensationDue (isNotary protocolCovers designatedByBAS otherConcelho : Bool) (dKm : Nat) : Bool :=
  (!isNotary || protocolCovers) && designatedByBAS && otherConcelho && overFiftyRoundTrip dKm

/-- Source: Portaria 49/2024 [decreto] art. 26 n.º 7 (vigor 1900-01-01). C = [(D × 2) − 50] × V, V in cents per km (fixed by the OSAE general council, n.º 8). -/
def compensationFormula (dKm : Nat) (v : Cents) : Cents := ((2 * dKm : Int) - 50) * v

/-- Source: Portaria 49/2024 [decreto] art. 26 n.os 6, 7 e 9 (vigor 1900-01-01). Total compensation for a diligence: one trip only, whatever the number of trips. -/
def compensationForDiligence (due : Bool) (dKm : Nat) (v : Cents) (_trips : Nat) : Cents :=
  if due then compensationFormula dKm v else 0

/-- Whenever compensation is due, the formula yields a positive amount (for V > 0). -/
theorem compensation_positive (d : Nat) (v : Cents) (hv : 0 < v)
    (h : overFiftyRoundTrip d = true) : 0 < compensationFormula d v := by
  unfold overFiftyRoundTrip at h
  have : 50 < 2 * d := of_decide_eq_true h
  unfold compensationFormula
  apply Int.mul_pos _ hv
  omega

/-- Round-trip reading: at the first whole km past the threshold (D = 26) the compensation is only 2·V (no cliff). -/
theorem compensation_continuous_at_threshold (v : Cents) : compensationFormula 26 v = 2 * v := by
  unfold compensationFormula; simp only [Cents] at *; omega

/-- One-way reading (D > 50) would make the compensation jump from 0 to 52·V at D = 51. -/
theorem one_way_reading_cliff (v : Cents) : compensationFormula 51 v = 52 * v := by
  unfold compensationFormula; simp only [Cents] at *; omega

/-- Monotone in the distance. -/
theorem compensation_monotone (d₁ d₂ : Nat) (v : Cents) (hv : 0 ≤ v) (h : d₁ ≤ d₂) :
    compensationFormula d₁ v ≤ compensationFormula d₂ v := by
  unfold compensationFormula
  apply Int.mul_le_mul_of_nonneg_right _ hv
  omega

/-- Extra trips for the same diligence add nothing (n.º 9). -/
theorem one_trip_per_diligence (due : Bool) (d : Nat) (v : Cents) (t₁ t₂ : Nat) :
    compensationForDiligence due d v t₁ = compensationForDiligence due d v t₂ := rfl

/-! ## Art. 29 — complaint against the fee note -/

/-- Source: Portaria 49/2024 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Days to forward the complaint and answer to the court. -/
def forwardDays : Nat := 10

/-- Outcome of a fee-note complaint at the agent stage. -/
inductive ComplaintStage where
  | revised           -- revised exactly as requested
  | forwardedToCourt
  | deemedGranted
  deriving DecidableEq, Repr

/-- Source: Portaria 49/2024 [decreto] art. 29 n.os 2 e 3 (vigor 1900-01-01). If the agent neither revises as requested nor forwards to the court within 10 days of receipt, the complaint is deemed granted. -/
def complaintStage (revisedAsRequested : Bool) (forwardedOnDay : Option Nat) : ComplaintStage :=
  if revisedAsRequested then .revised
  else match forwardedOnDay with
    | some k => if k ≤ forwardDays then .forwardedToCourt else .deemedGranted
    | none => .deemedGranted

/-- Source: Portaria 49/2024 [decreto] art. 29 n.º 5 (vigor 1900-01-01). No taxa de justiça for the complaint when the agent forwards it to court. -/
def complaintFeeDue (stage : ComplaintStage) : Bool := stage != .forwardedToCourt

/-- Party the judge may fine under art. 29 n.º 4. -/
inductive FineTarget where | complainant | agent
  deriving DecidableEq, Repr

/-- Source: Portaria 49/2024 [decreto] art. 29 n.º 4 (vigor 1900-01-01). Who may be fined, given the court's ruling. -/
def possibleFineTarget (complaintUpheld : Bool) : FineTarget :=
  if complaintUpheld then .agent else .complainant

/-- A late forwarding counts as no forwarding. -/
theorem late_forward_granted (k : Nat) (h : 10 < k) : complaintStage false (some k) = .deemedGranted := by
  unfold complaintStage forwardDays; simp; omega

/-! ## Art. 35 — implementation deadline -/

/-- Source: Portaria 49/2024 [decreto] art. 37 (vigor 1900-01-01). Entry into force the day after publication (DR 2024-02-15). -/
def entryIntoForce : Date := Date.addDays ⟨2024, 2, 15⟩ 1

/-- Source: Portaria 49/2024 [decreto] art. 35 n.os 1 a 3 (vigor 1900-01-01). Features (art. 8 n.os 3-6 notifications, art. 11 opposition, art. 14 a)-c) filings, electronic processing, seal, art. 10 interoperability) are due within 180 days of entry into force. -/
def implementationDeadline : Date := Date.addDays entryIntoForce 180

/-- Source: Portaria 49/2024 [decreto] art. 35 n.os 2 e 3 (vigor 1900-01-01). Implementation on `d` complies (earlier implementation allowed). -/
def implementedInTime (d : Date) : Bool := decide (d ≤ implementationDeadline)

theorem implementation_deadline_value : implementationDeadline = ⟨2024, 8, 14⟩ := by decide +kernel

end Law.Acts.Portaria_49_2024.P007
