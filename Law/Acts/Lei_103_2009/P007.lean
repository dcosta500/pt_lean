import Law.Common
import Law.Idades.Ages
import Law.Prazos.Counting

/-!
# Lei 103/2009 (apadrinhamento civil), selected articles

## Articles formalized
* 4: who may sponsor (over 25, previously habilitated), subject to art. 11 n.º 5.
* 5: which children may be sponsored (n.º 1 general case, n.º 2 adoption-track children whose adoption is unviable).
* 10: who may take the initiative; patrono for the child over 12 (n.º 2); court ex officio (n.º 3).
* 14: required consents, the cases where they are not needed (n.º 2, 3), the court's dispensation (n.º 4) and the
  favourable opinion of the conselho de família under tutela (n.º 6).
* 15: duty of the CPCJ / segurança social to communicate to the court an initiative they judge inadequate.
* 19: homologation (n.º 1-2), where the petition is addressed (n.º 3), the 10-day period (n.º 5) and the
  composition of the court (n.º 6).
* 20: end of the support (integration verified, in any case 18 months after constitution).
* 33: entry into force the day after the regulating decree-law; 120-day period to regulate.

## Modelling choices and readings
* Judgment facts ("reais vantagens", "adopção inviável", "grave dificuldade em as ouvir", "não acautela
  suficientemente") are `Bool` inputs.
* "maiores de 25 anos" / "maior de 12 anos": the reading of "maior de N" is a parameter `older : Nat → Age → Prop`
  taken from `Law.Idades.Ages` (R1 completed, R2 strictly after the birthday, R3 more than N completed years).
  `sponsorAge_readings_differ` and `child12_readings_differ` give the exact cases where the readings differ.
* Art. 4 "sem prejuízo do disposto no n.º 5 do artigo 11.º": art. 11 n.º 5 (read from the DB) allows designating
  relatives, the "pessoa idónea", the foster family or the tutor. Whether this also waives the age and the
  habilitation requirement is not said; `canSponsor` has a flag `art11n5Waives` for both readings.
* Art. 5 n.º 2 ("Também pode ser apadrinhada"): whether the n.º 1 preamble condition ("reais vantagens") also
  applies is not said; `eligibleN2` takes a flag. The other n.º 1 condition (no "pressupostos da confiança com vista
  à adopção") cannot apply there, since n.º 2 presupposes the adoption track.
* Months (art. 14 n.º 4 e), art. 20 n.º 4) are counted as completed months elapsed (`Nat`); "passados 18 meses"
  is read as at least 18 completed months.
* Art. 19 n.º 5: the 10-day period is counted with `Law.Prazos.addC` over a day-counting predicate `c` supplied by
  the caller (the statute does not say which calendar rule applies).
* Art. 33 n.º 1: the 120-day period has no stated start; it is a parameter (the natural reading is the
  publication of this law, DR 177/2009 of 2009-09-11, shown in the DB header).

## Notes (not findings)
* Art. 14 n.º 2 lists "confiança judicial" and the adoption-track promotion measure but not "confiança
  administrativa", which art. 5 n.º 2 does list. So for a child under confiança administrativa the parents'
  consent remains necessary (unless dispensed under n.º 4). Confiança administrativa itself rests on the parents'
  agreement, so this looks deliberate: noted, not a finding. Theorem `n2_excludes_confiancaAdministrativa`.
* Art. 14 n.º 5 and 19 n.º 5 cross-refer correctly to each other.

## Findings
None.

## Left out
* Art. 10 n.º 1 c) and 14 n.º 5 depend on art. 12 n.º 3 habilitation agreements: an input flag.
* Art. 14 n.º 4 b) refers to CC art. 1978 n.º 1 c)-e): taken as a `Bool` input, not re-encoded.
* Art. 19 n.º 7-9 (voluntary jurisdiction, electronic processing, mediation) and art. 20 n.º 1-3 (aims and who
  supports) carry no decidable condition beyond what is modelled; art. 33 n.º 3 (training) likewise.
-/

namespace Law.Acts.Lei_103_2009.P007

open Law Law.Idades.Ages

/-! ## Art. 4: capacity to sponsor -/

/-- Source: Lei 103/2009 [corpo] art. 4 (vigor 1900-01-01). May sponsor: persons "maiores de 25 anos",
previously habilitated, "sem prejuízo do disposto no n.º 5 do artigo 11.º" (`art11n5Waives`: reading under which
a person designated under art. 11 n.º 5 needs neither condition). -/
def canSponsor (older : Nat → Age → Prop) (age : Age) (habilitated : Bool)
    (designatedUnder11n5 art11n5Waives : Bool) : Prop :=
  (older 25 age ∧ habilitated = true) ∨ (designatedUnder11n5 = true ∧ art11n5Waives = true)

/-- On the 25th birthday R1 lets the person sponsor, R2 and R3 do not; in the rest of the 26th year of life R2
also does, R3 not until the 26th birthday. -/
theorem sponsorAge_readings_differ :
    canSponsor completed ⟨25, 0⟩ true false false ∧ ¬ canSponsor olderR2 ⟨25, 0⟩ true false false ∧
    canSponsor olderR2 ⟨25, 1⟩ true false false ∧ ¬ canSponsor olderR3 ⟨25, 364⟩ true false false := by
  simp [canSponsor, completed, olderR2, olderR3]

/-- Without habilitation, only the waiving reading of art. 11 n.º 5 lets anyone sponsor. -/
theorem no_habilitation_needs_waiver (older : Nat → Age → Prop) (age : Age) (d w : Bool) :
    canSponsor older age false d w → d = true ∧ w = true := by
  intro h; rcases h with ⟨_, h⟩ | h
  · cases h
  · exact h

/-! ## Art. 5: capacity to be sponsored -/

/-- The situations of art. 5 n.º 1 a)-d). -/
inductive N1Situation
  | institutionalCare          -- a) medida de acolhimento em instituição
  | otherProtectionMeasure     -- b) outra medida de promoção e protecção
  | confirmedDanger            -- c) perigo confirmado em processo da CPCJ ou judicial
  | referredByArt10            -- d) encaminhada por iniciativa das pessoas/entidades do art. 10
  deriving DecidableEq, Repr

/-- Source: Lei 103/2009 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A child under 18 in one of the situations a)-d),
if sponsorship "apresente reais vantagens" and the "pressupostos da confiança com vista à adopção" are not met. -/
def eligibleN1 (age : Age) (situation : Option N1Situation) (realAdvantages adoptionPrerequisites : Bool) : Prop :=
  minor age ∧ situation.isSome ∧ realAdvantages = true ∧ adoptionPrerequisites = false

/-- Adoption-track measures of art. 5 n.º 2. -/
inductive AdoptionTrack
  | confiancaAdministrativa
  | confiancaJudicial
  | medidaConfiancaInstituicao   -- medida de promoção e protecção de confiança a instituição com vista a adopção
  | medidaConfiancaPessoa        -- ... a pessoa seleccionada para a adopção
  deriving DecidableEq, Repr

/-- Source: Lei 103/2009 [corpo] art. 5 n.º 2 (vigor 1900-01-01). A child under 18 on an adoption track may also be
sponsored when, after a reasoned reassessment, adoption is unviable (`n1AdvantageApplies`: reading under which
the "reais vantagens" condition of n.º 1 also applies). -/
def eligibleN2 (age : Age) (track : Option AdoptionTrack) (adoptionUnviable realAdvantages
    n1AdvantageApplies : Bool) : Prop :=
  minor age ∧ track.isSome ∧ adoptionUnviable = true ∧ (n1AdvantageApplies = true → realAdvantages = true)

/-- Art. 5 as a whole. -/
def eligible (age : Age) (situation : Option N1Situation) (track : Option AdoptionTrack)
    (realAdvantages adoptionPrerequisites adoptionUnviable n1AdvantageApplies : Bool) : Prop :=
  eligibleN1 age situation realAdvantages adoptionPrerequisites ∨
  eligibleN2 age track adoptionUnviable realAdvantages n1AdvantageApplies

/-- The two readings of n.º 2 differ exactly when sponsorship brings no real advantage. -/
theorem n2_readings_differ (age : Age) (t : AdoptionTrack) (h : minor age) :
    eligibleN2 age (some t) true false false ∧ ¬ eligibleN2 age (some t) true false true := by
  simp [eligibleN2, h]

/-- Nobody aged 18 or more is eligible, under any reading. -/
theorem adult_not_eligible (age : Age) (h : 18 ≤ age.y) s t a p u r :
    ¬ eligible age s t a p u r := by
  simp only [eligible, eligibleN1, eligibleN2, minor]; omega

/-! ## Art. 10: initiative -/

/-- Who may take the initiative (art. 10 n.º 1 a)-e)). -/
inductive Initiator
  | ministerioPublico
  | cpcj (processInCpcj : Bool)
  | segurancaSocial
  | habilitatedInstitution (art12n3Agreement : Bool)
  | parentOrGuardian            -- pais, representante legal, guarda de facto
  | child (age : Age)
  deriving Inhabited

/-- Source: Lei 103/2009 [corpo] art. 10 n.º 1 (vigor 2015-10-08). Legitimacy to take the initiative: the CPCJ
only in its own processes, an institution only if habilitated under art. 12 n.º 3, the child only if over 12. -/
def mayInitiate (older : Nat → Age → Prop) : Initiator → Prop
  | .ministerioPublico => True
  | .cpcj p => p = true
  | .segurancaSocial => True
  | .habilitatedInstitution a => a = true
  | .parentOrGuardian => True
  | .child age => older 12 age

/-- Source: Lei 103/2009 [corpo] art. 10 n.º 2 (vigor 2015-10-08). When the child over 12 takes the initiative,
the court appoints a patrono "a seu pedido". -/
def patronoAppointed (older : Nat → Age → Prop) (i : Initiator) (childRequests : Bool) : Prop :=
  match i with
  | .child age => older 12 age ∧ childRequests = true
  | _ => False

/-- Source: Lei 103/2009 [corpo] art. 10 n.º 3 (vigor 2015-10-08). The court may also constitute the sponsorship
ex officio, so a court process can start without any n.º 1 initiative. -/
def canStart (older : Nat → Age → Prop) (initiative : Option Initiator) (courtExOfficio : Bool) : Prop :=
  courtExOfficio = true ∨ ∃ i, initiative = some i ∧ mayInitiate older i

/-! ## Art. 14: consents -/

/-- The persons of art. 14 n.º 1 a)-e). -/
inductive Consenter
  | child                -- a) criança ou jovem maior de 12 anos
  | sponsorPartner       -- b) cônjuge não separado / unido de facto do padrinho ou madrinha
  | parent               -- c) pais, mesmo sem responsabilidades parentais e ainda que menores
  | legalRepresentative  -- d)
  | deFactoGuardian      -- e)
  deriving DecidableEq, Repr

/-- Facts on which art. 14 turns. -/
structure ConsentCase where
  childAge : Age
  sponsorHasPartner : Bool               -- n.º 1 b): spouse not separated, or unido de facto
  judicialOrMeasureConfianca : Bool      -- n.º 2: confiança judicial or adoption-track measure applied
  adoptionUnviable : Bool                -- n.º 2 via art. 5 n.º 2
  parentsInhibitedForCulpableBreach : Bool  -- n.º 3

/-- Source: Lei 103/2009 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Consent is needed from the persons a)-e);
the child only if over 12, the partner only if the sponsor has one. Source: Lei 103/2009 [corpo] art. 14 n.º 2
(vigor 1900-01-01). c)-e) not needed after confiança judicial or an adoption-track measure when art. 5 n.º 2
applies. Source: Lei 103/2009 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Parents inhibited for culpable breach
with grave harm need not consent. -/
def consentNeeded (older : Nat → Age → Prop) (k : ConsentCase) : Consenter → Prop
  | .child => older 12 k.childAge
  | .sponsorPartner => k.sponsorHasPartner = true
  | .parent => ¬ (k.judicialOrMeasureConfianca = true ∧ k.adoptionUnviable = true) ∧
      k.parentsInhibitedForCulpableBreach = false
  | .legalRepresentative => ¬ (k.judicialOrMeasureConfianca = true ∧ k.adoptionUnviable = true)
  | .deFactoGuardian => ¬ (k.judicialOrMeasureConfianca = true ∧ k.adoptionUnviable = true)

/-- Grounds for the court's dispensation, art. 14 n.º 4 a)-e). -/
structure DispensationFacts where
  incapableOrHardToHear : Bool        -- a) any n.º 1 person
  cc1978Grounds : Bool                -- b) CC art. 1978 n.º 1 c), d), e) grounds
  endangersChild : Bool               -- c) legal representative / guardian
  parentsTotallyInhibitedOther : Bool -- d) parents totally inhibited outside n.º 3
  measureApplied : Bool               -- e) a promotion and protection measure was applied
  dangerPersists : Bool               -- e) child cannot return because danger persists
  monthsSinceMeasureStart : Nat       -- e)

/-- Source: Lei 103/2009 [corpo] art. 14 n.º 4 (vigor 1900-01-01). The court may dispense the consent of person
`p`: a) anyone; b) c)-e) persons; c) representative or guardian who endanger the child; d) and e) parents (e:
measure applied, danger persists, 18 months after execution of the measure began). -/
def mayDispense (f : DispensationFacts) : Consenter → Prop
  | .child => f.incapableOrHardToHear = true
  | .sponsorPartner => f.incapableOrHardToHear = true
  | .parent => f.incapableOrHardToHear = true ∨ f.cc1978Grounds = true ∨
      f.parentsTotallyInhibitedOther = true ∨
      (f.measureApplied = true ∧ f.dangerPersists = true ∧ 18 ≤ f.monthsSinceMeasureStart)
  | .legalRepresentative => f.incapableOrHardToHear = true ∨ f.cc1978Grounds = true ∨ f.endangersChild = true
  | .deFactoGuardian => f.incapableOrHardToHear = true ∨ f.cc1978Grounds = true ∨ f.endangersChild = true

/-- Source: Lei 103/2009 [corpo] art. 14 n.º 6 (vigor 1900-01-01). Under tutela the conselho de família must give a
favourable opinion. Consents are satisfied when every needed consent is given or dispensed by the court. -/
def consentsSatisfied (older : Nat → Age → Prop) (k : ConsentCase) (given : Consenter → Bool)
    (dispensed : Consenter → Bool) (underTutela familyCouncilFavourable : Bool) : Prop :=
  (∀ p, consentNeeded older k p → given p = true ∨ dispensed p = true) ∧
  (underTutela = true → familyCouncilFavourable = true)

/-- The child who may take the initiative (art. 10 n.º 1 e)) is exactly the child whose consent is needed
(art. 14 n.º 1 a)), under the same reading of "maior de 12". -/
theorem initiative_iff_consent (older : Nat → Age → Prop) (k : ConsentCase) :
    mayInitiate older (.child k.childAge) ↔ consentNeeded older k .child := Iff.rfl

/-- At exactly 12 years and some days, R2 requires the child's consent and R3 does not. -/
theorem child12_readings_differ (k : ConsentCase) (h : k.childAge = ⟨12, 100⟩) :
    consentNeeded olderR2 k .child ∧ ¬ consentNeeded olderR3 k .child := by
  simp [consentNeeded, olderR2, olderR3, h]

/-- Under n.º 2 only the child and the sponsor's partner still have to consent. -/
theorem n2_leaves_child_and_partner (older : Nat → Age → Prop) (k : ConsentCase)
    (h1 : k.judicialOrMeasureConfianca = true) (h2 : k.adoptionUnviable = true) (p : Consenter)
    (hp : consentNeeded older k p) : p = .child ∨ p = .sponsorPartner := by
  cases p <;> simp_all [consentNeeded]

/-- Confiança administrativa (listed in art. 5 n.º 2) is not among the n.º 2 cases: the parents' consent stays
needed unless dispensed. -/
theorem n2_excludes_confiancaAdministrativa (older : Nat → Age → Prop) (k : ConsentCase)
    (h1 : k.judicialOrMeasureConfianca = false) (h3 : k.parentsInhibitedForCulpableBreach = false) :
    consentNeeded older k .parent := by
  simp [consentNeeded, h1, h3]

/-- The 18-month dispensation of n.º 4 e) is a cliff: one month earlier it is unavailable on that ground alone. -/
theorem dispense_e_cliff (f : DispensationFacts) (h0 : f.incapableOrHardToHear = false)
    (h1 : f.cc1978Grounds = false) (h2 : f.parentsTotallyInhibitedOther = false)
    (hm : f.measureApplied = true) (hd : f.dangerPersists = true) :
    mayDispense f .parent ↔ 18 ≤ f.monthsSinceMeasureStart := by
  simp [mayDispense, h0, h1, h2, hm, hd]

/-! ## Art. 15: communication to the court -/

/-- Source: Lei 103/2009 [corpo] art. 15 (vigor 1900-01-01). The CPCJ or segurança social (or habilitated
institution) must communicate to the court, with its opinion, an initiative by the parents/representative/guardian
or the child over 12 that it judges unable to satisfy the child's interest. -/
def mustCommunicate (older : Nat → Age → Prop) (initiator : Initiator) (receivedByCpcjOrSS judgedInadequate : Bool) :
    Prop :=
  receivedByCpcjOrSS = true ∧ judgedInadequate = true ∧
  (match initiator with
   | .parentOrGuardian => True
   | .child age => older 12 age
   | _ => False)

/-- An initiative of the Ministério Público never triggers art. 15. -/
theorem mp_no_communication (older : Nat → Age → Prop) (r j : Bool) :
    ¬ mustCommunicate older .ministerioPublico r j := by
  simp [mustCommunicate]

/-! ## Art. 19: process -/

/-- Source: Lei 103/2009 [corpo] art. 19 n.º 1 (vigor 2015-10-08). A compromisso signed at the CPCJ, segurança
social or habilitated institution goes to court for homologation; Source: Lei 103/2009 [corpo] art. 19 n.º 2
(vigor 2015-10-08). if the court judges it insufficient or non-compliant it may invite amendment before deciding. -/
def homologationStep (signedOutOfCourt insufficient : Bool) : String :=
  if signedOutOfCourt = false then "no homologation step"
  else if insufficient then "may invite amendment, then decide"
  else "decide on homologation"

/-- Where the petition goes. -/
inductive Addressee
  | cpcjOrCourtWithPendingProcess
  | mpSegurancaSocialOrInstitution
  deriving DecidableEq, Repr

/-- Source: Lei 103/2009 [corpo] art. 19 n.º 3 (vigor 2015-10-08). Art. 10 persons address the CPCJ or court where a
process on the same child is pending; otherwise the MP, segurança social or an art. 12 n.º 3 institution. -/
def addressee (pendingProcess : Bool) : Addressee :=
  if pendingProcess then .cpcjOrCourtWithPendingProcess else .mpSegurancaSocialOrInstitution

/-- Source: Lei 103/2009 [corpo] art. 19 n.º 5 (vigor 2015-10-08). When consent may be dispensed (art. 14 n.º 4),
the notified persons may plead in writing and offer evidence within 10 days of notification (`c`: which days
count). -/
def pleadingDeadline (c : Nat → Bool) (notification : Nat) : Nat := Law.Prazos.addC c notification 10

/-- Court composition of art. 19 n.º 6. -/
inductive Bench
  | singleJudge
  | judgePlusTwoSocialJudges
  deriving DecidableEq, Repr

/-- Source: Lei 103/2009 [corpo] art. 19 n.º 6 (vigor 2015-10-08). No evidence offered: juiz singular; evidence
offered: debate judicial before the judge presiding with two juízes sociais. -/
def bench (evidenceOffered : Bool) : Bench :=
  if evidenceOffered then .judgePlusTwoSocialJudges else .singleJudge

/-- With every calendar day counted, the deadline is 10 days after notification; any other counting is later. -/
theorem pleadingDeadline_bounds (c : Nat → Bool) (n : Nat) :
    pleadingDeadline (fun _ => true) n = n + 10 ∧ n + 10 ≤ pleadingDeadline c n :=
  ⟨Law.Prazos.addC_all n 10, Law.Prazos.addC_ge c n 10⟩

/-! ## Art. 20: support -/

/-- Source: Lei 103/2009 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Support belongs to the CPCJ when the compromisso
was signed in a process there; otherwise to the segurança social (which may delegate it, n.º 3). -/
def supportProvider (signedInCpcjProcess : Bool) : String :=
  if signedInCpcjProcess then "CPCJ" else "seguranca social (delegable)"

/-- Source: Lei 103/2009 [corpo] art. 20 n.º 4 (vigor 1900-01-01). Support ends when the responsible entity
concludes normal family integration has occurred and, in any case, 18 months after the bond was constituted. -/
def supportEnded (integrationVerified : Bool) (monthsSinceConstitution : Nat) : Prop :=
  integrationVerified = true ∨ 18 ≤ monthsSinceConstitution

/-- Support never lasts beyond 18 months, whatever the entity concludes. -/
theorem support_max_18 (i : Bool) (m : Nat) (h : ¬ supportEnded i m) : m < 18 := by
  simp only [supportEnded] at h; omega

/-! ## Art. 33: entry into force -/

/-- Source: Lei 103/2009 [corpo] art. 33 n.º 1 (vigor 1900-01-01). The habilitation of sponsors is to be regulated
by decree-law within 120 days (start of the period: `start`). -/
def regulationDue (start : Date) : Date := start.addDays 120

/-- Source: Lei 103/2009 [corpo] art. 33 n.º 2 (vigor 1900-01-01). The law enters into force the day after the
publication of the regulating decree-law. -/
def entryIntoForce (regulationPublished : Date) : Date := regulationPublished.addDays 1

/-- Under the reading that the period runs from the law's publication (2009-09-11), the regulation was due on
2010-01-09. -/
theorem regulationDue_from_publication : regulationDue ⟨2009, 9, 11⟩ = ⟨2010, 1, 9⟩ := by decide

end Law.Acts.Lei_103_2009.P007
