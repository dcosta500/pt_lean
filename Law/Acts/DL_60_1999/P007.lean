import Law.Common

/-!
# DL 60/1999 (IMOPPI, successor of the CMOPP): transition of assets and staff, transitional regimes, councils

## Validity
DL 144/2007 art. 26 a) revoked DL 60/1999, statutes included, «com excepção do n.º 1 do artigo 5.º»,
from 2007-05-01 (art. 27). This module formalizes the text before the revocation; only art. 5 n.º 1
of the decree was kept. The DB has DL 144/2007 only as republished by DL 69/2011 [anexo3].

## Articles formalized
* decreto art. 3 (património: 90-day deadline for the asset list, transitional allocation regime until it is approved,
  approved list as title of acquisition, exemption of the transfer from taxas and emolumentos);
* decreto art. 4 (right of option for an individual labour contract: who holds it, 60-day window, effect on publication);
* decreto art. 5 (quadro especial transitório: who is integrated, places extinguished as they fall vacant, routing of
  staff returning from long leave, n.º 8 a) to c));
* decreto art. 8 (personnel regime enters into force 30 days after the three regulations are approved; 180-day drafting
  deadline from publication; public-service regime and CMOPP financial regime as transitional regimes);
* anexo art. 13 (CG: members appointed by the Minister, three-year renewable mandate);
* anexo art. 14 (CG: quarterly ordinary meetings, extraordinary meeting at the request of one third of the members,
  non-voting participants);
* anexo art. 15 (CF: three members, one vogal must be a revisor oficial de contas; three-year mandate with prorogation
  until replacement);
* anexo art. 17 (CCEOPP and CIFE: two-year designation, non-voting secretary);
* anexo art. 18 (commissions: quorum of half the members including the president or substitute, majority vote,
  invitation by the president or a quarter of the vogais, CA president without vote).

## Modelling choices and readings
* The decree's date of entry into force is not in the DB text of the batch (no vigência article among arts. 9-11 read
  this session); it is a parameter `entry`. The publication date 1999-03-02 is taken from the DB header of every
  article ("Série I-A de 1999-03-02").
* Day periods use `Date.addDays` (calendar days); the decree gives no counting rule.
* Year mandates use a local `addYears` that clamps 29 February to 28 February in a non-leap target year (a modelling
  choice).
* Art. 8 n.º 1: the three regulations (carreira, disciplinar, retributivo) may be approved on different dates; the regime
  starts 30 days after the *last* approval. If any is missing the regime has not started (`none`).
* Art. 14 n.º 3 "um terço dos seus membros" is `3 · requesters ≥ members`; art. 18 n.º 2 "pelo menos, metade" is
  `2 · present ≥ members`; art. 18 n.º 3 "pelo menos, um quarto dos vogais" is `4 · inviters ≥ vogais`.
  "Maioria de votos" (art. 18 n.º 2) is read as more votes in favour than against.
* Art. 5 n.º 8: "licença ... de duração superior a um ano" is counted in completed months (`> 12`). Whether the general
  law's conditions for b) are met is a `Bool` input.
* Facts left to the administration (approval of the list, whether a member was replaced, ROC status) are inputs.

## Notes (not findings)
* Art. 5 n.º 8 a) points to the window of art. 4 n.º 2, which runs from the start of the IMOPPI personnel regime; a
  returning official who asks to come back after that window closed can only fall under b) or c)
  (`art5_n8_after_window_not_imoppi`). This follows from the text and is not an inconsistency.
* Art. 15 n.º 2: a CF member keeps functioning after the three-year term until replaced, so the term alone never ends
  functions (`cfInFunctions` ignores the term).
* Art. 18 n.º 2: with an even number of members exactly half present (with the president or substitute) is a quorum
  (`art18_half_boundary`); a tie never passes (`art18_tie_fails`).

## Findings
None.

## Left out
Purely organisational content: composition lists of art. 13 n.º 1 and art. 17 n.º 2, powers of art. 14 n.º 1, the
registration duty of art. 3 n.º 4, and the amounts of senhas de presença and remunerations (left to despachos).
-/

namespace Law.Acts.DL_60_1999.P007

open Law

/-- Add `k` years, clamping 29 February to 28 February in a non-leap target year (modelling choice). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  if t.m = 2 ∧ t.d = 29 ∧ !Date.isLeap y then ⟨y, 2, 28⟩ else ⟨y, t.m, t.d⟩

/-- Publication date of DL 60/1999, from the DB header "Série I-A de 1999-03-02". -/
def publication : Date := ⟨1999, 3, 2⟩

/-! ## Art. 3 — Património -/

/-- Source: DL 60/1999 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Deadline to submit the list of the initial assets:
90 days from the decree's entry into force. -/
def assetListDeadline (entry : Date) : Date := Date.addDays entry 90

/-- Source: DL 60/1999 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Until the list is approved, the allocation regime of the
assets used by the CMOPP stays in force. -/
def cmoppAllocationRegimeApplies (listApproval : Option Date) (today : Date) : Bool :=
  match listApproval with
  | none => true
  | some a => decide (today < a)

/-- Source: DL 60/1999 [decreto] art. 3 n.º 5 (vigor 1900-01-01). The list of n.º 2, once approved, is sufficient title of
acquisition (including for registration) for assets integrated by force of the decree. -/
def sufficientTitle (integratedByDecree listApproved : Bool) : Bool :=
  integratedByDecree && listApproved

/-- Source: DL 60/1999 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Acts transferring assets under art. 3 are exempt from any
taxas and emolumentos; other acts pay the ordinary amount. -/
def transferCharge (underArt3 : Bool) (ordinary : Cents) : Cents :=
  if underArt3 then 0 else ordinary

/-! ## Art. 8 — Regimes transitórios -/

/-- Source: DL 60/1999 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The career, disciplinary and pay regulations must be
drafted within at most 180 days of the decree's publication. -/
def regulationsDeadline : Date := Date.addDays publication 180

/-- Approval dates of the three regulations named in art. 8 n.º 1. -/
structure Regulations where
  carreira : Option Date
  disciplinar : Option Date
  retributivo : Option Date

def laterDate (a b : Date) : Date := if a ≤ b then b else a

/-- Source: DL 60/1999 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The IMOPPI personnel regime enters into force 30 days
after the approval of the regulations (the last of the three); none while any is unapproved. -/
def personnelRegimeStart (r : Regulations) : Option Date :=
  match r.carreira, r.disciplinar, r.retributivo with
  | some a, some b, some c => some (Date.addDays (laterDate (laterDate a b) c) 30)
  | _, _, _ => none

/-- Source: DL 60/1999 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Until the IMOPPI personnel regime enters into force, the
public-service regime stays in force. -/
def publicServiceRegimeApplies (r : Regulations) (today : Date) : Bool :=
  match personnelRegimeStart r with
  | none => true
  | some s => decide (today < s)

/-- Source: DL 60/1999 [decreto] art. 8 n.º 5 (vigor 1900-01-01). The IMOPPI financial management follows the CMOPP regime
until 30 days after the personnel regime of n.º 1 enters into force. -/
def cmoppFinancialRegimeApplies (r : Regulations) (today : Date) : Bool :=
  match personnelRegimeStart r with
  | none => true
  | some s => decide (today < Date.addDays s 30)

/-- Source: DL 60/1999 [decreto] art. 8 n.º 3 (vigor 1900-01-01). The CMOPP organic structure stays in force until the
IMOPPI internal regulations are approved. -/
def cmoppOrganicsApplies (internalRegsApproved : Bool) : Bool := !internalRegsApproved

/-- Source: DL 60/1999 [decreto] art. 8 n.º 4 (vigor 1900-01-01). The specialised commissions of DL 99/88 art. 8 n.º 1 a)
and b) remain in office until the decree-law on access to the construction activity enters into force. -/
def oldCommissionsInOffice (newAccessRegimeStart : Option Date) (today : Date) : Bool :=
  match newAccessRegimeStart with
  | none => true
  | some s => decide (today < s)

/-! ## Art. 4 — Opção pelo contrato individual de trabalho -/

/-- Status of a person at the CMOPP. -/
inductive CmoppStatus | quadro | requisicao | destacamento | other
  deriving DecidableEq, Repr

/-- Source: DL 60/1999 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Holders of the right to opt for an individual labour
contract with the IMOPPI: officials of the CMOPP quadro and those serving there on requisição or destacamento. -/
def hasOptionRight : CmoppStatus → Bool
  | .quadro | .requisicao | .destacamento => true
  | .other => false

/-- Source: DL 60/1999 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Last day of the option window: 60 days from the entry
into force of the IMOPPI personnel regime (art. 8 n.º 1). -/
def optionDeadline (r : Regulations) : Option Date :=
  (personnelRegimeStart r).map (fun s => Date.addDays s 60)

/-- Source: DL 60/1999 [decreto] art. 4 n.º 2 (vigor 1900-01-01). An option is validly exercised by a right-holder within
the window (on or after the regime start, up to the deadline). -/
def validOption (st : CmoppStatus) (r : Regulations) (optedOn : Option Date) : Bool :=
  match personnelRegimeStart r, optedOn with
  | some s, some d => hasOptionRight st && decide (s ≤ d) && decide (d ≤ Date.addDays s 60)
  | _, _ => false

/-- Source: DL 60/1999 [decreto] art. 4 n.º 3 (vigor 1900-01-01). For an official who opted, the end of the public-service
bond takes effect on the publication of the notice in the Diário da República. -/
def bondEnds (opted : Bool) (noticePublished : Option Date) : Option Date :=
  if opted then noticePublished else none

/-! ## Art. 5 — Quadro especial transitório -/

inductive Destination | imoppiContract | quadroTransitorio | dgap | none
  deriving DecidableEq, Repr

/-- Source: DL 60/1999 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Right-holders of art. 4 who do not validly opt within the
art. 4 window are bound to the quadro especial transitório; those who opt go to the IMOPPI under contract. -/
def destination (st : CmoppStatus) (r : Regulations) (optedOn : Option Date) : Destination :=
  if !hasOptionRight st then .none
  else if validOption st r optedOn then .imoppiContract
  else .quadroTransitorio

/-- Source: DL 60/1999 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Places of the quadro: as many as the officials integrated;
each place is extinguished when it falls vacant. -/
def placesRemaining (integrated vacated : Nat) : Nat := integrated - vacated

/-- Source: DL 60/1999 [decreto] art. 5 n.º 8 (vigor 1900-01-01). Officials of the extinct CMOPP on unlimited leave, or on
unpaid leave longer than one year, who ask to return: a) IMOPPI if they definitively opt for a contract within the art. 4
n.º 2 window; b) quadro transitório with requisição by the IMOPPI under the general law's conditions; c) DGAP otherwise. -/
def returningDestination (unlimitedLeave : Bool) (unpaidLeaveMonths : Nat) (requestsReturn : Bool)
    (st : CmoppStatus) (r : Regulations) (optedOn : Option Date) (generalLawConditions : Bool) : Destination :=
  if !(requestsReturn && (unlimitedLeave || 12 < unpaidLeaveMonths)) then .none
  else if validOption st r optedOn then .imoppiContract
  else if generalLawConditions then .quadroTransitorio
  else .dgap

/-! ## Anexo art. 13 and 14 — Conselho geral (CG) -/

/-- Members of the CG by alínea of art. 13 n.º 1. -/
inductive CgMember | csopt | lnec | ipq | jae | anmp | consumers | publicServices | associations
  deriving DecidableEq, Repr

/-- Source: DL 60/1999 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Members of alíneas e) to h) are designated by the Minister
on proposal of the represented entities; a) to d) sit by office. -/
def designatedByMinister : CgMember → Bool
  | .anmp | .consumers | .publicServices | .associations => true
  | _ => false

/-- Source: DL 60/1999 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The mandate of appointed members is three years,
renewable: end date of a mandate started on `start` (none for ex officio members). -/
def cgMandateEnd (m : CgMember) (start : Date) : Option Date :=
  if designatedByMinister m then some (addYears start 3) else none

/-- Source: DL 60/1999 [anexo] art. 14 n.º 3 (vigor 1900-01-01). The CG meets ordinarily once per quarter, and
extraordinarily when convened by its president on his own initiative or at the request of one third of its members. -/
def cgExtraordinaryMeeting (presidentInitiative : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || decide (members ≤ 3 * requesters)

/-- Source: DL 60/1999 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Ordinary meetings due in a year: one per quarter. -/
def cgOrdinaryMeetingsPerYear : Nat := 4

/-- Participants at a CG meeting. -/
inductive CgParticipant | member | caPresident | caMember | invited
  deriving DecidableEq, Repr

/-- Source: DL 60/1999 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The CA president (and the CA members accompanying him)
take part without vote; per n.º 4 invited entities also take part without vote. -/
def cgVotes : CgParticipant → Bool
  | .member => true
  | _ => false

/-! ## Anexo art. 15 — Comissão de fiscalização (CF) -/

/-- Source: DL 60/1999 [anexo] art. 15 n.º 1 (vigor 1900-01-01). The CF has three members, a president and two vogais, one
of whom must be a revisor oficial de contas: `vogalIsRoc` lists the two vogais. -/
def cfValid (members : Nat) (vogalIsRoc : List Bool) : Bool :=
  members == 3 && vogalIsRoc.length == 2 && vogalIsRoc.any id

/-- Source: DL 60/1999 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Three-year renewable mandate. -/
def cfMandateEnd (start : Date) : Date := addYears start 3

/-- Source: DL 60/1999 [anexo] art. 15 n.º 2 (vigor 1900-01-01). A CF member keeps exercising functions after the mandate
ends, until effective replacement or declaration of cessation of functions. -/
def cfInFunctions (replacedOrCeased : Bool) : Bool := !replacedOrCeased

/-- Source: DL 60/1999 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Whether the term has run out (relevant only for renewal,
not for functioning). -/
def cfTermExpired (start today : Date) : Bool := decide (cfMandateEnd start ≤ today)

/-! ## Anexo art. 17 and 18 — Comissões técnicas especializadas -/

/-- Source: DL 60/1999 [anexo] art. 17 n.º 5 (vigor 1900-01-01). Members and substitutes are designated for two years. -/
def commissionTermEnd (start : Date) : Date := addYears start 2

/-- Participants at a commission meeting. -/
inductive CommParticipant | president | vogal | substitute | secretary | caPresident | invited
  deriving DecidableEq, Repr

/-- Source: DL 60/1999 [anexo] art. 17 n.º 6 (vigor 1900-01-01). The secretary has no vote; per art. 18 n.º 3 and n.º 4 the
invited persons and the CA president have no vote either. -/
def commissionVotes : CommParticipant → Bool
  | .president | .vogal | .substitute => true
  | _ => false

/-- Source: DL 60/1999 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Quorum: at least half of the members present, including
the president or, in his absence, his substitute. -/
def commissionQuorum (members present : Nat) (presidentOrSubstitutePresent : Bool) : Bool :=
  decide (members ≤ 2 * present) && presidentOrSubstitutePresent

/-- Source: DL 60/1999 [anexo] art. 18 n.º 2 (vigor 1900-01-01). A deliberation is valid when taken with quorum and by
majority of votes (read: more in favour than against). -/
def commissionDeliberationPasses (members present : Nat) (presidentOrSubstitutePresent : Bool)
    (favour against : Nat) : Bool :=
  commissionQuorum members present presidentOrSubstitutePresent && decide (against < favour)

/-- Source: DL 60/1999 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Outside persons and IMOPPI staff may attend, without vote,
when invited by the president or by at least a quarter of the vogais. -/
def attendanceInvited (byPresident : Bool) (inviters vogais : Nat) : Bool :=
  byPresident || (decide (0 < inviters) && decide (vogais ≤ 4 * inviters))

/-! ## Theorems -/

/-- The 180-day drafting deadline of art. 8 n.º 1 falls on 1999-08-29. -/
theorem regulationsDeadline_value : regulationsDeadline = ⟨1999, 8, 29⟩ := by decide +kernel

/-- Art. 4 / art. 8: no option can be valid before all three regulations are approved. -/
theorem art4_no_option_without_regulations (st : CmoppStatus) (d : Option Date)
    (r : Regulations) (h : personnelRegimeStart r = none) : validOption st r d = false := by
  unfold validOption; rw [h]

/-- Art. 4 / art. 5 n.º 1: every right-holder ends either under an IMOPPI contract or in the quadro transitório;
nobody holding the right is left without a destination. -/
theorem art5_total (st : CmoppStatus) (r : Regulations) (d : Option Date) (h : hasOptionRight st = true) :
    destination st r d = .imoppiContract ∨ destination st r d = .quadroTransitorio := by
  unfold destination; cases validOption st r d <;> simp [h]

/-- Art. 5 n.º 3: places only decrease as they fall vacant and never exceed the number integrated. -/
theorem art5_places_monotone (n k k' : Nat) (h : k ≤ k') :
    placesRemaining n k' ≤ placesRemaining n k ∧ placesRemaining n k ≤ n := by
  unfold placesRemaining; omega

/-- Art. 5 n.º 8: unpaid leave of exactly one year does not trigger the rule ("superior a um ano"). -/
theorem art5_n8_one_year_excluded (st : CmoppStatus) (r : Regulations) (d : Option Date) (g : Bool) :
    returningDestination false 12 true st r d g = .none := by
  simp [returningDestination]

/-- Art. 5 n.º 8 a): an official who opts after the art. 4 n.º 2 window has closed cannot go to the IMOPPI. -/
theorem art5_n8_after_window_not_imoppi (st : CmoppStatus) (r : Regulations) (s d : Date) (g : Bool)
    (hs : personnelRegimeStart r = some s) (hd : ¬ d ≤ Date.addDays s 60) :
    returningDestination true 0 true st r (some d) g ≠ .imoppiContract := by
  have hv : validOption st r (some d) = false := by
    unfold validOption; rw [hs]; simp [hd]
  simp only [returningDestination, hv]
  cases g <;> simp

/-- Art. 14 n.º 3: one third of the members always suffices, and fewer than one third never does without the
president's initiative. -/
theorem art14_one_third (req m : Nat) :
    cgExtraordinaryMeeting false req m = true ↔ m ≤ 3 * req := by
  simp [cgExtraordinaryMeeting]

/-- Art. 15 n.º 1: a CF of three with no ROC among the vogais is invalid. -/
theorem art15_roc_required : cfValid 3 [false, false] = false := by decide

/-- Art. 18 n.º 2: without the president or substitute there is never a quorum, however many members attend. -/
theorem art18_president_needed (m p : Nat) : commissionQuorum m p false = false := by
  simp [commissionQuorum]

/-- Art. 18 n.º 2: exactly half of an even-sized commission (with the president) is a quorum; one fewer is not. -/
theorem art18_half_boundary (k : Nat) (hk : 0 < k) :
    commissionQuorum (2 * k) k true = true ∧ commissionQuorum (2 * k) (k - 1) true = false := by
  simp [commissionQuorum]; omega

/-- Art. 18 n.º 2: a tie never passes. -/
theorem art18_tie_fails (m p v : Nat) (b : Bool) : commissionDeliberationPasses m p b v v = false := by
  simp [commissionDeliberationPasses]

end Law.Acts.DL_60_1999.P007
