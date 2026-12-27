import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios — batch 1801

## Articles formalized
* DL 340/2007 arts. 4, 5 (adaptation of existing quarries: six-month vistoria request, six months after plan
  approval for the technical officer and caução, conditions deadlines capped at 12 months, dispensation for
  processes approved within 180 days; regularisation of unlicensed quarries: 8 + 5 + 15 working-day constitution
  of the working group, 6-month visit, 12-month decision by majority, the n.º 8 double vote, 6–12 month licence
  application period, one-year provisional exploitation, 6–18 month closure period).
* DL 246/2007 arts. 9, 15, 18, 20 (allocation of the face-value/cost differential, premium of at most 5 % of face
  value; replica requirements; seizure regardless of coima and net destruction proceeds to the State;
  information to the Commission six months before circulation).
* DL 54/2018 arts. 20, 20-A, 22, 25, 32, 33, 37 (3 working days for the initial analysis and its routing;
  2 working days to designate the inclusion manager; 5 working days to sign the PDI, homologation conditions and
  10 working days; transition plan three years and commitments one year before the compulsory-schooling age limit;
  30-day manual; 2-year and 5-yearly evaluations, 90-day indicators portaria; 30-day portaria and transitional
  regime of art. 37).
* DLR 2/1999/A arts. 4, 5, 6, 8, 9 (Azores 30 % reduction of the national IRS and IRC rates and their scope;
  turnover apportionment; reinvestment deduction 20/30/40 % with the 25 % majoração, capped at the colecta, usable
  for three more years; 40 % ceiling on the cigarette tax burden; relevant investment projects and the 50 % floor).
* DLR 47/2008/A arts. 28, 30, 34 (conselho de gestão: substitution, appointment fallback, 3-year mandate, casting
  vote; conselho consultivo: 15 members, extraordinary meeting at the request of one third; one-year deadline to
  start the plan).
* DL 79/2014 arts. 11, 13, 14 (report alternative after 6 years of service rated at least Bom in the last 10;
  credit structures of the licenciatura in Educação Básica and of the four master's specialities).

Nothing triaged (empty triage file).

## Modelling choices and readings
* Dates are `Law.Date`; periods in months use `Law.Prazos.addMonths` (CC 279 c)). Working-day
  periods ("dias úteis") are counted on day numbers with `Law.Prazos.addC (Cal.biz C)` for an
  arbitrary calendar `C`; holidays are the calendar's.
* End of a period to do an act, with `Law.Prazos.calendario`. DL 340/2007 arts. 4 n.º 1 and 5
  n.ºs 1, 7 are periods of an administrative procedure: an end on a Saturday, Sunday or holiday
  passes to the next working day (CPA art. 87 f), `passaFimAdm`); the other reading, CC art. 279 e),
  keeps a Saturday. The periods of DL 54/2018 arts. 32, 33, 37 and DLR 47/2008/A art. 34 pass from a
  Sunday or holiday (CC arts. 279 e) and 296, `passaFim`, `fimDoPrazo`). The regional holidays of
  the Azores and the municipal ones are not in the calendar.
* Not passed: durations, mandates and advance notices (the provisional year of DL 340/2007 art. 5
  n.º 10, the mandate of DLR 47/2008/A art. 28 n.º 7, the six months of DL 246/2007 art. 20, the
  dates of DL 54/2018 art. 25). The 180 days of DL 340/2007 art. 4 n.º 3 are also kept as
  consecutive days: they only test when a process was approved. The other reading, that they pass
  too, is not modelled.
* DL 54/2018 art. 33 n.º 6 "A cada cinco anos": read as five years from the last evaluation; the
  text does not say from when the years run. It is a periodicity, so the date does not pass.
* Entry-into-force dates of the acts are parameters (`entry`), as is the compulsory-schooling age limit of
  DL 54/2018 art. 25 and the annual amount of DLR 2/1999/A art. 9 n.º 4.
* DL 340/2007 art. 5 n.º 7: the 6- and 12-month periods are read as running from the constitution of the working
  group (the text names no trigger). The working group is the three members of n.º 2; majority = 2 votes.
* DL 54/2018 art. 20 n.º 6: when universal measures suffice no EMAEI/ELAI structure is mobilised; the n.º 4 c)
  signalling to the CPCJ/MP is kept independent of that conclusion (it follows "a legislação aplicável").
* DLR 2/1999/A: the reduced rates are kept exact in units of 10⁻⁵ % (`Rate × 100`) because 70 % of a
  milli-percent rate need not be an integer. Art. 5 n.º 3 is read as applying the 30 % reduction to the share of
  the national tax given by the Azores share of turnover; n.º 4 adds the foreign turnover of a non-resident's PE
  to the Azores share when the PE centralising the accounts is in the Azores.
* DLR 2/1999/A art. 6 n.º 1 a) "majoração de 25 %" is read as relative (20 % × 1,25 = 25 %); the additive reading
  (45 %) is given too (`deductionRateAdditive`) and `additive_reading_inverts_remoteness` shows it would give
  the three majorated concelhos more than the 40 % of the most remote islands. n.º 5 "três anos subsequentes":
  usable in the year of assessment and the next three.
* DL 79/2014 art. 11 n.º 3: the service record is given year by year for the last 10 years (true = a complete
  year of teaching in the scientific area rated at least Bom); the rating scale itself is not modelled.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Notes (not findings)
* DL 340/2007 art. 4: the DB text begins with six numbered paragraphs and a closing «» quoted from the amended
  DL 270/2001 ("Condições técnicas a impor na ausência de parecer"); the article proper starts at "Adaptação das
  explorações existentes". Artefact; only the latter is formalized.
* DL 340/2007 art. 5: n.º 9 cites "Decreto-Lei n.º 270/2001, de 16 de Março" where art. 4 says "de 6 de Outubro";
  n.º 10 refers to "a licença prevista no n.º 8" and to "a compatibilização referida no número anterior" although
  the compatibilização is in n.º 8, not n.º 9. Neither slip changes a rule. The n.º 8 double vote always yields
  a majority (`n8_votes_give_majority`), so it only adds a veto for the câmara and the CCDR/ICNB
  (`n8_camara_veto`). The worst-case constitution of the group is 28 working days (`group_meeting_latest`).
* DL 246/2007 art. 15 b) excludes every replica diameter strictly between half and one and a half times the
  original (`replica_diameter_gap`).
* DL 54/2018 arts. 20 n.º 4 and 20-A n.º 7 chain into 5 working days from the identification to the designation
  of the manager (`identification_to_manager`); art. 22 gives 15 working days from the end of the PDI to its
  homologation when submitted at the end of the signing period (`pdi_conclusion_to_homologation`).
* DLR 2/1999/A art. 4 n.º 3 sends the income of CIRS arts. 4 and 5 to art. 6, which only deals with IRC
  deductions; not formalized. Art. 9 n.º 5: a project relevant under n.º 4 already exceeds the annual amount, so
  the 50 % floor never binds (`n5_floor_never_binds`); harmless redundancy.
* DLR 47/2008/A art. 30 n.º 1 lists 15 members (alíneas a)–p), without k)); one third is 5 members
  (`consultive_one_third`). With all three members of the conselho de gestão voting there is never a tie
  (`full_council_no_tie`): the casting vote only matters with absences or abstentions.
* DL 79/2014 arts. 13 and 14: every structure is feasible; the minima leave 10 free credits in the licenciatura
  and 13, 4, 6 and 3 in the four master's specialities (`licenciatura_free`, `mestrado_free`).

## Left out
DL 340/2007 art. 5 n.º 1 a)–e) (contents of the request), n.º 6; DL 246/2007 art. 9 n.ºs 1, 3, 5 (budget
consignment and payment procedure); DL 54/2018 art. 20 n.ºs 1–3, 5, 8, 9, art. 20-A n.ºs 1–2, 4–6, 8,
art. 22 n.ºs 3, 6, art. 25 n.ºs 2, 4, 6, 7, art. 32 n.ºs 1, 2, 4, 5, art. 33 n.ºs 1–5 (competences and contents);
DLR 2/1999/A art. 8 n.ºs 1–3 (definitions and renvois), art. 9 n.ºs 1–3; DLR 47/2008/A art. 28 n.ºs 1, 3, 5,
8, 9, 11–16 and art. 30 n.º 3 (organisation and remuneration); DL 79/2014 art. 11 n.ºs 1, 2, 4 (principles).
-/

namespace Law.Acts.Varios.P1801

open Law Law.Date Law.Prazos

/-- The end of a period of an administrative procedure, passed from a Saturday, Sunday or holiday to
the next working day. Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def passaFimAdm (fim : Date) : Date := Date.ofDays (roll calendario.opn fim.toDays)

/-! ## DL 340/2007 art. 4 — adaptation of existing quarries -/

/-- Source: DL 340/2007 [decreto] art. 4 n.º 1 a) (vigor 1900-01-01). The vistoria must be requested
within six months of the entry into force, the end passing as in `passaFimAdm`. -/
def vistoriaRequestInTime (entry request : Date) : Bool :=
  decide (request ≤ passaFimAdm (addMonths entry 6))

/-- In force on 13 October 2007, the six months end on Sunday, 13 April 2008: Monday is in time. -/
example : vistoriaRequestInTime ⟨2007, 10, 13⟩ ⟨2008, 4, 14⟩ = true := by
  decide +kernel

/-- Source: DL 340/2007 [decreto] art. 4 n.º 1 b) (vigor 1900-01-01). Proposal of the technical
officer and provision of the caução within six months of the approval of the quarry plan, the end
passing as in `passaFimAdm`. -/
def officerAndCaucaoInTime (planApproval act : Date) : Bool :=
  decide (act ≤ passaFimAdm (addMonths planApproval 6))

/-- Approved on 2 May 2008, the six months end on Sunday, 2 November: Monday the 3rd is in time. -/
example : officerAndCaucaoInTime ⟨2008, 5, 2⟩ ⟨2008, 11, 3⟩ = true := by
  decide +kernel

/-- Source: DL 340/2007 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Periods set after the vistoria "não podem
exceder os 12 meses". -/
def conditionsPeriodLawful (months : Nat) : Bool := months ≤ 12

inductive QuarryTrack
  | dispensed       -- n.º 3
  | adaptation      -- n.ºs 1–2
  | regularisation  -- n.º 4 → art. 5
  deriving DecidableEq, Repr

/-- Source: DL 340/2007 [decreto] art. 4 n.ºs 3–4 (vigor 1900-01-01). Processes approved before, or
within 180 days of, the entry into force are dispensed; quarries without a licence go to art. 5.
With no approval the track is the one of n.ºs 1-4 at once, although the quarry may still be
dispensed until the 180 days end. -/
def quarryTrack (entry : Date) (approval : Option Date) (licensed : Bool) : QuarryTrack :=
  match approval with
  | some a => if a ≤ entry.addDays 180 then .dispensed
              else if licensed then .adaptation else .regularisation
  | none => if licensed then .adaptation else .regularisation

/-! ## DL 340/2007 art. 5 — unlicensed quarries -/

/-- Source: DL 340/2007 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Request for adaptation within six
months, the end passing as in `passaFimAdm`. -/
def regularisationRequestInTime (entry request : Date) : Bool :=
  decide (request ≤ passaFimAdm (addMonths entry 6))

/-- In force on 13 October 2007, a request of Monday, 14 April 2008, is in time. -/
example : regularisationRequestInTime ⟨2007, 10, 13⟩ ⟨2008, 4, 14⟩ = true := by
  decide +kernel

/-- Source: DL 340/2007 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Licensing entity notifies the members'
entities within 8 working days of receipt (day numbers). -/
def notifyEntitiesBy (C : Cal) (receipt : Nat) : Nat := addC C.biz receipt 8

/-- Source: DL 340/2007 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Five working days to name the
representative. -/
def nameRepresentativeBy (C : Cal) (notified : Nat) : Nat := addC C.biz notified 5

/-- Source: DL 340/2007 [decreto] art. 5 n.º 5 (vigor 1900-01-01). First meeting within 15 working days of the
constitution. -/
def firstMeetingBy (C : Cal) (constituted : Nat) : Nat := addC C.biz constituted 15

theorem group_meeting_latest (C : Cal) (receipt : Nat) :
    firstMeetingBy C (nameRepresentativeBy C (notifyEntitiesBy C receipt)) = addC C.biz receipt 28 := by
  simp only [firstMeetingBy, nameRepresentativeBy, notifyEntitiesBy, ← addC_add]

/-- Votes in favour of the proposed decision of the three members of n.º 2. -/
structure GroupVotes where
  dre : Bool
  camara : Bool
  /-- CCDR or ICNB, I. P. (n.º 2 c)) -/
  ambiental : Bool
  deriving DecidableEq, Repr

def GroupVotes.inFavour (v : GroupVotes) : Nat :=
  (if v.dre then 1 else 0) + (if v.camara then 1 else 0) + (if v.ambiental then 1 else 0)

inductive RegDecision | favourable | conditional | unfavourable
  deriving DecidableEq, Repr

/-- Source: DL 340/2007 [decreto] art. 5 n.ºs 7–8 (vigor 1900-01-01). A decision is adopted by majority; a
conditional decision resulting from the need to make the quarry compatible with plans, public-utility
restrictions or Natura 2000 also needs the votes of the câmara and of the CCDR/ICNB. -/
def decisionAdopted (d : RegDecision) (compatibilityNeeded : Bool) (v : GroupVotes) : Bool :=
  decide (2 ≤ v.inFavour) &&
    (!(d == .conditional && compatibilityNeeded) || (v.camara && v.ambiental))

/-- Source: DL 340/2007 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Six months for the site visit and
twelve for the decision, from the constitution of the group (reading); both ends pass as in
`passaFimAdm`. -/
def visitDeadline (constituted : Date) : Date := passaFimAdm (addMonths constituted 6)
def decisionDeadline (constituted : Date) : Date := passaFimAdm (addMonths constituted 12)

/-- The visit of a group of 2 May 2008 and the decision of one of 18 January 2008 would end on a
Sunday: each passes to the Monday. -/
example : visitDeadline ⟨2008, 5, 2⟩ = ⟨2008, 11, 3⟩ ∧
    decisionDeadline ⟨2008, 1, 18⟩ = ⟨2009, 1, 19⟩ := by
  decide +kernel

/-- Source: DL 340/2007 [decreto] art. 5 n.º 9 (vigor 1900-01-01). After a favourable or conditional decision,
the period fixed for the licence application lies between six months and one year. -/
def applicationPeriodLawful (months : Nat) : Bool := 6 ≤ months && months ≤ 12

/-- Source: DL 340/2007 [decreto] art. 5 n.º 10 (vigor 1900-01-01). Provisional exploitation after a conditional
decision, until the licence is issued and at most one year from the notification. -/
def provisionalAllowed (d : RegDecision) (notification today : Date) (licenceIssued : Bool) : Bool :=
  d == .conditional && !licenceIssued && decide (today ≤ addMonths notification 12)

/-- Source: DL 340/2007 [decreto] art. 5 n.º 10 (vigor 1900-01-01). At the end of the year without the
compatibilização, the licensing entity notifies the closure of the site. -/
def closureNoticeDue (d : RegDecision) (notification today : Date) (compatibilised : Bool) : Bool :=
  d == .conditional && !compatibilised && decide (addMonths notification 12 < today)

/-- Source: DL 340/2007 [decreto] art. 5 n.º 11 (vigor 1900-01-01). After an unfavourable decision, the closure
period is fixed between 6 and 18 months. -/
def closurePeriodLawful (months : Nat) : Bool := 6 ≤ months && months ≤ 18

/-- Source: DL 340/2007 [decreto] art. 5 n.º 12 (vigor 1900-01-01). Non-compliance with the n.º 11 conditions
leads to closure after the period granted to finish the recovery works. -/
def closureEnforced (conditionsMet : Bool) (finishingPeriodOver : Bool) : Bool :=
  !conditionsMet && finishingPeriodOver

theorem n8_votes_give_majority (v : GroupVotes) (h : v.camara = true ∧ v.ambiental = true) :
    2 ≤ v.inFavour := by
  obtain ⟨h1, h2⟩ := h
  cases v with
  | mk d c a => simp at h1 h2; subst h1; subst h2; cases d <;> decide

theorem n8_camara_veto (v : GroupVotes) (hc : v.camara = false) :
    decisionAdopted .conditional true v = false := by
  cases v; simp_all [decisionAdopted]

/-! ## DL 246/2007 — coins -/

/-- Source: DL 246/2007 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Part or all of the differential between face
value and production cost of issues distributed at face value may be allocated. -/
def allocationLawful (distributedAtFace : Bool) (face cost allocation : Cents) : Bool :=
  distributedAtFace && decide (0 ≤ allocation) && decide (allocation ≤ face - cost)

/-- Source: DL 246/2007 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Premium to credit institutions
"nunca superior a 5% do valor facial", for collector coins distributed to the public at face value
(`collectorAtFace`). -/
def premiumLawful (collectorAtFace : Bool) (face premium : Cents) : Bool :=
  collectorAtFace && decide (0 ≤ premium) && decide (premium * 100000 ≤ face * 5000)

/-- A premium of 5 % for a coin that is not distributed at face value is not one of n.º 4. -/
example : premiumLawful false 1000 50 = false ∧ premiumLawful true 1000 50 = true := by
  decide +kernel

theorem no_allocation_when_cost_exceeds_face (face cost a : Cents) (h : face ≤ cost)
    (hl : allocationLawful true face cost a = true) : a = 0 := by
  simp only [allocationLawful, Bool.true_and, Bool.and_eq_true, decide_eq_true_eq] at hl
  obtain ⟨h1, h2⟩ := hl
  unfold Cents at *; omega

/-- Physical measures, in any common unit (µm, mg). -/
structure CoinMeasures where
  thickness : Nat
  mass : Nat
  diameter : Nat
  deriving DecidableEq, Repr

/-- Source: DL 246/2007 [corpo] art. 15 n.º 1 a)–c) (vigor 1900-01-01). Replica requirements: at least double the
thickness or the mass; diameter at least 50 % larger or smaller; the word «Réplica» inscribed. -/
def replicaRequirements (orig rep : CoinMeasures) (replicaInscribed : Bool) : Bool :=
  (decide (2 * orig.thickness ≤ rep.thickness) || decide (2 * orig.mass ≤ rep.mass))
  && (decide (3 * orig.diameter ≤ 2 * rep.diameter) || decide (2 * rep.diameter ≤ orig.diameter))
  && replicaInscribed

/-- Source: DL 246/2007 [corpo] art. 15 n.ºs 1–2 (vigor 1900-01-01). Reproduction of withdrawn non-euro coins is
forbidden unless authorised by the State (DGTF, INCM heard) and the requirements are met; the authors' consent
(if any rights exist) is still needed. -/
def reproductionLawful (authorised : Bool) (orig rep : CoinMeasures) (replicaInscribed copyrightCleared : Bool) :
    Bool :=
  authorised && replicaRequirements orig rep replicaInscribed && copyrightCleared

theorem replica_diameter_gap (orig rep : CoinMeasures) (i : Bool)
    (h1 : orig.diameter < 2 * rep.diameter) (h2 : 2 * rep.diameter < 3 * orig.diameter) :
    replicaRequirements orig rep i = false := by
  simp only [replicaRequirements]
  have a : decide (3 * orig.diameter ≤ 2 * rep.diameter) = false := by simp; omega
  have b : decide (2 * rep.diameter ≤ orig.diameter) = false := by simp; omega
  simp [a, b]

/-- Source: DL 246/2007 [corpo] art. 18 n.ºs 1–2 (vigor 1900-01-01). The means used are seized whether or not
the coima of art. 16 n.º 1 is applied; the destruction proceeds go to the State net of INCM's costs. -/
def meansSeized (_coimaApplied : Bool) (meansUsed : Bool) : Bool := meansUsed
def stateProceeds (product inmcCosts : Cents) : Cents := max 0 (product - inmcCosts)

/-- Source: DL 246/2007 [corpo] art. 20 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c) (vigor
1900-01-01), counted back. Information to the Commission six months before the commemorative coins
enter circulation. -/
def commissionInfoInTime (sent circulation : Date) : Bool :=
  decide (sent ≤ mesesAntes circulation 6)

/-- Notice on 31 August for 28 February: the last day was 28 August. -/
example : commissionInfoInTime ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-! ## DL 54/2018 — inclusive education -/

structure Identification where
  /-- n.º 4 a): technical-pedagogical support for selective and additional measures needed -/
  selectiveOrAdditional : Bool
  /-- n.º 4 b): specialised resources needing integrated education/health/social intervention -/
  integrated : Bool
  /-- n.º 4 c): situation to signal to the CPCJ or MP -/
  atRisk : Bool
  /-- n.º 6: universal measures suffice -/
  universalSuffices : Bool
  deriving DecidableEq, Repr

inductive Routing | internalProcess | toELAI | signalCPCJorMP | universalByTeacher
  deriving DecidableEq, Repr

/-- Source: DL 54/2018 [corpo] art. 20 n.ºs 4, 6 (vigor 2026-11-04). Routing decided by the EMAEI members; if
universal measures suffice no other structure is mobilised (signalling kept, see header). -/
def routing (i : Identification) : List Routing :=
  (if i.universalSuffices then [.universalByTeacher]
   else (if i.selectiveOrAdditional then [.internalProcess] else [])
        ++ (if i.integrated then [.toELAI] else []))
  ++ (if i.atRisk then [.signalCPCJorMP] else [])

/-- Source: DL 54/2018 [corpo] art. 20 n.º 4 (vigor 2026-11-04). Three working days from the presentation of
the identification. -/
def routingBy (C : Cal) (presented : Nat) : Nat := addC C.biz presented 3

/-- Source: DL 54/2018 [corpo] art. 20-A n.º 7 (vigor 2026-11-04). In the n.º 4 a) case the EMAEI coordinator
designates the manager and requests the PDI within two working days of the referral. -/
def managerDesignationBy (C : Cal) (referral : Nat) : Nat := addC C.biz referral 2

inductive ManagerRole | groupOrClassTeacher | otherProfessional
  deriving DecidableEq, Repr

/-- Source: DL 54/2018 [corpo] art. 20-A n.º 3 (vigor 2026-11-04). Preferably the educator, class teacher or
diretor de turma; another professional when that is more adequate. -/
def managerRoleLawful (r : ManagerRole) (otherMoreAdequate : Bool) : Bool :=
  r == .groupOrClassTeacher || otherMoreAdequate

theorem universal_mobilises_no_structure (i : Identification) (h : i.universalSuffices = true) :
    Routing.internalProcess ∉ routing i ∧ Routing.toELAI ∉ routing i := by
  cases i; simp at h; subst h; constructor <;> simp [routing] <;> (try split) <;> simp

theorem identification_to_manager (C : Cal) (p : Nat) :
    managerDesignationBy C (routingBy C p) = addC C.biz p 5 := by
  simp only [managerDesignationBy, routingBy, ← addC_add]

/-- Source: DL 54/2018 [corpo] art. 22 n.ºs 1–2 (vigor 2026-11-04). Signature within five working days of the
conclusion of the PDI, by the parents and, when age, maturity and capacity allow, by the child. -/
def signatureBy (C : Cal) (concluded : Nat) : Nat := addC C.biz concluded 5
def pdiSigned (parentsSigned childCapable childSigned : Bool) : Bool :=
  parentsSigned && (!childCapable || childSigned)

/-- Source: DL 54/2018 [corpo] art. 22 n.ºs 4–5 (vigor 2026-11-04). Homologation by the director after formal
approval of the parents and hearing the conselho pedagógico, within ten working days. -/
def homologationAllowed (parentsApproved pedagogicalHeard : Bool) : Bool := parentsApproved && pedagogicalHeard
def homologationBy (C : Cal) (submitted : Nat) : Nat := addC C.biz submitted 10

theorem pdi_conclusion_to_homologation (C : Cal) (s : Nat) :
    homologationBy C (signatureBy C s) = addC C.biz s 15 := by
  simp only [homologationBy, signatureBy, ← addC_add]

/-- Source: DL 54/2018 [corpo] art. 25 n.ºs 1, 3, 5 (vigor 2026-11-04). With significant curricular adaptations
the transition is planned from at least three years before the compulsory-schooling age limit `limitAge`, and
the commitments are formalised at least one year before it. -/
def transitionCompliant (significantAdaptations : Bool) (limitAge : Nat) (birth planStart commitments : Date) :
    Bool :=
  !significantAdaptations ||
    (decide (planStart ≤ addMonths birth (12 * (limitAge - 3)))
      && decide (commitments ≤ addMonths birth (12 * (limitAge - 1))))

/-- Source: DL 54/2018 [corpo] art. 32 n.º 3 (vigor 2026-11-04). Manual within 30 days of entry into
force, the last one passing from a Sunday or holiday. -/
def manualDeadline (entry : Date) : Date := fimDoPrazo entry 30

/-- Source: DL 54/2018 [corpo] art. 33 n.ºs 6–8 (vigor 2026-11-04). Evaluation every five years,
counted from the last one (a reading: the text says only "A cada cinco anos"); first evaluation
within two years of entry into force; indicators portaria within 90 days. The last two ends pass
from a Sunday or holiday. -/
def nextPeriodicEvaluation (last : Date) : Date := addMonths last 60
def firstEvaluationDeadline (entry : Date) : Date := passaFim (addMonths entry 24)
def indicatorsPortariaDeadline (entry : Date) : Date := fimDoPrazo entry 90

/-- Each of these would end on Sunday, 31 May 2026, and passes to Monday, 1 June. -/
example : manualDeadline ⟨2026, 5, 1⟩ = ⟨2026, 6, 1⟩ ∧
    firstEvaluationDeadline ⟨2024, 5, 31⟩ = ⟨2026, 6, 1⟩ ∧
    indicatorsPortariaDeadline ⟨2026, 3, 2⟩ = ⟨2026, 6, 1⟩ := by
  decide +kernel

inductive SpecialSchoolRegime | newPortaria | priorLegislation
  deriving DecidableEq, Repr

/-- Source: DL 54/2018 [corpo] art. 37 n.ºs 1–2 (vigor 2019-09-14). Portaria within 30 days; until
published, the applicable legislation stays in force. The last day passes from a Sunday or
holiday. -/
def specialSchoolPortariaDeadline (entry : Date) : Date := fimDoPrazo entry 30

/-- Thirty days from 1 May 2026 end on Sunday the 31st, so on 1 June. -/
example : specialSchoolPortariaDeadline ⟨2026, 5, 1⟩ = ⟨2026, 6, 1⟩ := by
  decide +kernel
def specialSchoolRegime (portariaPublished : Bool) : SpecialSchoolRegime :=
  if portariaPublished then .newPortaria else .priorLegislation

/-! ## DLR 2/1999/A — Azores tax adaptation -/

/-- Source: DLR 2/1999/A [corpo] art. 4 n.º 1 (vigor 2021-06-05). Reduction of 30 % on the national IRS rates. -/
def irsReductionPct : Nat := 30
/-- Source: DLR 2/1999/A [corpo] art. 5 n.º 1 (vigor 2021-06-05). Reduction of 30 % on the national IRC rates. -/
def ircReductionPct : Nat := 30

/-- Reduced rate, exact, in units of 10⁻⁵ % (a milli-percent `Rate` times 100). -/
def reducedRateX100 (pct : Nat) (national : Rate) : Int := national * (100 - pct)

structure IrsPerson where
  residentAzores : Bool
  /-- definitive withholding on income of a person non-resident in any part of Portugal -/
  definitiveWithholdingNonResident : Bool
  /-- payer resident / seated in the Azores or PE there to which the income is imputed -/
  payerInAzores : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 2/1999/A [corpo] art. 4 n.º 2 a)–b) (vigor 2021-06-05). Who benefits from the IRS reduction. -/
def irsReductionApplies (p : IrsPerson) : Bool :=
  p.residentAzores || (p.definitiveWithholdingNonResident && p.payerInAzores)

/-- Source: DLR 2/1999/A [corpo] art. 4 n.º 1 (vigor 2021-06-05). Applicable IRS rate (×100). -/
def irsRateX100 (p : IrsPerson) (national : Rate) : Int :=
  if irsReductionApplies p then reducedRateX100 irsReductionPct national else national * 100

inductive IrcCase
  | azoresSeatOrPE           -- n.º 2 a)
  | multiCircunscription     -- n.º 2 b)
  | withholdingNonResident   -- n.º 2 c)
  | none
  deriving DecidableEq, Repr

/-- Source: DLR 2/1999/A [corpo] art. 5 n.ºs 2–4 (vigor 2021-06-05). IRC due, scaled by `100 · totalTurnover`
(exact): national tax `T`, the share `az/total` reduced by 30 % in case b); n.º 4 adds foreign turnover to the
Azores share when the PE centralising the accounts is there. Cases a) and c) take the full reduction. -/
def ircTaxScaled (c : IrcCase) (T : Cents) (azTurnover foreignTurnover total : Nat)
    (bookkeepingPEInAzores : Bool) : Int :=
  match c with
  | .azoresSeatOrPE | .withholdingNonResident => T * (100 - ircReductionPct) * total
  | .multiCircunscription =>
      let az := azTurnover + (if bookkeepingPEInAzores then foreignTurnover else 0)
      T * (100 * total - ircReductionPct * az)
  | .none => T * 100 * total

theorem irc_b_bounds (T : Cents) (az total : Nat) (hT : 0 ≤ T) (h : az ≤ total) :
    T * 70 * total ≤ ircTaxScaled .multiCircunscription T az 0 total false ∧
    ircTaxScaled .multiCircunscription T az 0 total false ≤ T * 100 * total := by
  simp only [ircTaxScaled, ircReductionPct, Bool.false_eq_true, ↓reduceIte, Nat.add_zero]
  simp only [Cents] at *
  push_cast
  have hz : (az : Int) ≤ total := by omega
  constructor
  · rw [Int.mul_assoc]; exact Int.mul_le_mul_of_nonneg_left (by omega) hT
  · rw [Int.mul_assoc T 100]; exact Int.mul_le_mul_of_nonneg_left (by omega) hT

inductive Island | saoMiguel | terceira | saoJorge | faial | pico | santaMaria | graciosa | flores | corvo
  deriving DecidableEq, Repr

/-- Source: DLR 2/1999/A [corpo] art. 6 n.º 1 a)–c) (vigor 2026-01-04). Base deduction rate by island. -/
def baseDeductionRate : Island → Rate
  | .saoMiguel | .terceira => 20000
  | .saoJorge | .faial | .pico => 30000
  | .santaMaria | .graciosa | .flores | .corvo => 40000

/-- Source: DLR 2/1999/A [corpo] art. 6 n.º 1 a) (vigor 2026-01-04). "majoração de 25 %" in Nordeste,
Povoação and Praia da Vitória (on São Miguel / Terceira), relative reading. -/
def deductionRate (i : Island) (majoratedConcelho : Bool) : Rate :=
  if majoratedConcelho && (i == .saoMiguel || i == .terceira) then baseDeductionRate i * 125 / 100
  else baseDeductionRate i

/-- Additive reading of the majoração (20 % + 25 %), for comparison. -/
def deductionRateAdditive (i : Island) (majoratedConcelho : Bool) : Rate :=
  if majoratedConcelho && (i == .saoMiguel || i == .terceira) then baseDeductionRate i + 25000
  else baseDeductionRate i

/-- Source: DLR 2/1999/A [corpo] art. 6 n.ºs 1, 2, 4 (vigor 2026-01-04). Deduction from the colecta, up to the
colecta, of the reinvested profits of sectors named in the annual budget, on eligible fixed assets
(in 10⁻⁵ cent). -/
def reinvestmentDeduction (sectorListed assetEligible : Bool) (colecta reinvested : Cents) (r : Rate) : Int :=
  if sectorListed && assetEligible then max 0 (min (colecta * 100000) (reinvested * r)) else 0

/-- Source: DLR 2/1999/A [corpo] art. 6 n.º 5 (vigor 2026-01-04). Usable in the year assessed and the three
subsequent ones. -/
def deductionUsableIn (assessed year : Nat) : Bool := assessed ≤ year && year ≤ assessed + 3

theorem deduction_le_colecta (s a : Bool) (colecta reinvested : Cents) (r : Rate) (hc : 0 ≤ colecta) :
    reinvestmentDeduction s a colecta reinvested r ≤ colecta * 100000 := by
  simp only [Cents] at *; unfold reinvestmentDeduction; split <;> omega

theorem relative_reading_keeps_remoteness :
    ∀ m, deductionRate .saoMiguel m < baseDeductionRate .saoJorge ∧
      deductionRate .terceira m < baseDeductionRate .saoJorge := by
  decide

theorem additive_reading_inverts_remoteness :
    deductionRateAdditive .saoMiguel true > baseDeductionRate .corvo := by decide

/-- Source: DLR 2/1999/A [corpo] art. 8 n.º 4 (vigor 1900-01-01). Specific plus ad valorem cigarette tax
(VAT excluded) must not exceed 40 % of the retail price including all taxes. -/
def cigaretteBurdenWithinCap (specific adValorem retailPrice : Cents) : Bool :=
  decide ((specific + adValorem) * 100 ≤ retailPrice * 40)

/-- Source: DLR 2/1999/A [corpo] art. 9 n.º 4 (vigor 2024-12-31). Relevant projects: value above the amount fixed
annually in the regional budget and recognised strategic relevance. -/
def relevantProject (value annualAmount : Cents) (strategic : Bool) : Bool :=
  decide (annualAmount < value) && strategic

/-- Source: DLR 2/1999/A [corpo] art. 9 n.º 5 (vigor 2024-12-31). The regulation can never accept a project
value below 50 % of the annual amount. -/
def regulationFloorRespected (value annualAmount : Cents) : Bool := decide (annualAmount ≤ 2 * value)

theorem n5_floor_never_binds (v a : Cents) (s : Bool) (ha : 0 ≤ a)
    (h : relevantProject v a s = true) : regulationFloorRespected v a = true := by
  simp only [relevantProject, regulationFloorRespected, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨h1, _⟩ := h
  unfold Cents at *; omega

/-! ## DLR 47/2008/A — Parque Natural de Santa Maria -/

inductive Vogal | governmentVogal | camaraVogal
  deriving DecidableEq, Repr

/-- Source: DLR 47/2008/A [decreto] art. 28 n.º 2 (vigor 1900-01-01). The director is replaced by the vogal he
indicates, failing that by the most senior one. -/
def directorSubstitute (indicated : Option Vogal) (mostSenior : Vogal) : Vogal := indicated.getD mostSenior

inductive Appointer | camaraVilaDoPorto | localAdministrationMember
  deriving DecidableEq, Repr

/-- Source: DLR 47/2008/A [decreto] art. 28 n.ºs 4, 6 (vigor 1900-01-01). The câmara's vogal is indicated by the
câmara, or by the member of Government for local administration if it fails to do so within the fixed period. -/
def camaraVogalAppointer (indicatedInTime : Bool) : Appointer :=
  if indicatedInTime then .camaraVilaDoPorto else .localAdministrationMember

/-- Source: DLR 47/2008/A [decreto] art. 28 n.º 7 (vigor 1900-01-01). Three-year renewable mandate. -/
def mandateEnd (start : Date) (renewals : Nat) : Date := addMonths start (36 * (renewals + 1))

/-- Source: DLR 47/2008/A [decreto] art. 28 n.º 10 (vigor 1900-01-01). Deliberations with the director's casting
vote. -/
def councilResolution (votesFor votesAgainst : Nat) (directorFor : Bool) : Bool :=
  decide (votesAgainst < votesFor) || (decide (votesFor = votesAgainst) && directorFor)

theorem full_council_no_tie (f a : Nat) (h : f + a = 3) (d : Bool) :
    councilResolution f a d = decide (a < f) := by
  unfold councilResolution
  have : f ≠ a := by omega
  simp [this]

/-- Source: DLR 47/2008/A [decreto] art. 30 n.º 1 a)–p) (vigor 1900-01-01). The 15 seats of the conselho
consultivo (alíneas a) to p), there being no k)). -/
def consultiveSeats : List Char := ['a','b','c','d','e','f','g','h','i','j','l','m','n','o','p']

/-- Source: DLR 47/2008/A [decreto] art. 30 n.º 2 (vigor 1900-01-01). Extraordinary meeting convened by the
president, on his initiative or at the request of at least one third of the members. -/
def extraordinaryMeeting (presidentInitiative : Bool) (requesting : Nat) : Bool :=
  presidentInitiative || decide (consultiveSeats.length ≤ 3 * requesting)

theorem consultive_one_third :
    extraordinaryMeeting false 5 = true ∧ extraordinaryMeeting false 4 = false := by decide

/-- Source: DLR 47/2008/A [decreto] art. 34 (vigor 1900-01-01). The plan's elaboration must start
within one year of the entry into force, the end passing from a Sunday or holiday. -/
def planStartInTime (entry start : Date) : Bool :=
  decide (start ≤ passaFim (addMonths entry 12))

/-- In force on 8 November 2008, the year ends on Sunday, 8 November 2009: Monday is in time. -/
example : planStartInTime ⟨2008, 11, 8⟩ ⟨2009, 11, 9⟩ = true := by
  decide +kernel

/-! ## DL 79/2014 — teacher training -/

/-- Source: DL 79/2014 [decreto] art. 11 n.º 3 (vigor 2025-02-15). Alternative report open to candidates with at
least 6 complete years of teaching service rated at least Bom in the last 10 years in the area; `svc k` = the
k-th year back (k < 10) qualifies. -/
def qualifyingYears (svc : Nat → Bool) : Nat := ((List.range 10).filter svc).length
def reportAlternativeOpen (svc : Nat → Bool) : Bool := decide (6 ≤ qualifyingYears svc)

theorem qualifying_years_le_ten (svc : Nat → Bool) : qualifyingYears svc ≤ 10 := by
  unfold qualifyingYears
  exact Nat.le_trans (List.length_filter_le _ _) (by simp)

structure Credits where
  docencia : Nat
  geral : Nat
  didaticas : Nat
  pratica : Nat
  deriving DecidableEq, Repr

def Credits.sum (c : Credits) : Nat := c.docencia + c.geral + c.didaticas + c.pratica

structure CycleRule where
  total : Nat
  minima : Credits
  deriving DecidableEq, Repr

def CycleRule.valid (r : CycleRule) (c : Credits) : Bool :=
  c.sum == r.total && decide (r.minima.docencia ≤ c.docencia) && decide (r.minima.geral ≤ c.geral)
  && decide (r.minima.didaticas ≤ c.didaticas) && decide (r.minima.pratica ≤ c.pratica)

def CycleRule.free (r : CycleRule) : Nat := r.total - r.minima.sum

/-- Source: DL 79/2014 [decreto] art. 13 n.º 1 (vigor 2025-02-15). Licenciatura in Educação Básica: 180 credits,
minima 125 / 15 / 15 / 15. -/
def licenciatura : CycleRule := ⟨180, ⟨125, 15, 15, 15⟩⟩

structure Docencia where
  portugues : Nat
  matematica : Nat
  ciencias : Nat
  educacaoArtistica : Nat
  educacaoFisica : Nat
  deriving DecidableEq, Repr

/-- Source: DL 79/2014 [decreto] art. 13 n.º 2 (vigor 2025-02-15). Minima in the área de docência: 30 each, the
artistic-and-physical block with at least 20 in Educação Artística and 8 in Educação Física. -/
def docenciaValid (d : Docencia) : Bool :=
  decide (30 ≤ d.portugues) && decide (30 ≤ d.matematica) && decide (30 ≤ d.ciencias)
  && decide (30 ≤ d.educacaoArtistica + d.educacaoFisica)
  && decide (20 ≤ d.educacaoArtistica) && decide (8 ≤ d.educacaoFisica)

/-- Source: DL 79/2014 [decreto] art. 14 n.ºs 1–4 (vigor 2023-11-30). Master's specialities: Pré-Escolar 90
(6/6/24/41), 1.º Ciclo 90 (18/6/21/41), Pré-Escolar e 1.º Ciclo 120 (18/6/36/54), 1.º Ciclo and 2.º Ciclo
(Português/HGP or Matemática/CN) 120 (27/6/30/54). -/
def mestradoPreEscolar : CycleRule := ⟨90, ⟨6, 6, 24, 41⟩⟩
def mestrado1Ciclo : CycleRule := ⟨90, ⟨18, 6, 21, 41⟩⟩
def mestradoPreEscolar1Ciclo : CycleRule := ⟨120, ⟨18, 6, 36, 54⟩⟩
def mestrado1e2Ciclo : CycleRule := ⟨120, ⟨27, 6, 30, 54⟩⟩

theorem licenciatura_free :
    licenciatura.minima.sum ≤ licenciatura.total ∧ licenciatura.free = 10 ∧
    docenciaValid ⟨30, 30, 30, 22, 8⟩ = true ∧ 30 + 30 + 30 + 30 ≤ licenciatura.minima.docencia := by
  decide

theorem mestrado_free :
    [mestradoPreEscolar, mestrado1Ciclo, mestradoPreEscolar1Ciclo, mestrado1e2Ciclo].map CycleRule.free
      = [13, 4, 6, 3] ∧
    (∀ r ∈ [licenciatura, mestradoPreEscolar, mestrado1Ciclo, mestradoPreEscolar1Ciclo, mestrado1e2Ciclo],
      r.valid { r.minima with docencia := r.minima.docencia + r.free } = true) := by
  decide

end Law.Acts.Varios.P1801
