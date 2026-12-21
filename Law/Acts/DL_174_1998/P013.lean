import Law.Common
import Law.Majorias.Votes
import Law.Prazos.Counting

/-!
# DL 174/1998 (Estatuto da Ordem dos Economistas, annex), batch 013: membership, organs, meetings, elections

## Articles formalized
* art. 13 (honorary members), art. 17 (congress), art. 19 (terms of office),
* general assembly: art. 21 (composition), art. 25 (meetings), art. 26 (notice), art. 27 (quorum),
  art. 28 (majorities),
* general council: art. 39 (meetings, quorum, voting), art. 40 (notice),
* council of the profession: art. 41 (composition), art. 43 (standing committee), art. 44 (meetings),
  art. 45 (notice), art. 46 (quorum and voting),
* art. 50 (notice of the disciplinary committee), art. 60 (regional assemblies), art. 68 (fees),
* elections: art. 72 (electoral capacity), art. 73 (d'Hondt / simple majority), art. 74 (election period),
  art. 75 (notice), art. 76 (electoral rolls), art. 77 (lists).

## Modelling choices and readings
* Periods in "dias" are naturals counted by the caller from the stated trigger; no working-day calendar (the text
  says only "dias"). "Antecedência mínima de N dias" = notice days ≥ N; "no prazo máximo de N dias" = elapsed ≤ N.
  Election-timeline periods (arts. 75 to 77) are counted in days before the election day.
* "Mais de seis meses" (arts. 21, 72 n.º 1) is: inscription date + 6 months (`Law.Prazos.addMonths`) strictly
  before the reference date.
* "Metade" (art. 27) is read as at least half (2·p ≥ N); "maioria absoluta"/"maioria do número legal" (arts. 39
  n.º 6, 46) as 2·p > N. "Pluralidade de votos" is `Votes.plurality` (yes > no). "Maioria de dois terços dos votos
  dos membros presentes" (art. 28 n.º 2) is read on the members present (`Votes.twoThirdsPresent`); art. 43 n.º 4
  ("dois terços dos membros do conselho") is read on all members of the council.
* Art. 17: "com frequência não inferior a dois anos" is ambiguous: R1 (intended) at least once every two years
  (interval ≤ 24 months), R2 (literal "period not less than two years") interval ≥ 24 months. Both are encoded;
  `congress_readings_agree_iff` shows they coincide only at exactly 24 months. Kept as a drafting note.
* Art. 19 n.º 1: "reeleição até um total de dois mandatos" is read per person and per organ, counting all
  mandates (the text does not say "consecutivos").
* Art. 41 d): "Por um mínimo de economistas até um terço do universo do conselho" is read as a cap only
  (3·d ≤ total, the total including d itself); "mínimo" gives no number. Drafting note.
* Art. 44 n.º 2 b) says "convocação" by 20 % of members, while n.º 4 speaks of a "requerimento" the bastonário
  must act on within 30 days; read as a request. Art. 76 n.º 1 "45 dias antes" is read as at least 45 days before.
* Art. 73: d'Hondt ties are given to the lower list index (the statute does not settle ties); a simple-majority
  tie yields no winner (`none`).
* Art. 68 n.º 1: the 50 % is exact in the `Cents × Rate` unit (10⁻⁵ cent); the statute does not round.
* Facts left to judgment (requests "fundamentados", dispensation "pressupostos") are `Bool` inputs.
* Cross-references read from the DB in this session: art. 22 (letters a) to p) of the general assembly's
  competence, numbers of elected members in d) and e)), art. 42 (letters of the council of the profession's
  competence), art. 87 n.º 4 (8-day convocation of the general council), all cited on the definitions using them.

## Findings
None.

## Notes (not findings)
* Art. 39 n.º 4, in the 1998 wording that the DB prints: «Nos casos previstos nas alíneas b) e d) do
  n.º 2 do presente artigo, o presidente deve convocar o conselho geral no prazo máximo de 15 dias».
  It leaves out the request of the conselho fiscalizador de contas (n.º 2 c)), while every requested
  meeting of the general assembly (art. 25 n.º 4) and of the council of the profession (art. 44
  n.º 4) has a deadline (`cg_cfc_request_no_deadline` covers the first two organs). It was listed as
  a finding and is withdrawn, because this wording was replaced: by Lei 101/2015 [decreto] art. 2
  the Estatuto «passa a ter a redação constante do anexo I à presente lei», where art. 39 is about
  the conselho fiscal. In the new Estatuto, art. 32 b) i) and c), a meeting asked for by any
  national organ takes place «no prazo máximo de 15 dias». The same law replaced the wording of the
  other articles of this batch.
* Art. 27 n.º 1 measures the first-call quorum on all "membros efectivos no pleno gozo dos seus direitos", while
  art. 21 limits the assembly to efectivos with more than six months; the base is larger than the assembly, but
  n.º 2 (any number after one hour) makes this harmless except for meetings under n.º 3.
* Art. 28 n.º 2 puts letter f) (annual report and accounts, which art. 25 n.º 1 makes the ordinary Q1 business)
  under the two-thirds majority (`accounts_need_two_thirds`).
* Art. 42 l) gives appeals from the electoral desks to the council of the profession, while art. 87 n.º 3 sends
  them to the general council; neither article is in this batch, so this is only flagged for the reviewer.
* Art. 76: posting the rolls at ≥ 45 days and allowing 15 days of complaints always closes the complaint window no
  later than the list deadline of art. 77 n.º 2 (`claims_close_by_list_deadline`).

## Left out
Art. 39 n.º 5 (cooption of two secretaries: organisational), art. 43 n.º 3 (optional advisers), art. 77 n.ºs 4, 5
only as `Bool` completeness flags; the identity of "os dois jornais diários mais lidos" is an input.
-/

namespace Law.Acts.DL_174_1998.P013

open Law Law.Majorias.Votes

/-! ## Membership and terms -/

/-- Source: DL 174/1998 [anexo] art. 13 (vigor 1900-01-01). A proposal to grant (or withdraw) honorary membership
comes from the direcção or from at least 50 effective members. -/
def honoraryProposalValid (byDireccao : Bool) (proposingEfectivos : Nat) : Bool :=
  byDireccao || 50 ≤ proposingEfectivos

/-- Source: DL 174/1998 [anexo] art. 13 (vigor 1900-01-01). Acquisition and loss of honorary membership: a valid
proposal plus a general-assembly deliberation (not listed in art. 22 f) to o), hence plurality, art. 28 n.º 1). -/
def honoraryChange (byDireccao : Bool) (proposingEfectivos yes no : Nat) : Prop :=
  honoraryProposalValid byDireccao proposingEfectivos = true ∧ plurality yes no

/-- Source: DL 174/1998 [anexo] art. 17 (vigor 1900-01-01). Reading R1: a congress at least every two years
(months since the previous congress ≤ 24). -/
def congressOnTimeR1 (monthsSinceLast : Nat) : Prop := monthsSinceLast ≤ 24

/-- Source: DL 174/1998 [anexo] art. 17 (vigor 1900-01-01). Reading R2 (literal "frequência não inferior a dois
anos"): consecutive congresses at least 24 months apart. -/
def congressOnTimeR2 (monthsSinceLast : Nat) : Prop := 24 ≤ monthsSinceLast

theorem congress_readings_agree_iff (m : Nat) : (congressOnTimeR1 m ↔ congressOnTimeR2 m) ↔ m = 24 := by
  unfold congressOnTimeR1 congressOnTimeR2; omega

/-- Source: DL 174/1998 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Term of elected organs: three years. -/
def mandateYears : Nat := 3

/-- Source: DL 174/1998 [anexo] art. 19 n.º 1 (vigor 1900-01-01). A person may be (re)elected to an organ only if
they have served fewer than two mandates in it ("até um total de dois mandatos"). -/
def mayStandAgain (mandatesServed : Nat) : Bool := mandatesServed < 2

/-- Source: DL 174/1998 [anexo] art. 19 n.ºs 1, 2 (vigor 1900-01-01). A mandate starting in year `y` runs from
1 January of `y` to 31 December of `y + 2`. -/
def mandateStart (y : Nat) : Date := ⟨y, 1, 1⟩
def mandateEnd (y : Nat) : Date := ⟨y + mandateYears - 1, 12, 31⟩

/-- At most six years in the same organ. -/
theorem max_tenure_six_years (k : Nat) (h : mayStandAgain k = true) : (k + 1) * mandateYears ≤ 6 := by
  simp [mayStandAgain] at h; unfold mandateYears; omega

/-- An effective or other member, as far as arts. 21 and 72 need. -/
structure Member where
  efectivo : Bool
  inscribed : Date
  fullRights : Bool
  deriving Repr

/-- Source: DL 174/1998 [anexo] art. 21 (vigor 1900-01-01). Members of the general assembly: effective members
with more than six months, in full enjoyment of their rights. -/
def agMember (m : Member) (today : Date) : Bool :=
  m.efectivo && m.fullRights && decide (Law.Prazos.addMonths m.inscribed 6 < today)

/-- Source: DL 174/1998 [anexo] art. 72 n.º 1 (vigor 1900-01-01). Active and passive electoral capacity: effective
members inscribed for more than six months, in full enjoyment of their rights. -/
def electoralCapacity (m : Member) (today : Date) : Bool :=
  m.efectivo && m.fullRights && decide (Law.Prazos.addMonths m.inscribed 6 < today)

/-- Arts. 21 and 72 n.º 1 coincide: every assembly member can vote and stand, and conversely. -/
theorem ag_member_iff_capacity (m : Member) (t : Date) : agMember m t = electoralCapacity m t := rfl

/-- Six months inscribed is not enough: one more day is needed. -/
theorem six_months_exact_not_enough :
    electoralCapacity ⟨true, ⟨2024, 1, 15⟩, true⟩ ⟨2024, 7, 15⟩ = false ∧
    electoralCapacity ⟨true, ⟨2024, 1, 15⟩, true⟩ ⟨2024, 7, 16⟩ = true := by decide

/-- Elective organs (arts. 22, 73). -/
inductive Organ
  | mesaAG | direccao | cfc | conselhoGeral | cdp | mesaRegional | secretariadoRegional
  deriving DecidableEq, Repr

/-- Source: DL 174/1998 [anexo] art. 72 n.º 2 (vigor 1900-01-01). A candidate on the list for the direcção or a
regional secretariat may not be on the list for any other organ. -/
def candidaciesOK (organs : List Organ) : Bool :=
  if organs.contains .direccao || organs.contains .secretariadoRegional then organs.length ≤ 1 else true

theorem direccao_and_cg_incompatible : candidaciesOK [.direccao, .conselhoGeral] = false := by decide
theorem cg_and_cdp_compatible : candidaciesOK [.conselhoGeral, .cdp] = true := by decide

/-! ## General assembly -/

/-- Letters of art. 22 (competence of the general assembly), read from the DB.
Source: DL 174/1998 [anexo] art. 22 (vigor 1900-01-01). -/
inductive Art22
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p
  deriving DecidableEq, Repr

/-- Source: DL 174/1998 [anexo] art. 28 n.ºs 1, 2 (vigor 1900-01-01). Letters f) to o) of art. 22 need two thirds
of the votes of members present; everything else plurality of the members present. -/
def agTwoThirds : Art22 → Bool
  | .f | .g | .h | .i | .j | .l | .m | .n | .o => true
  | _ => false

/-- Source: DL 174/1998 [anexo] art. 28 n.ºs 1, 2 (vigor 1900-01-01). Whether a general-assembly motion passes. -/
def agPasses (s : Art22) (present yes no : Nat) : Prop :=
  if agTwoThirds s then twoThirdsPresent present yes else plurality yes no

instance (s : Art22) (p y n : Nat) : Decidable (agPasses s p y n) := by
  unfold agPasses twoThirdsPresent plurality; split <;> infer_instance

/-- The annual report and accounts (art. 22 f)), ordinary Q1 business, need two thirds: 60 of 100 present fail. -/
theorem accounts_need_two_thirds : ¬ agPasses .f 100 60 40 ∧ agPasses .a 100 60 40 := by decide

/-- Electing the organs (a) to e)) and approving symbols (p)) is plurality; f) to o) never pass on plurality alone
when ≤ two thirds of those present vote yes. -/
theorem elections_plurality (s : Art22) (h : s = .a ∨ s = .b ∨ s = .c ∨ s = .d ∨ s = .e ∨ s = .p)
    (p y n : Nat) : agPasses s p y n ↔ y > n := by
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [agPasses, agTwoThirds, plurality]

/-- Source: DL 174/1998 [anexo] art. 25 n.º 1 (vigor 1900-01-01). Ordinary meetings: in Q1 (months 1–3) for the
accounts (art. 22 f)); for elections (art. 22 a) to e)) in Q4 of the year preceding the start of the mandates. -/
def agOrdinaryAccountsOK (meeting : Date) : Bool := 1 ≤ meeting.m && meeting.m ≤ 3
def agOrdinaryElectionOK (meeting : Date) (mandateStartYear : Nat) : Bool :=
  meeting.y + 1 == mandateStartYear && 10 ≤ meeting.m && meeting.m ≤ 12

/-- Who triggers an extraordinary general assembly. -/
inductive AGTrigger
  | presidenteMesa | direccao | conselhoGeral | members (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 174/1998 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Valid triggers; a members' request needs ≥ 100. -/
def agTriggerValid : AGTrigger → Bool
  | .members n => 100 ≤ n
  | _ => true

/-- Source: DL 174/1998 [anexo] art. 25 n.º 3 (vigor 1900-01-01). A request (not needed when the president acts
on his own) must be reasoned, in writing, addressed to the president of the desk and state the agenda. -/
def agRequestFormOK (t : AGTrigger) (reasoned written toPresident agenda : Bool) : Bool :=
  match t with
  | .presidenteMesa => true
  | _ => reasoned && written && toPresident && agenda

/-- Source: DL 174/1998 [anexo] art. 25 n.º 4 (vigor 1900-01-01). Deadline (days from receipt) for the president
to convene: 30 days for requests under b), c), d). -/
def agConveneDeadline : AGTrigger → Option Nat
  | .presidenteMesa => none
  | _ => some 30

/-- Source: DL 174/1998 [anexo] art. 26 (vigor 1900-01-01). Notice: announcements in the two most-read national
daily newspapers, at least 15 days in advance. -/
def agNoticeOK (inBothMostReadDailies : Bool) (noticeDays : Nat) : Bool :=
  inBothMostReadDailies && 15 ≤ noticeDays

/-- Source: DL 174/1998 [anexo] art. 27 n.ºs 1 to 3 (vigor 1900-01-01). Whether a general assembly may start:
at the time set with at least half of the effective members in full rights (n.º 1); one hour later with any number
(n.º 2); but a members-requested meeting (art. 25 n.º 2 d)) never without half of the requesters (n.º 3). -/
def agMayStart (t : AGTrigger) (efectivosFull present presentRequesters minutesLate : Nat) : Bool :=
  let general := 2 * present ≥ efectivosFull || 60 ≤ minutesLate
  match t with
  | .members n => general && 2 * presentRequesters ≥ n
  | _ => general

/-- The one-hour fallback does not save a members-requested meeting: with 100 requesters, 49 of them present,
it never starts, even with the whole membership in the room. -/
theorem requested_meeting_needs_requesters (E late : Nat) :
    agMayStart (.members 100) E E 49 late = false := by
  simp [agMayStart]

/-- For other triggers, after one hour any attendance suffices. -/
theorem second_call_any (E p r : Nat) : agMayStart .direccao E p r 60 = true := by
  simp [agMayStart]

/-! ## General council -/

/-- Who triggers an extraordinary general council. `members k` = k of the council's `total` members. -/
inductive CGTrigger
  | bastonario | direccao | cfc | members (k : Nat) | art87
  deriving DecidableEq, Repr

/-- Source: DL 174/1998 [anexo] art. 39 n.º 1 (vigor 1900-01-01). Ordinary meeting in Q4, except for the plan and
budget of the first exercise of a mandate, in Q1 of the mandate. -/
def cgOrdinaryOK (firstExercisePlan : Bool) (meeting : Date) (mandateStartYear : Nat) : Bool :=
  if firstExercisePlan then meeting.y == mandateStartYear && 1 ≤ meeting.m && meeting.m ≤ 3
  else 10 ≤ meeting.m && meeting.m ≤ 12

/-- Source: DL 174/1998 [anexo] art. 39 n.º 2 (vigor 1900-01-01). Valid extraordinary triggers; a members'
request needs at least 20 % of the council's members. -/
def cgTriggerValid (total : Nat) : CGTrigger → Bool
  | .members k => total ≤ 5 * k
  | _ => true

/-- Source: DL 174/1998 [anexo] art. 87 n.º 4 (vigor 1900-01-01). For an electoral appeal the general council is
convened by its president within the following eight days. -/
def art87ConveneDays : Nat := 8

/-- Source: DL 174/1998 [anexo] art. 39 n.ºs 2, 4 (vigor 1900-01-01). Convening deadline: 15 days after receipt for
requests under b) (direcção) and d) (20 % of members); 8 days in the art. 87 n.º 4 case; none otherwise. -/
def cgConveneDeadline : CGTrigger → Option Nat
  | .direccao => some 15
  | .members _ => some 15
  | .art87 => some art87ConveneDays
  | .bastonario => none
  | .cfc => none

/-- Source: DL 174/1998 [anexo] art. 39 n.º 3 (vigor 1900-01-01). Form of requests (b) to d)): reasoned, in
writing, to the bastonário, with agenda. -/
def cgRequestFormOK (t : CGTrigger) (reasoned written toBastonario agenda : Bool) : Bool :=
  match t with
  | .direccao | .cfc | .members _ => reasoned && written && toBastonario && agenda
  | _ => true

/-- Source: DL 174/1998 [anexo] art. 39 n.ºs 6, 7 (vigor 1900-01-01). Quorum: majority of the legal number of
members; deliberations by plurality; other effective members of the Order may attend without voting. -/
def cgQuorum (legal present : Nat) : Prop := 2 * present > legal
def cgPasses (legal present yes no : Nat) : Prop := cgQuorum legal present ∧ plurality yes no

/-- Every requested meeting of the general assembly and of the council of the profession has a convening
deadline. -/
def isRequestAG : AGTrigger → Bool
  | .presidenteMesa => false
  | _ => true

/-- Not a finding, because Lei 101/2015 art. 2 replaced this wording. Of the requests to the general
council, only the one by the conselho fiscalizador de contas has no convening deadline, while every
requested general assembly has one (art. 25 n.º 4). -/
theorem cg_cfc_request_no_deadline :
    cgConveneDeadline .cfc = none ∧ cgTriggerValid 30 .cfc = true ∧
    cgConveneDeadline .direccao = some 15 ∧ (∀ k, cgConveneDeadline (.members k) = some 15) ∧
    (∀ t, isRequestAG t = true → agConveneDeadline t = some 30) := by
  refine ⟨rfl, rfl, rfl, fun _ => rfl, ?_⟩
  intro t h; cases t <;> simp_all [isRequestAG, agConveneDeadline]

/-- Source: DL 174/1998 [anexo] art. 40 (vigor 1900-01-01). Notice of the general council: registered letter to
each member, at least eight days in advance, posted at the head office and regional delegations. -/
def cgNoticeOK (registeredLetterToEach posted : Bool) (noticeDays : Nat) : Bool :=
  registeredLetterToEach && posted && 8 ≤ noticeDays

/-! ## Council of the profession -/

/-- Composition counts of the council of the profession (art. 41): the bastonário plus groups b) to e). -/
structure CPComposition where
  universities : Nat   -- b) one per university/school granting the economics degree
  associations : Nat   -- c) one per professional association of economists
  appointed : Nat      -- d) appointed by the direcção
  colleges : Nat       -- e) one per specialty college
  deriving Repr

def CPComposition.total (c : CPComposition) : Nat :=
  1 + c.universities + c.associations + c.appointed + c.colleges

/-- Source: DL 174/1998 [anexo] art. 41 (vigor 1900-01-01). The appointed economists (d)) may be at most one third
of the council's whole membership, which includes themselves. -/
def cpCompositionOK (c : CPComposition) : Prop := 3 * c.appointed ≤ c.total

/-- The circular cap of art. 41 d) amounts to: twice the appointees ≤ the other members. -/
theorem cp_cap_explicit (c : CPComposition) :
    cpCompositionOK c ↔ 2 * c.appointed ≤ 1 + c.universities + c.associations + c.colleges := by
  unfold cpCompositionOK CPComposition.total; omega

/-- Letters of art. 42 (competence of the council of the profession), read from the DB.
Source: DL 174/1998 [anexo] art. 42 (vigor 1900-01-01). -/
inductive Art42
  | a | b | c | d | e | f | g | h | i | j | l | m
  deriving DecidableEq, Repr

/-- Source: DL 174/1998 [anexo] art. 43 n.º 1 (vigor 1900-01-01). Competences delegated in the standing committee:
art. 42 c), d), g), h). -/
def delegatedToStanding : Art42 → Bool
  | .c | .d | .g | .h => true
  | _ => false

/-- Source: DL 174/1998 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Size of the standing committee: the bastonário
plus one representative of each non-empty group b), c), e) of art. 41. -/
def standingSize (c : CPComposition) : Nat :=
  1 + (if c.universities > 0 then 1 else 0) + (if c.associations > 0 then 1 else 0) +
    (if c.colleges > 0 then 1 else 0)

/-- Source: DL 174/1998 [anexo] art. 43 n.º 2 a) (vigor 1900-01-01). Standing-committee vote: plurality, the
bastonário (who presides) breaking ties. -/
def standingPasses (yes no : Nat) (bastonarioYes : Bool) : Bool :=
  yes > no || (yes == no && bastonarioYes)

/-- With all groups present the committee has four members; the bastonário and one ally carry a vote. -/
theorem standing_two_of_four (c : CPComposition) (h1 : c.universities > 0) (h2 : c.associations > 0)
    (h3 : c.colleges > 0) : standingSize c = 4 ∧ standingPasses 2 2 true = true := by
  simp [standingSize, standingPasses, h1, h2, h3]

/-- Source: DL 174/1998 [anexo] art. 43 n.º 4 (vigor 1900-01-01). The committee's operating rules need two thirds
of the members of the council of the profession (all members, not those present). -/
def standingRulesApproved (members yes : Nat) : Prop := 3 * yes ≥ 2 * members

/-- Source: DL 174/1998 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Ordinary meeting, convened by the bastonário, in
Q1 of each exercise. -/
def cpOrdinaryOK (convenedByBastonario : Bool) (meeting : Date) : Bool :=
  convenedByBastonario && 1 ≤ meeting.m && meeting.m ≤ 3

/-- Who triggers an extraordinary meeting of the council of the profession. -/
inductive CPTrigger
  | bastonario | members (k : Nat) | standing
  deriving DecidableEq, Repr

/-- Source: DL 174/1998 [anexo] art. 44 n.ºs 2, 4 (vigor 1900-01-01). Valid triggers (members' request: ≥ 20 %);
the bastonário convenes within 30 days of receiving a request under b) or c). -/
def cpTriggerValid (total : Nat) : CPTrigger → Bool
  | .members k => total ≤ 5 * k
  | _ => true

def cpConveneDeadline : CPTrigger → Option Nat
  | .bastonario => none
  | _ => some 30

/-- Source: DL 174/1998 [anexo] art. 44 n.º 3 (vigor 1900-01-01). Form of requests: reasoned, in writing, to the
bastonário, with agenda. -/
def cpRequestFormOK (t : CPTrigger) (reasoned written toBastonario agenda : Bool) : Bool :=
  match t with
  | .bastonario => true
  | _ => reasoned && written && toBastonario && agenda

/-- Source: DL 174/1998 [anexo] art. 45 (vigor 1900-01-01). Notice: registered letter to the members, ≥ 15 days. -/
def cpNoticeOK (registeredLetter : Bool) (noticeDays : Nat) : Bool := registeredLetter && 15 ≤ noticeDays

/-- Source: DL 174/1998 [anexo] art. 46 (vigor 1900-01-01). Start at the set time with an absolute majority of
members, or one hour later with any number. -/
def cpMayStart (members present minutesLate : Nat) : Bool := 2 * present > members || 60 ≤ minutesLate

/-- Source: DL 174/1998 [anexo] art. 46 (vigor 1900-01-01), with art. 43 n.º 4. Deliberations by plurality, except
the standing committee's rules (two thirds of all members). -/
def cpPasses (standingRules : Bool) (members yes no : Nat) : Prop :=
  if standingRules then standingRulesApproved members yes else plurality yes no

/-- A validly opened second-call meeting with fewer than two thirds of the members cannot adopt the standing
committee's rules, even unanimously. -/
theorem cp_rules_unreachable_low_attendance (members present : Nat) (h : 3 * present < 2 * members) :
    cpMayStart members present 60 = true ∧ ¬ cpPasses true members present 0 := by
  simp [cpMayStart, cpPasses, standingRulesApproved]; omega

/-! ## Disciplinary committee and regional assemblies -/

/-- Source: DL 174/1998 [anexo] art. 50 (vigor 1900-01-01). Notice of the disciplinary committee: registered letter
or telegram, at least eight days in advance. -/
def cdpNoticeOK (registeredOrTelegram : Bool) (noticeDays : Nat) : Bool := registeredOrTelegram && 8 ≤ noticeDays

/-- Business of an ordinary regional assembly (art. 59 b), c)). -/
inductive RegBusiness
  | accounts | planBudget | planBudgetFirstExercise
  deriving DecidableEq, Repr

/-- Source: DL 174/1998 [anexo] art. 60 n.º 1 (vigor 1900-01-01). Accounts (art. 59 b)) by 31 March; plan and
budget (art. 59 c)) in Q4, except for the first exercise of a mandate, in Q1 of the mandate. -/
def regOrdinaryOK (b : RegBusiness) (meeting : Date) (mandateStartYear : Nat) : Bool :=
  match b with
  | .accounts => 1 ≤ meeting.m && meeting.m ≤ 3
  | .planBudget => 10 ≤ meeting.m && meeting.m ≤ 12
  | .planBudgetFirstExercise => meeting.y == mandateStartYear && 1 ≤ meeting.m && meeting.m ≤ 3

/-- Source: DL 174/1998 [anexo] art. 60 n.º 2 (vigor 1900-01-01). Extraordinary regional assembly: by the president
of its desk or at the request of at least 10 % of the delegation's members. -/
def regExtraordinaryOK (byPresident : Bool) (delegationMembers requesters : Nat) : Bool :=
  byPresident || delegationMembers ≤ 10 * requesters

/-- Thresholds for calling extraordinary meetings across the organs: 100 members for the general assembly (fixed),
20 % for the councils, 10 % for a regional assembly. A delegation of 1 000 members calls one with 100. -/
theorem regional_threshold_example : regExtraordinaryOK false 1000 100 = true ∧
    regExtraordinaryOK false 1000 99 = false := by decide

/-! ## Fees -/

/-- Source: DL 174/1998 [anexo] art. 68 n.º 1 (vigor 1900-01-01). Retired members pay 50 % of the fee. -/
def retiredRate : Rate := 50000

/-- Source: DL 174/1998 [anexo] art. 68 n.ºs 1, 2 (vigor 1900-01-01). Fee due, in units of 10⁻⁵ cent: zero if the
general council grants a dispensation (on assumptions set by the general assembly), half for retired members. -/
def feeDue (fee : Cents) (retired dispensed : Bool) : Int :=
  if dispensed then 0 else if retired then scaled fee retiredRate else scaled fee 100000

theorem retired_pays_half (fee : Cents) : 2 * feeDue fee true false = feeDue fee false false := by
  simp [feeDue, scaled, retiredRate]; omega

/-! ## Elections -/

/-- Source: DL 174/1998 [anexo] art. 22 d), e) (vigor 1900-01-01). Seats elected by the general assembly: 10 for the
general council, 7 for the disciplinary committee. -/
def cgElectedSeats : Nat := 10
def cdpElectedSeats : Nat := 7

/-- d'Hondt comparison: does `v/(a+1)` strictly beat `v'/(a'+1)`? -/
def quotGt (v a v' a' : Nat) : Bool := v * (a' + 1) > v' * (a + 1)

def bestList (votes alloc : List Nat) : Nat :=
  (List.range votes.length).foldl (fun b i =>
    if quotGt (votes.getD i 0) (alloc.getD i 0) (votes.getD b 0) (alloc.getD b 0) then i else b) 0

/-- Source: DL 174/1998 [anexo] art. 73 n.º 1 (vigor 1900-01-01). Elections for the general council and the
disciplinary committee: complete lists, highest-average d'Hondt method (ties to the lower list index). -/
def dhondt (votes : List Nat) : Nat → List Nat
  | 0 => votes.map (fun _ => 0)
  | k + 1 =>
    let a := dhondt votes k
    let i := bestList votes a
    a.mapIdx (fun j x => if j = i then x + 1 else x)

/-- Source: DL 174/1998 [anexo] art. 73 n.º 1 (vigor 1900-01-01). Each list presents substitutes up to a quarter of
the organ's elected members. -/
def substitutesOK (seats substitutes : Nat) : Bool := 4 * substitutes ≤ seats

/-- Source: DL 174/1998 [anexo] art. 73 n.º 2 (vigor 1900-01-01). Other organs (mesa of the assembly, audit board,
direcção, regional organs): complete lists, simple majority of votes cast; a tie elects nobody. -/
def simpleMajorityWinner (votes : List Nat) : Option Nat :=
  let mx := votes.foldl max 0
  match (List.range votes.length).filter (fun i => votes.getD i 0 == mx) with
  | [i] => some i
  | _ => none

/-- Proportional vs. winner-take-all: 52 % vs 48 % splits the general council's 10 elected seats 5–5 (no majority
for the larger list) and the disciplinary committee's 7 seats 4–3, but gives the whole direcção to the larger list; substitutes may be at most 2 (CG) and 1 (CDP). -/
theorem dhondt_vs_majority :
    dhondt [520, 480] cgElectedSeats = [5, 5] ∧ dhondt [520, 480] cdpElectedSeats = [4, 3] ∧
    simpleMajorityWinner [520, 480] = some 0 ∧
    substitutesOK cgElectedSeats 2 = true ∧ substitutesOK cgElectedSeats 3 = false ∧
    substitutesOK cdpElectedSeats 1 = true ∧ substitutesOK cdpElectedSeats 2 = false := by decide +kernel

/-- Source: DL 174/1998 [anexo] art. 74 n.º 1 (vigor 1900-01-01). Ordinary elections in Q4 of the year in which the
mandate of the elected organs ends. -/
def ordinaryElectionOK (mandateStartYear : Nat) (election : Date) : Bool :=
  election.y == (mandateEnd mandateStartYear).y && 10 ≤ election.m && election.m ≤ 12

/-- Art. 74 n.º 1 agrees with art. 25 n.º 1 (Q4 of the year preceding the next mandate, which starts the year after
the old one ends, art. 19 n.º 2). -/
theorem art74_agrees_art25 (y : Nat) (e : Date) :
    ordinaryElectionOK y e = agOrdinaryElectionOK e (y + mandateYears) := by
  unfold ordinaryElectionOK agOrdinaryElectionOK mandateEnd mandateYears
  have hy : (e.y == y + 3 - 1) = (e.y + 1 == y + 3) := by
    cases h : (e.y == y + 3 - 1) <;> cases h' : (e.y + 1 == y + 3) <;> simp_all <;> omega
  simp only [hy]

/-- Source: DL 174/1998 [anexo] art. 74 n.º 2 (vigor 1900-01-01). After a lack of quorum or a dismissal, elections
take place within the following three months. -/
def earlyElectionOK (event election : Date) : Bool :=
  decide (event < election) && decide (election ≤ Law.Prazos.addMonths event 3)

/-- Source: DL 174/1998 [anexo] art. 75 (vigor 1900-01-01). Notice of electoral assemblies: posted at the national
and regional seats and published in two of the most-read newspapers in the area, at least 60 days ahead. -/
def electionNoticeOK (postedSeats publishedTwoPapers : Bool) (daysBefore : Nat) : Bool :=
  postedSeats && publishedTwoPapers && 60 ≤ daysBefore

/-- Source: DL 174/1998 [anexo] art. 76 n.º 1 (vigor 1900-01-01). Electoral rolls posted at least 45 days before
the election. -/
def rollsPostedOK (postedDaysBefore : Nat) : Bool := 45 ≤ postedDaysBefore

/-- Source: DL 174/1998 [anexo] art. 76 n.º 2 (vigor 1900-01-01). A complaint about the rolls is timely within 15
days after posting; the desk decides within 48 hours. -/
def rollComplaintTimely (daysAfterPosting : Nat) : Bool := daysAfterPosting ≤ 15
def rollDecisionTimely (hoursAfterComplaint : Nat) : Bool := hoursAfterComplaint ≤ 48

/-- Source: DL 174/1998 [anexo] art. 77 n.ºs 1, 2, 4 (vigor 1900-01-01). Lists are filed with the electoral desk
at least 30 days before the election, identify the candidates, and carry acceptance and programme. -/
def listFiledOK (daysBefore : Nat) (identified acceptance programme : Bool) : Bool :=
  30 ≤ daysBefore && identified && acceptance && programme

/-- Source: DL 174/1998 [anexo] art. 77 n.ºs 3, 5 (vigor 1900-01-01). Subscribers: at least 3 % of the electoral
assembly's members, capped at 200, in full rights and identified (name, signature, cédula). -/
def subscribersOK (assemblyMembers subscribers : Nat) (identified : Bool) : Bool :=
  identified && (3 * assemblyMembers ≤ 100 * subscribers || 200 ≤ subscribers)

/-- The 3 % requirement reaches the 200 cap at 6 667 members; above that 200 subscribers always suffice. -/
theorem subscriber_cap_bites :
    subscribersOK 6666 199 true = false ∧ subscribersOK 6666 200 true = true ∧
    subscribersOK 10000 200 true = true ∧ subscribersOK 10000 299 true = true ∧
    subscribersOK 6667 199 true = false := by decide

theorem two_hundred_always_enough (E s : Nat) (h : 200 ≤ s) : subscribersOK E s true = true := by
  simp [subscribersOK]; omega

/-- Timeline: rolls posted ≥ 45 days before and 15 days of complaints close the complaint window no later than the
30-day list deadline of art. 77 n.º 2. -/
theorem claims_close_by_list_deadline (posted : Nat) (h : rollsPostedOK posted = true) :
    30 ≤ posted - 15 := by
  simp [rollsPostedOK] at h; omega

end Law.Acts.DL_174_1998.P013
