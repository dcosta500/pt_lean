import Law.Common
import Law.Prazos.Counting

/-!
# DL 73/2009 (Reserva Agrícola Nacional) — delimitation procedure, deposit, reintegration, prior opinion,
# relevant public interest, inalienability, contra-ordenações, restoration, transitional and final provisions

## Articles formalized (`DL 73/2009 [decreto]`)
14, 16, 18, 23, 25, 29, 39, 42, 44, 46, 47, 50 (the whole batch).

## Modelling choices and readings
* Periods in "dias" are day numbers (`Day := Nat`) added as plain days; these articles give no counting rule, and no
  other counting regime is applied here. Periods in years use `Law.Date` with `Law.Prazos.addMonths` (12 per year).
* Matters left to judgment (whether a use can be done adequately outside the RAN, whether the land was used for the
  purpose of its exclusion, whether restoration equals conformity) are `Bool` inputs.
* 14 n.º 6: the five days for the DRAP to tell the DGADR have no stated trigger; they are counted, like the 20 days of
  n.º 7, from the final opinion. 14 n.º 10: an entity that reformulates after the 44 days is treated as not having
  reformulated (the DRAP takes over).
* 18 n.º 2 is read together with the periods of n.º 1 (n.º 3 says "decorridos os prazos previstos nos números
  anteriores"): with a valid title, reintegration needs both the lapse of the period and the lapse of the title.
* 23 n.º 3: the single request for elements suspends the 20 days from the request to the delivery of the elements; a
  request made after the 10 days suspends nothing. A deemed favourable opinion (n.º 5) holds from the day after the
  period. Only one request is modelled ("por uma única vez").
* 29: "10 anos subsequentes à construção" — a transfer on a date before the tenth anniversary is caught. The exception
  of n.º 3 (transfer between farmers keeping the residence) is applied to all three cases b), c), n).
* 39 n.º 4: attempt and negligence halve both limits. Amounts in euros (all exact after halving).
* 42: shares in percent; each share is rounded down to the cent, and the split is exact for amounts in multiples of
  10 cents (`split_exact`).
* 44 n.º 5: the 60 days run from the remittance of the expense note (n.º 4).
* 47 n.º 4/n.º 6: in a municipality without a PDM the RAN areas are those of its portaria; elsewhere, until adaptation,
  the delimitation made under DL 196/89 stays in force.

## Findings
* `art39d_natural_frame_unreachable`, `art29n6_unsanctioned`: 39 n.º 1 d) sanctions «o incumprimento do disposto no
  n.º 5 do artigo 29.º», and n.º 3 gives it a frame «de (euro) 500 a (euro) 1750 ou de (euro) 500 a (euro) 17 500,
  consoante se trate de pessoa singular ou de pessoa coletiva». But 29 n.º 5 is a duty of the «câmara municipal»
  (to register the burden on the title and tell the DRAP in 15 days), so the natural-person frame can never apply,
  while the private party's duty in 29 n.º 6 (registering the burden in 30 days) carries no coima at all. Both were
  introduced by the same amendment (DL 199/2015 art. 2, read in the DB). Depends on the reading.
  Read literally, the offender of d) is the addressee of 29 n.º 5, the municipality: the
  natural-person frame is then an unused part of a generic formula, and the missing coima for n.º 6
  can be a choice, so there is no defect. If d) was meant to cite n.º 6, the private party is the
  offender, both frames apply, and n.º 5 is the one left without coima. The text does not choose
  between them.

## Notes (not findings)
* 14 n.º 5 speaks of the proposal «da câmara municipal», while n.º 1 gives it to the entity responsible for an
  intermunicipal or municipal plan; harmless. 14 n.º 11 lists approvals «nos termos do n.º 8 ou do número anterior»;
  an approval under n.º 5 or a consensus at the n.º 7 meeting has no communication step (the entity takes part in both).
  14 n.º 10 does not say what happens after a timely reformulation.
* 23 n.º 4 says the municipality is heard «nos termos do número anterior» (n.º 3 is about further elements); 23 n.º 8
  says the opinion «previsto no número anterior» (n.º 7, which dispenses opinions) is free. Drafting slips.
* 29 n.º 4 ends the burden after «o prazo de 10 anos referido no n.º 1», also for the cases of n.º 2: same length.
* 46 n.º 1 and 47 n.º 9 are spent (2009 deadlines / procedures begun before the entry into force); kept as rules.

## Left out
14 n.º 1–3, n.º 12 (content, forum, platform); 16 n.º 1–3 (deposit and publication, beyond who sends to whom);
23 n.º 2, n.º 8, n.º 11; 25 n.º 2, n.º 4, n.º 6, n.º 9 (form, content of the report, list, no fee); 29 n.º 4 first
part (registration); 44 n.º 1, n.º 3 (competence); 47 n.º 3, n.º 5, n.º 10; 50 n.º 2's content of the excepted rules.
-/

namespace Law.Acts.DL_73_2009.P007

open Law

/-- A day, as a day number. -/
abbrev Day := Nat

/-- Add `k` years to a date (CC 279 c) style, via `Law.Prazos.addMonths`). -/
def addYears (t : Date) (k : Nat) : Date := Law.Prazos.addMonths t (12 * k)

/-! ## Art. 14 — approval of the RAN delimitation proposal -/

/-- Source: DL 73/2009 [decreto] art. 14 n.º 5 (vigor 2015-09-21). The DRAP's final position counts as approval when
it is favourable and none of the consulted entities opposes. -/
def approvedByFinalPosition (drapFavourable anyOpposition : Bool) : Bool := drapFavourable && !anyOpposition

/-- Source: DL 73/2009 [decreto] art. 14 n.º 6 (vigor 2015-09-21). Disagreement of the DRAP or of any entity sends the
proposal to a DGADR concertation meeting. -/
def concertationNeeded (drapFavourable anyOpposition : Bool) : Bool := !drapFavourable || anyOpposition

/-- Source: DL 73/2009 [decreto] art. 14 n.º 6 (vigor 2015-09-21). The DRAP tells the DGADR within five days. -/
def dgadrNoticeDeadline (finalOpinion : Day) : Day := finalOpinion + 5

/-- Source: DL 73/2009 [decreto] art. 14 n.º 7 (vigor 2015-09-21). The concertation meeting is convened within 20 days
of the final opinion. -/
def meetingDeadline (finalOpinion : Day) : Day := finalOpinion + 20

/-- Source: DL 73/2009 [decreto] art. 14 n.º 8 (vigor 2015-09-21). Without consensus, the national RAN entity decides
within 30 days of receiving the proposal. -/
def nationalDecisionDeadline (received : Day) : Day := received + 30

/-- Source: DL 73/2009 [decreto] art. 14 n.º 10 (vigor 2015-09-21). After an unfavourable decision (n.º 9), the DRAP
reformulates and submits the proposal when the responsible entity has not done so within 44 days of notification. -/
def drapReformulates (notified : Day) (reformulatedOn : Option Day) : Bool :=
  match reformulatedOn with
  | none => true
  | some r => notified + 44 < r

/-- n.º 5 and n.º 6 split every case: exactly one of approval and concertation. -/
theorem approval_xor_concertation (f o : Bool) :
    approvedByFinalPosition f o = !concertationNeeded f o := by
  cases f <;> cases o <;> rfl

/-! ## Art. 16 — deposit and correction of the RAN maps -/

/-- Who sends the RAN maps (n.º 2), to whom. -/
inductive Body | responsibleEntity | dgadr | drap | municipality
  deriving DecidableEq, Repr

/-- Source: DL 73/2009 [decreto] art. 16 n.º 2 (vigor 2015-09-21). The plan's responsible entity sends the RAN maps to
the DGADR and to the territorially competent DRAP. -/
def mapRecipients : List Body := [.dgadr, .drap]

/-- Source: DL 73/2009 [decreto] art. 16 n.º 4 (vigor 2015-09-21). Patent material errors communicated by the DRAP are
corrected by the municipality within 90 days. -/
def correctionDeadline (communicated : Day) : Day := communicated + 90

/-! ## Art. 18 — reintegration of excluded areas -/

/-- Ground of the exclusion. -/
inductive ExclusionKind
  | specificProject   -- art. 17 exclusion for a specific project (18 n.º 1 a))
  | planElaboration   -- exclusion while preparing an intermunicipal/municipal plan (18 n.º 1 b))
  deriving DecidableEq, Repr

structure Exclusion where
  kind : ExclusionKind
  excludedOn : Date
  /-- End of the plan's execution period (used for `planElaboration`). -/
  planExecutionEnd : Date
  usedForPurpose : Bool
  worksStarted : Bool
  validTitle : Bool
  titleLapsed : Bool

/-- Source: DL 73/2009 [decreto] art. 18 n.º 1–2 (vigor 2015-09-21). An excluded area not used for the purpose of its
exclusion, whose works have not begun, is reintegrated once five years (art. 17 project) or the plan's execution period
have run; with a valid title, only once the title has also lapsed. -/
def reintegrated (e : Exclusion) (t : Date) : Bool :=
  let periodRun := match e.kind with
    | .specificProject => decide (addYears e.excludedOn 5 ≤ t)
    | .planElaboration => decide (e.planExecutionEnd ≤ t)
  !e.usedForPurpose && !e.worksStarted && periodRun && (!e.validTitle || e.titleLapsed)

/-- Source: DL 73/2009 [decreto] art. 18 n.º 3 (vigor 2015-09-21). Once reintegration is due, the câmara municipal must
amend the plan containing the delimitation (alteração por adaptação). -/
def mustAmendPlan (e : Exclusion) (t : Date) : Bool := reintegrated e t

/-- A valid, unlapsed title blocks reintegration for ever (18 n.º 2). -/
theorem valid_title_blocks (e : Exclusion) (h1 : e.validTitle = true) (h2 : e.titleLapsed = false) (t : Date) :
    reintegrated e t = false := by
  simp [reintegrated, h1, h2]

/-! ## Art. 23 — binding prior opinion of the regional RAN entities -/

/-- Fence materials (n.º 12). -/
inductive Mesh | metallic | plastic | other
  deriving DecidableEq, Repr
inductive Post | woodenStake | concretePost | cementPost | other
  deriving DecidableEq, Repr

/-- Source: DL 73/2009 [decreto] art. 23 n.º 12 (vigor 2023-02-11). A fence is exempt from prior opinion when made of
metal or plastic mesh on wooden stakes or concrete/cement posts, without a wall or continuous base. -/
def fenceExempt (m : Mesh) (p : Post) (continuousBase : Bool) : Bool :=
  (m != .other) && (p != .other) && !continuousBase

/-- Source: DL 73/2009 [decreto] art. 23 n.º 1, n.º 7, n.º 12 (vigor 2023-02-11). A non-agricultural use of RAN land
that needs a concession, approval, licence, authorisation or prior communication needs the binding prior opinion, unless
a favourable (express or tacit) opinion was given in an EIA/AIncA procedure at execution-project stage, or it is an
exempt fence. -/
def needsPriorOpinion (nonAgricultural needsTitle aiaFavourable isExemptFence : Bool) : Bool :=
  nonAgricultural && needsTitle && !aiaFavourable && !isExemptFence

structure OpinionRequest where
  received : Day
  /-- The single request for further elements: (day requested, day the elements were delivered). -/
  elements : Option (Day × Day)

/-- Source: DL 73/2009 [decreto] art. 23 n.º 3 (vigor 2023-02-11). A request for elements made within 10 days of
receipt suspends the opinion period until the elements arrive. -/
def suspension (r : OpinionRequest) : Nat :=
  match r.elements with
  | some (q, e) => if r.received ≤ q ∧ q ≤ r.received + 10 then e - q else 0
  | none => 0

/-- Source: DL 73/2009 [decreto] art. 23 n.º 1, n.º 3 (vigor 2023-02-11). Last day to issue the opinion: 20 days, plus
any suspension. -/
def opinionDeadline (r : OpinionRequest) : Day := r.received + 20 + suspension r

/-- Source: DL 73/2009 [decreto] art. 23 n.º 5 (vigor 2023-02-11). The opinion is deemed favourable on day `t` when it
was not issued within the period. -/
def deemedFavourable (r : OpinionRequest) (issuedOn : Option Day) (t : Day) : Bool :=
  opinionDeadline r < t && (match issuedOn with | none => true | some i => opinionDeadline r < i)

/-- Source: DL 73/2009 [decreto] art. 23 n.º 6 (vigor 2023-02-11). The opinion lapses unless the licensing request or
prior communication is filed within one year. -/
def opinionStillValid (opinion filed : Date) : Bool := decide (filed ≤ addYears opinion 1)

/-- Source: DL 73/2009 [decreto] art. 23 n.º 10 (vigor 2023-02-11). Appeal to the national RAN entity against an
unfavourable binding opinion: decided within 20 days. -/
def appealDecisionDeadline (lodged : Day) : Day := lodged + 20

/-- A request for elements after the 10 days suspends nothing. -/
theorem late_request_no_suspension (rc q e : Nat) (h : rc + 10 < q) :
    opinionDeadline ⟨rc, some (q, e)⟩ = rc + 20 := by
  show rc + 20 + (if rc ≤ q ∧ q ≤ rc + 10 then e - q else 0) = rc + 20
  rw [if_neg (by omega)]

/-- The period is never shorter than 20 days. -/
theorem opinionDeadline_ge (r : OpinionRequest) : r.received + 20 ≤ opinionDeadline r := by
  simp [opinionDeadline]

/-! ## Art. 25 — actions of relevant public interest -/

/-- Source: DL 73/2009 [decreto] art. 25 n.º 1 (vigor 2015-09-21). A non-agricultural use may exceptionally be
authorised for an action recognised by ministerial order as of relevant public interest that cannot adequately be done
outside the RAN. -/
def ripAuthorisable (recognised feasibleOutsideRAN : Bool) : Bool := recognised && !feasibleOutsideRAN

structure RipDossier where
  portariaDocs : Bool        -- anexo II of Portaria 162/2011
  assemblyDeclaration : Bool -- a)
  taxClearOrConsent : Bool   -- c)
  socialSecClearOrConsent : Bool -- d)
  isExtension : Bool
  priorPermits : Bool        -- e)

/-- Source: DL 73/2009 [decreto] art. 25 n.º 3 a), c)–e) (vigor 2015-09-21). Completeness of the application; the
sector opinion b) may be filed or requested by the DRAP (n.º 5); prior permits only for an extension. -/
def ripComplete (d : RipDossier) : Bool :=
  d.portariaDocs && d.assemblyDeclaration && d.taxClearOrConsent && d.socialSecClearOrConsent &&
    (!d.isExtension || d.priorPermits)

/-- Source: DL 73/2009 [decreto] art. 25 n.º 5 (vigor 2015-09-21). Unless filed with the application, the DRAP asks the
sector service for its opinion within 10 days of the application. -/
def sectorRequestDeadline (application : Day) : Day := application + 10

/-- Source: DL 73/2009 [decreto] art. 25 n.º 3 b), n.º 5 (vigor 2015-09-21). The sector service gives its opinion
within 20 days. -/
def sectorOpinionDeadline (requested : Day) : Day := requested + 20

/-- Source: DL 73/2009 [decreto] art. 25 n.º 7 (vigor 2015-09-21). The DRAP reports within 30 days of the end of the
instruction. -/
def reportDeadline (instructionEnd : Day) : Day := instructionEnd + 30

/-- Source: DL 73/2009 [decreto] art. 25 n.º 8 (vigor 2015-09-21). The national RAN entity gives its reasoned opinion
and proposal within 30 days. -/
def proposalDeadline (reportSent : Day) : Day := reportSent + 30

/-- When the DRAP has to ask for the sector opinion and the instruction ends with it, the proposal to the minister is
due at most 90 days after the application, if every step meets its period. -/
theorem rip_chain_90 (app req op report prop : Nat)
    (h1 : req ≤ sectorRequestDeadline app) (h2 : op ≤ sectorOpinionDeadline req)
    (h3 : report ≤ reportDeadline op) (h4 : prop ≤ proposalDeadline report) : prop ≤ app + 90 := by
  simp only [sectorRequestDeadline, sectorOpinionDeadline, reportDeadline, proposalDeadline] at *
  omega

/-! ## Art. 29 — inalienability -/

/-- The uses of art. 22 n.º 1 that carry the burden. -/
inductive Case22
  | b  -- farmer's own permanent residence
  | c  -- owner's own residence, proven economic insufficiency
  | n  -- reconstruction and extension of existing own housing
  deriving DecidableEq, Repr

structure Transfer where
  case : Case22
  builtOn : Date
  on : Date
  securedAcquisitionDebt : Bool
  taxDebt : Bool
  betweenFarmers : Bool
  keepsOwnResidence : Bool
  ownerDeadOrDisabled : Bool

/-- Source: DL 73/2009 [decreto] art. 29 n.º 1, n.º 2, n.º 4 (vigor 2015-09-21). The burden runs for 10 years after the
construction or extension, and ends earlier on the owner's death or permanent and absolute disability. -/
def burdenActive (s : Transfer) : Bool := decide (s.on < addYears s.builtOn 10) && !s.ownerDeadOrDisabled

/-- Source: DL 73/2009 [decreto] art. 29 n.º 1, n.º 2 (vigor 2015-09-21). Debt exceptions: in case b) secured debts
from acquiring the farm's land and tax debts; in cases c) and n) only tax debts. -/
def debtException (s : Transfer) : Bool :=
  match s.case with
  | .b => s.securedAcquisitionDebt || s.taxDebt
  | .c | .n => s.taxDebt

/-- Source: DL 73/2009 [decreto] art. 29 n.º 1–4 (vigor 2015-09-21). A transfer is barred while the burden runs, unless
for an excepted debt, or between farmers keeping the building as the acquirer's own permanent residence (n.º 3). -/
def transferBarred (s : Transfer) : Bool :=
  burdenActive s && !debtException s && !(s.betweenFarmers && s.keepsOwnResidence)

/-- Source: DL 73/2009 [decreto] art. 29 n.º 5 (vigor 2015-09-21). The câmara municipal tells the DRAP of the title
within 15 days of its issue. -/
def camaraNoticeDeadline (titleIssued : Day) : Day := titleIssued + 15

/-- Source: DL 73/2009 [decreto] art. 29 n.º 6 (vigor 2015-09-21). The interested party registers the burden within
30 days of the title's issue. -/
def registrationDeadline (titleIssued : Day) : Day := titleIssued + 30

/-- Outside case b) a secured acquisition debt does not lift the bar. -/
theorem acquisition_debt_only_b (s : Transfer) (hc : s.case ≠ .b) (ht : s.taxDebt = false) :
    transferBarred s = (burdenActive s && !(s.betweenFarmers && s.keepsOwnResidence)) := by
  cases s with
  | mk case builtOn on sa td bf kr od =>
    cases case <;> simp_all [transferBarred, debtException]

/-! ## Art. 39 — contra-ordenações -/

inductive Offence39
  | interdictedAction   -- a) art. 21
  | unlawfulUse         -- b) art. 22 n.º 1 and n.º 4, art. 25
  | noPriorOpinion      -- c) art. 23
  | art29n5Breach       -- d) art. 29 n.º 5
  deriving DecidableEq, Repr

inductive Person | natural | legal
  deriving DecidableEq, Repr

/-- Source: DL 73/2009 [decreto] art. 39 n.º 2–4 (vigor 2015-09-21). Coima frame (min, max) in euros: a)–c) € 1 000 to
€ 3 500 (natural) or € 35 000 (legal person); d) € 500 to € 1 750 or € 17 500; attempt and negligence halve both. -/
def frame (o : Offence39) (p : Person) (attemptOrNegligence : Bool) : Nat × Nat :=
  let base : Nat × Nat := match o, p with
    | .art29n5Breach, .natural => (500, 1750)
    | .art29n5Breach, .legal => (500, 17500)
    | _, .natural => (1000, 3500)
    | _, .legal => (1000, 35000)
  if attemptOrNegligence then (base.1 / 2, base.2 / 2) else base

/-- Addressees of the duties of art. 29 n.º 5–6. -/
inductive Obligor | camaraMunicipal | interessado
  deriving DecidableEq, Repr

/-- Source: DL 73/2009 [decreto] art. 29 n.º 5 (vigor 2015-09-21). The duty of n.º 5 lies on the câmara municipal (an
organ of the municipality, a legal person). -/
def obligor29n5 : Obligor := .camaraMunicipal

def personOf : Obligor → Person
  | .camaraMunicipal => .legal
  | .interessado => .natural

/-- Source: DL 73/2009 [decreto] art. 39 n.º 1 (vigor 2015-09-21). Which art. 29 duty is a contra-ordenação: only
n.º 5 (d)); the registration duty of n.º 6 is not listed. -/
def offenceForDuty : Nat → Option Offence39
  | 5 => some .art29n5Breach
  | _ => none

/-- FINDING (on the literal reading): the only offender of 39 n.º 1 d) is the addressee of 29 n.º 5,
a legal person, so the natural-person frame of 39 n.º 3 is never applied. -/
theorem art39d_natural_frame_unreachable (neg : Bool) :
    frame .art29n5Breach (personOf obligor29n5) neg = (if neg then (250, 8750) else (500, 17500)) := by
  cases neg <;> rfl

/-- FINDING (on the literal reading): the interested party's registration duty (29 n.º 6) carries no
coima; whether that is a choice or a slip for the reference in 39 n.º 1 d) depends on the reading.
-/
theorem art29n6_unsanctioned : offenceForDuty 6 = none := rfl

/-- In every frame the minimum is the same for both persons and the legal-person maximum is ten times the
natural-person one; every halved limit stays exact. -/
theorem legal_max_ten_times (o : Offence39) (neg : Bool) :
    (frame o .legal neg).1 = (frame o .natural neg).1 ∧
    (frame o .legal neg).2 = 10 * (frame o .natural neg).2 ∧
    (frame o .natural neg).1 < (frame o .natural neg).2 := by
  cases o <;> cases neg <;> decide

/-! ## Art. 42 — destination of coimas -/

inductive Recipient | inspector | instructor | dgadr | state
  deriving DecidableEq, Repr

/-- Source: DL 73/2009 [decreto] art. 42 (vigor 1900-01-01). Shares of the coima in percent: 10 % inspecting entity,
20 % instructing entity, 10 % DGADR, 60 % State. -/
def sharePct : Recipient → Nat
  | .inspector => 10
  | .instructor => 20
  | .dgadr => 10
  | .state => 60

/-- Source: DL 73/2009 [decreto] art. 42 (vigor 1900-01-01). Share of a coima of `c` cents, rounded down. -/
def shareOf (c : Nat) (r : Recipient) : Nat := c * sharePct r / 100

theorem shares_total : sharePct .inspector + sharePct .instructor + sharePct .dgadr + sharePct .state = 100 := rfl

/-- The four shares add up to the coima exactly when it is a multiple of 10 cents. -/
theorem split_exact (c : Nat) (h : c % 10 = 0) :
    shareOf c .inspector + shareOf c .instructor + shareOf c .dgadr + shareOf c .state = c := by
  simp only [shareOf, sharePct]
  omega

/-! ## Art. 44 — restoration of legality -/

/-- Source: DL 73/2009 [decreto] art. 44 n.º 2 (vigor 2015-09-21). The municipality carries out the restoration when it
amounts to conformity and the responsible persons did not do it voluntarily. -/
def municipalityRestores (restorationIsConformity doneVoluntarily : Bool) : Bool :=
  restorationIsConformity && !doneVoluntarily

inductive CostBearer | infractor | licensingEntity
  deriving DecidableEq, Repr

/-- Source: DL 73/2009 [decreto] art. 44 n.º 4, n.º 6 (vigor 2015-09-21). The infractor pays the expense note, unless
the use was illegally licensed, in which case the licensing public entity bears the costs. -/
def costBearer (illegallyLicensed : Bool) : CostBearer :=
  if illegallyLicensed then .licensingEntity else .infractor

/-- Source: DL 73/2009 [decreto] art. 44 n.º 5 (vigor 2015-09-21). Without payment within 60 days of the note, it is
collected by tax enforcement (the note is an enforceable title). -/
def taxEnforcementOpen (noteSent : Day) (paidOn : Option Day) (t : Day) : Bool :=
  noteSent + 60 < t && !(paidOn.any (· ≤ noteSent + 60))

/-! ## Art. 46 and art. 50 — designation of members, entry into force -/

/-- Publication of DL 73/2009 (Diário da República n.º 63/2009, Série I, 2009-03-31). -/
def publication : Date := ⟨2009, 3, 31⟩

/-- Source: DL 73/2009 [decreto] art. 50 n.º 1 (vigor 1900-01-01). Entry into force 10 days after publication. -/
def entryIntoForce : Date := Date.addDays publication 10

/-- Source: DL 73/2009 [decreto] art. 50 n.º 2 (vigor 1900-01-01). For issuing regulations, art. 36 n.º 2 and art. 45
n.º 1 apply from publication; everything else from the entry into force. -/
def appliesFrom (forRegulationUnder36n2or45n1 : Bool) : Date :=
  if forRegulationUnder36n2or45n1 then publication else entryIntoForce

/-- Source: DL 73/2009 [decreto] art. 46 n.º 1 (vigor 2015-09-21). The members of the national and regional RAN
entities are designated within 30 days of publication. -/
def designationDeadline : Date := Date.addDays publication 30

theorem dates_2009 : entryIntoForce = ⟨2009, 4, 10⟩ ∧ designationDeadline = ⟨2009, 4, 30⟩ := by decide +kernel

/-! ## Art. 47 — transitional regime -/

/-- Source: DL 73/2009 [decreto] art. 47 n.º 2 (vigor 2015-09-21). Plans must be adapted to the land classification
within three years of the publication of the DGADR director-general's order (art. 6 n.º 3). -/
def adaptationDeadline (orderPublished : Date) : Date := addYears orderPublished 3

inductive RanSource | newDelimitation | dl196_89Delimitation | portaria | planCartography
  deriving DecidableEq, Repr

/-- Source: DL 73/2009 [decreto] art. 47 n.º 4, n.º 6 (vigor 2015-09-21). Which delimitation applies: the adapted one;
otherwise, without a PDM in force, the municipality's portaria; otherwise the DL 196/89 delimitation. -/
def applicableDelimitation (adapted hasPDM : Bool) : RanSource :=
  if adapted then .newDelimitation else if !hasPDM then .portaria else .dl196_89Delimitation

/-- Source: DL 73/2009 [decreto] art. 47 n.º 7 (vigor 2015-09-21). Without maps in either classification of art. 6 and
art. 7, the maps of the plans in force apply. -/
def classificationMaps (hasArt6or7Maps : Bool) : Option RanSource :=
  if hasArt6or7Maps then none else some .planCartography

/-- Source: DL 73/2009 [decreto] art. 47 n.º 9 (vigor 2015-09-21). In EIA/AIncA procedures for art. 22 n.º 1 l) uses
begun before the entry into force, the licensing entity asks for the prior opinion, which is deemed favourable if not
notified within 25 days. -/
def transitionalDeemedFavourable (startedBeforeEntry : Bool) (requested : Day) (notifiedOn : Option Day) (t : Day) :
    Bool :=
  startedBeforeEntry && requested + 25 < t && (match notifiedOn with | none => true | some n => requested + 25 < n)

/-- Source: DL 73/2009 [decreto] art. 47 n.º 11 (vigor 2015-09-21). Until the information system of art. 36 runs,
prior opinions are requested at the DRAP. -/
def filedAtDrap (infoSystemRunning : Bool) : Bool := !infoSystemRunning

end Law.Acts.DL_73_2009.P007
