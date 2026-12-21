import Law.Common

/-!
# DLR 25/2016/A batch 007 — Azores museums regime: incorporation policy, inventory, rights of
preference and reversion, loans, coordination structure, accreditation and certification
procedures, contraordenações, accessory sanctions, entry into force

## Articles formalized (text read from `data/dre.sqlite3`)
* `[corpo] art. 12`: incorporation policy required, revised at least every five years
  (`incorporationPolicyCompliant`).
* `[corpo] art. 15`: mandatory inventory, documented ownership, the exceptional dispensation of
  immediate inventory (n.º 3) and the 30-day limit after incorporations under arts. 67, 68, 71
  (`inventoryOverdue`, `art15Compliant`).
* `[corpo] art. 66`: Region's preference on alienation / other real right over goods incorporated
  in a private museum, written communication on pain of nullity, 60 days (`regionHasPreference`,
  `disposalValid`, `regionWithinPeriod`); combined with art. 68 n.º 2 (read from the DB) for the
  municipality's successive window (`municipalityWithinPeriod`).
* `[corpo] art. 69`: network museums' preference in judicial sale / auction, 15 days, conflict
  settled by the direção regional, incorporation-policy condition, annulability
  (`judicialPreferenceMay`, `judicialPreferenceAnnullable`, `preferentMuseum`).
* `[corpo] art. 73`: reversion grounds and its cessation after 20 years or renunciation
  (`reversionAvailable`).
* `[corpo] art. 82`: loans only temporary and with security/conservation guaranteed, mandatory
  technical opinion, reinforced reasoning + publication when the decision departs from it,
  30 days' prior information for classified goods (`loanLawful`, `loanDecisionValid`).
* `[corpo] art. 104`: composition of the Plenário and of the Comissão Executiva, ≤ 3 consultants,
  president's casting vote, two-year mandate (`plenaryValid`, `plenarySize`, `plenaryPasses`).
* `[corpo] arts. 111, 133`: mandatory Plenário opinion; one-year deadline, extendable by six
  months for complexity (`procedureDeadlineMonths`, `procedureLate`, `instructionComplete`).
* `[corpo] arts. 113, 135`: technical report outcomes, corrective period ≤ 2 years, acceptance
  puts the applicant "em processo", refusal sends the report to the Plenário
  (`reportValid`, `afterReport`, `supportEligible`).
* `[corpo] arts. 115, 137`: written prior hearing of ≥ 20 days; who decides and how the decision
  is made public (`hearingOk`, `decider`, `publication`).
* `[corpo] arts. 122, 144`: monitoring triggers, five-yearly review, corrective measures within
  one year, exposure to cancellation (`reviewValid`, `exposedToCancellation`, `monitoringAllowed`).
* `[corpo] arts. 124, 146`: cancellation on request within 30 days, who may ask, effects
  (`mayRequestCancellation`, `cancellationLate`, `cancellationEffects`).
* `[corpo] arts. 126, 148`: six-month corrective notice for grounds a) and b) of arts. 125 / 147
  (read from the DB) when correctable (`correctiveNotice`).
* `[corpo] arts. 152, 153`: grave and simple contraordenação frames by offender and the list of
  offences (`graveFrame`, `simpleFrame`, `coimaOk`).
* `[corpo] art. 155`: at most one accessory sanction; suspension of accreditation ≤ 2 years
  (`accessoryValid`).
* `[corpo] art. 159`: entry into force 30 days after publication on 2016-11-22 (`entryIntoForce`).

## Triaged
none.

## Modelling choices
* Periods are elapsed counts (`Nat` days or months) from the trigger the text names; where the
  text names no trigger (art. 66 n.º 4, art. 69 n.º 2) the trigger is the communication / the sale
  and that is a modelling choice. Year anniversaries use `Law.Date` with `y + k`.
* Judgment facts (exceptional circumstances, "complexidade do procedimento", "passíveis de
  correção", goods within the incorporation policy) are `Bool` inputs.
* Amounts in cents (`Law.Cents`). RGCO limits (DL 433/1982 art. 17) are defined locally from the DB.
* Art. 82 n.º 6 refers to art. 14 of DLR 3/2015/A, which was not read: its fulfilment is an
  opaque `Bool` input.

## Theorems
* `art15_n4_overrides_exception`, `art15_n4_grace`: in art. 67/68/71 cases the exceptional
  dispensation is irrelevant, and the 30 days are a grace period compared with ordinary
  incorporations (where inventory is due at once unless n.º 3 applies).
* `preference_windows_disjoint`, `preference_chain_total`: Region (0..60] and municipality
  (60..120] never overlap.
* `loan_contrary_needs_publication`.
* `grave_max_eq_rgco`, `simple_max_eq_rgco_negligence`, `simple_min_above_rgco`,
  `negligent_grave_singular_eq_simple_max`, `negligent_grave_collective_vs_simple`: the frames
  against RGCO art. 17.
* `cancellation_ground_c_no_notice`, `collection_cancellation_milder`.
* `art135_n4_readings_differ` (note), `monitoring_readings_differ` (note).
* `grave_i_literal_empty`, `grave_i_intended_nonempty`: the wrong cross-reference of art. 152 i)
  (see Findings).

## Findings
* Art. 152 i) punishes «A utilização abusiva de denominação de museu prevista no artigo 94.º», but
  art. 94 (read from the DB) is the mandatory Plenário opinion on public-private partnerships and
  says nothing about denominations; the denomination rule is art. 87 n.os 2–3. The cross-reference
  is wrong. Not claimed: that no conduct falls under i). The alínea describes the conduct in its own
  words, and art. 87 has the rule. `grave_i_literal_empty` only shows that the cited art. 94 has no
  denomination to abuse; with art. 87 the alínea has content (`grave_i_intended_nonempty`).

## Notes (not findings)
* Art. 135 n.º 2 «medidas corretivas previstas no artigo anterior»: art. 134 has no corrective
  measures; the referent is plainly art. 135 n.º 1 (art. 113 n.º 2 has no cross-reference).
* Arts. 122 n.º 5 and 144 n.º 5 «medidas corretivas referidas no número anterior»: the measures are
  in n.º 3, not n.º 4. Obvious slip.
* Art. 135 n.º 4 sends the certification case to «os trâmites previstos no artigo 115.º»
  (accreditation: decision by the Government member, publication in Jornal Oficial) while
  art. 137 n.os 3–4 gives the certification decision to the diretor regional by despacho. Art. 137
  is the specific rule for certification; `art135_n4_readings_differ` shows what changes if read
  literally. Art. 146 n.º 2 likewise borrows art. 115 n.º 4 for the publication of cancellations
  of certification.
* Art. 152: the collective minimum 750,20 is not 10 × the singular minimum 75,20 (art. 153 keeps
  a ×100 ratio 3,76 / 376,00). No rule turns on the ratio.
* Art. 152 a) sanctions only art. 15 n.º 4; a late inventory in an ordinary incorporation is not
  a contraordenação. Policy choice, not an error.

## Left out
* Art. 104 n.os 4 and 7 (appointment procedures) and arts. 66 n.º 5 / 69 n.º 2 (who exercises)
  are recorded as enumerations only.
-/

namespace Law.Acts.DLR_25_2016_A.P007

open Law

/-- Anniversary `k` years after a date (same month and day). -/
def yearsAfter (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 12 — incorporation policy -/

/-- Source: DLR 25/2016/A [corpo] art. 12 n.º 2 (vigor 1900-01-01). Maximum interval between revisions of the incorporation policy, in years. -/
def policyRevisionYears : Nat := 5

/-- Source: DLR 25/2016/A [corpo] art. 12 (vigor 1900-01-01). The museum has an incorporation policy (approved, or proposed to its parent entity) and revised it within the last five years. -/
def incorporationPolicyCompliant (hasPolicy : Bool) (lastRevision today : Date) : Bool :=
  hasPolicy && decide (today ≤ yearsAfter lastRevision policyRevisionYears)

/-! ## Art. 15 — inventory and documentation -/

/-- How a cultural good was incorporated (only arts. 67, 68, 71 matter for art. 15 n.º 4). -/
inductive IncorporationMode
  | regionPreference     -- art. 67
  | municipalPreference  -- art. 68
  | expropriation        -- art. 71
  | ordinary
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 15 n.º 4 (vigor 1900-01-01). Fixed inventory deadline (days after incorporation) in the cases of arts. 67, 68 and 71. -/
def inventoryDeadline : IncorporationMode → Option Nat
  | .ordinary => none
  | _ => some 30

/-- Source: DLR 25/2016/A [corpo] art. 15 n.os 1, 3, 4 (vigor 1900-01-01). The inventory is overdue: past 30 days in art. 67/68/71 cases; otherwise due immediately unless exceptional circumstances (n.º 3) dispense it. -/
def inventoryOverdue (mode : IncorporationMode) (exceptional inventoried : Bool)
    (daysSinceIncorporation : Nat) : Bool :=
  if inventoried then false
  else match inventoryDeadline mode with
    | some d => decide (daysSinceIncorporation > d)
    | none => !exceptional

/-- Source: DLR 25/2016/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). Compliance with art. 15: ownership documented and inventory not overdue. -/
def art15Compliant (mode : IncorporationMode) (exceptional inventoried ownershipDocumented : Bool)
    (days : Nat) : Bool :=
  ownershipDocumented && !inventoryOverdue mode exceptional inventoried days

theorem art15_n4_overrides_exception (m : IncorporationMode) (h : m ≠ .ordinary) (inv : Bool)
    (d : Nat) : inventoryOverdue m true inv d = inventoryOverdue m false inv d := by
  cases m <;> simp_all [inventoryOverdue, inventoryDeadline]

/-- An ordinary incorporation without the n.º 3 exception is overdue from day 0; an art. 67/68/71
incorporation is not overdue for 30 days. -/
theorem art15_n4_grace (m : IncorporationMode) (h : m ≠ .ordinary) (d : Nat) (hd : d ≤ 30) :
    inventoryOverdue .ordinary false false d = true ∧ inventoryOverdue m false false d = false := by
  cases m <;> simp_all [inventoryOverdue, inventoryDeadline]

/-! ## Art. 66 — Region's right of preference (private museums) -/

/-- Kind of act over a good incorporated in a private museum. -/
inductive DisposalKind | alienation | otherRealRight | other
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 66 n.º 1 (vigor 1900-01-01). The Region has preference on alienation or constitution of another real right over a good incorporated in a private museum, whether or not classified or inventoried. -/
def regionHasPreference (privateMuseum incorporated : Bool) (k : DisposalKind) : Bool :=
  privateMuseum && incorporated && (k == .alienation || k == .otherRealRight)

/-- Source: DLR 25/2016/A [corpo] art. 66 n.os 2-3 (vigor 1900-01-01). Without written communication to the competent service the act is null. -/
def disposalValid (writtenCommunication : Bool) : Bool := writtenCommunication

/-- Source: DLR 25/2016/A [corpo] art. 66 n.º 4 (vigor 1900-01-01). Sixty-day period for the Region to exercise the preference (counted here from the communication). -/
def regionPreferenceDays : Nat := 60

/-- Source: DLR 25/2016/A [corpo] art. 66 n.os 1, 4 (vigor 1900-01-01). The Region may still exercise its preference. -/
def regionWithinPeriod (daysSinceCommunication : Nat) : Bool :=
  decide (daysSinceCommunication ≤ regionPreferenceDays)

/-- Source: DLR 25/2016/A [corpo] art. 68 n.º 2 (vigor 1900-01-01). The municipality has an identical period counted from the end of the Region's period (only if the Region did not prefer). -/
def municipalityWithinPeriod (regionExercised : Bool) (daysSinceCommunication : Nat) : Bool :=
  !regionExercised && decide (regionPreferenceDays < daysSinceCommunication) &&
    decide (daysSinceCommunication ≤ 2 * regionPreferenceDays)

theorem preference_windows_disjoint (d : Nat) (r : Bool) :
    ¬ (regionWithinPeriod d = true ∧ municipalityWithinPeriod r d = true) := by
  simp [regionWithinPeriod, municipalityWithinPeriod, regionPreferenceDays]
  omega

theorem preference_chain_total (d : Nat) :
    (regionWithinPeriod d || municipalityWithinPeriod false d) = decide (d ≤ 120) := by
  simp only [regionWithinPeriod, municipalityWithinPeriod, regionPreferenceDays]
  by_cases h1 : d ≤ 60 <;> by_cases h2 : d ≤ 120 <;> simp [h1, h2] <;> omega

/-! ## Art. 69 — preference in judicial sale and auction -/

/-- Source: DLR 25/2016/A [corpo] art. 69 n.º 2 (vigor 1900-01-01). Fifteen-day period (counted here from the sale). -/
def judicialPreferenceDays : Nat := 15

/-- Source: DLR 25/2016/A [corpo] art. 69 n.os 1-3 (vigor 1900-01-01). A network museum may exercise the preference within 15 days, any classification, only if the good fits its incorporation policy (art. 12). -/
def judicialPreferenceMay (networkMuseum withinPolicy : Bool) (daysSinceSale : Nat) : Bool :=
  networkMuseum && withinPolicy && decide (daysSinceSale ≤ judicialPreferenceDays)

/-- Source: DLR 25/2016/A [corpo] art. 69 n.º 4 (vigor 1900-01-01). The act of preference is annullable if exercised outside the policy or the good is not incorporated. -/
def judicialPreferenceAnnullable (withinPolicy incorporated : Bool) : Bool :=
  !withinPolicy || !incorporated

/-- Source: DLR 25/2016/A [corpo] art. 69 n.º 2 (vigor 1900-01-01). With one claimant it prefers; with several the direção regional chooses (`regionalChoice`). -/
def preferentMuseum {α : Type} (claimants : List α) (regionalChoice : List α → Option α) :
    Option α :=
  match claimants with
  | [] => none
  | [m] => some m
  | ms => regionalChoice ms

/-! ## Art. 73 — reversion -/

/-- Grounds of art. 73 n.º 1. -/
inductive ReversionGround
  | notClassified    -- a)
  | notIncorporated  -- b)
  | declassified     -- c)
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 73 (vigor 1900-01-01). Reversion may be demanded on a ground of n.º 1 unless renounced or twenty years have passed since publication of the declaração de utilidade pública. -/
def reversionAvailable (ground : Option ReversionGround) (dupPublication today : Date)
    (renounced : Bool) : Bool :=
  ground.isSome && !renounced && decide (today < yearsAfter dupPublication 20)

/-! ## Art. 82 — loans -/

/-- Facts about a proposed loan of incorporated cultural goods. -/
structure Loan where
  temporary : Bool
  securityGuaranteed : Bool
  conservationGuaranteed : Bool
  opinionIssued : Bool
  opinionFavourable : Bool
  granted : Bool
  speciallyReasoned : Bool
  publishedWithReasoningAndOpinion : Bool
  classifiedOrInClassification : Bool
  daysNoticeToCultureMember : Nat
  /-- Treasure / bem móvel de interesse público and expedition or export (n.º 6). -/
  exportOfTreasure : Bool
  /-- Compliance with art. 14 of DLR 3/2015/A (not read; opaque). -/
  dlr3_2015_art14Complied : Bool

/-- Source: DLR 25/2016/A [corpo] art. 82 n.os 3-4 (vigor 2021-11-25). A decision contrary to the technical opinion is valid only if specially reasoned and published together with the opinion. -/
def loanDecisionValid (l : Loan) : Bool :=
  if l.granted != l.opinionFavourable then l.speciallyReasoned && l.publishedWithReasoningAndOpinion
  else true

/-- Source: DLR 25/2016/A [corpo] art. 82 (vigor 2021-11-25). A granted loan is lawful: temporary, security and conservation guaranteed, prior opinion, valid decision, 30 days' notice for classified goods, art. 14 DLR 3/2015/A for exported treasures. -/
def loanLawful (l : Loan) : Bool :=
  l.temporary && l.securityGuaranteed && l.conservationGuaranteed && l.opinionIssued &&
  loanDecisionValid l &&
  (!l.classifiedOrInClassification || decide (l.daysNoticeToCultureMember ≥ 30)) &&
  (!l.exportOfTreasure || l.dlr3_2015_art14Complied)

theorem loan_contrary_needs_publication (l : Loan) (h : l.granted = true)
    (hop : l.opinionFavourable = false) (hpub : l.publishedWithReasoningAndOpinion = false) :
    loanLawful l = false := by
  simp [loanLawful, loanDecisionValid, h, hop, hpub]

/-! ## Art. 104 — coordination structure -/

/-- Variable parts of the Plenário. -/
structure Plenary where
  entityReps : Nat
  museumDirectors : Nat
  consultants : Nat

/-- Source: DLR 25/2016/A [corpo] art. 104 n.º 6 (vigor 1900-01-01). The Comissão Executiva has three museology technicians. -/
def execCommissionSize : Nat := 3

/-- Source: DLR 25/2016/A [corpo] art. 104 n.º 2 (vigor 1900-01-01). Plenário size: regional director, services director, entity representatives, museum directors, the Comissão Executiva, two collection representatives, consultants. -/
def plenarySize (p : Plenary) : Nat :=
  2 + p.entityReps + p.museumDirectors + execCommissionSize + 2 + p.consultants

/-- Source: DLR 25/2016/A [corpo] art. 104 n.º 2 c), d), g) (vigor 1900-01-01). One representative per tutelary entity, every network museum director, at most three consultants. -/
def plenaryValid (p : Plenary) (tutelaryEntities networkMuseums : Nat) : Bool :=
  p.entityReps == tutelaryEntities && p.museumDirectors == networkMuseums && decide (p.consultants ≤ 3)

/-- Source: DLR 25/2016/A [corpo] art. 104 n.º 2 a) (vigor 1900-01-01). The president (regional director) has a casting vote. -/
def plenaryPasses (yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (yes > no) || (decide (yes = no) && presidentYes)

/-- Source: DLR 25/2016/A [corpo] art. 104 n.º 3 (vigor 1900-01-01). Mandate of non-ex-officio members, renewable every two years. -/
def plenaryMandateYears : Nat := 2

/-! ## Arts. 111 / 133 — accreditation and certification: instruction and deadline -/

/-- Source: DLR 25/2016/A [corpo] art. 111 n.º 3 (vigor 1900-01-01). Accreditation deadline: one year, plus six months when extended for complexity. Same rule for certification in art. 133 n.º 3. -/
def procedureDeadlineMonths (complex extensionGranted : Bool) : Nat :=
  if complex && extensionGranted then 18 else 12

/-- Source: DLR 25/2016/A [corpo] art. 133 n.º 3 (vigor 1900-01-01). The (accreditation or certification) procedure is late. -/
def procedureLate (monthsElapsed : Nat) (complex extensionGranted : Bool) : Bool :=
  decide (monthsElapsed > procedureDeadlineMonths complex extensionGranted)

/-- Source: DLR 25/2016/A [corpo] art. 111 n.os 1-2 (vigor 1900-01-01). Instruction requires the request to the direção regional and the Plenário opinion; identical in art. 133 n.os 1-2. -/
def instructionComplete (addressedToRegionalDirectorate plenaryOpinion : Bool) : Bool :=
  addressedToRegionalDirectorate && plenaryOpinion

theorem procedure_max_18 (m : Nat) (c e : Bool) (h : m > 18) : procedureLate m c e = true := by
  cases c <;> cases e <;> simp [procedureLate, procedureDeadlineMonths] <;> omega

/-! ## Arts. 113 / 135 — technical report -/

/-- Conclusion of the technical report. -/
inductive ReportOutcome
  | grantable
  | corrective (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 113 n.º 1 (vigor 1900-01-01). Corrective period at most two years (24 months); same in art. 135 n.º 1. -/
def reportValid : ReportOutcome → Bool
  | .grantable => true
  | .corrective m => decide (m ≤ 24)

/-- Next step after the report. -/
inductive NextStep | toHearing | inProcess | plenaryThenHearing
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 113 n.os 3-4 (vigor 1900-01-01). Accepting the recommendations puts the applicant in process; refusing sends the report to the Plenário and then the hearing (art. 115). Same in art. 135 n.os 3-4. -/
def afterReport (o : ReportOutcome) (accepts : Bool) : NextStep :=
  match o with
  | .grantable => .toHearing
  | .corrective _ => if accepts then .inProcess else .plenaryThenHearing

/-- Source: DLR 25/2016/A [corpo] art. 135 n.º 2 (vigor 1900-01-01). When corrective measures apply, the applicant may receive specific support (e.g. contratos-programa); same in art. 113 n.º 2. -/
def supportEligible : ReportOutcome → Bool
  | .grantable => false
  | .corrective _ => true

/-! ## Arts. 115 / 137 — prior hearing and decision -/

/-- Kind of procedure. -/
inductive Procedure | accreditation | certification
  deriving DecidableEq, Repr

/-- Who takes the final decision. -/
inductive Decider | governmentCultureMember | regionalCultureDirector
  deriving DecidableEq, Repr

/-- How the decision is made public. -/
inductive Publication | jornalOficialAndNotification | despacho
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 115 n.º 2 (vigor 1900-01-01). Written prior hearing of at least twenty days; same in art. 137 n.º 2. -/
def hearingOk (written : Bool) (days : Nat) : Bool := written && decide (days ≥ 20)

/-- Source: DLR 25/2016/A [corpo] art. 115 n.º 3 (vigor 1900-01-01). Accreditation is decided by the Government member for culture; certification (art. 137 n.º 3) by the regional director. -/
def decider : Procedure → Decider
  | .accreditation => .governmentCultureMember
  | .certification => .regionalCultureDirector

/-- Source: DLR 25/2016/A [corpo] art. 137 n.º 4 (vigor 1900-01-01). Accreditation decisions are published in Jornal Oficial and notified (art. 115 n.º 4); certification decisions are exarated in despacho of the regional director. -/
def publication : Procedure → Publication
  | .accreditation => .jornalOficialAndNotification
  | .certification => .despacho

/-- Note: art. 135 n.º 4 read literally («trâmites previstos no artigo 115.º») routes a
certification case to the accreditation decider; art. 137 n.º 3 gives it to the director. -/
theorem art135_n4_readings_differ :
    decider .accreditation ≠ decider .certification ∧
    publication .accreditation ≠ publication .certification := by decide

/-! ## Arts. 122 / 144 — monitoring and five-yearly review -/

/-- Source: DLR 25/2016/A [corpo] art. 122 n.º 2 (vigor 1900-01-01). Review interval in years; same in art. 144 n.º 2. -/
def reviewYears : Nat := 5

/-- Outcome of the five-yearly review report. -/
inductive ReviewOutcome
  | renewed
  | corrective (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 122 n.º 3 (vigor 1900-01-01). Corrective measures must be adopted within one year at most; same in art. 144 n.º 3. -/
def reviewValid : ReviewOutcome → Bool
  | .renewed => true
  | .corrective m => decide (m ≤ 12)

/-- Source: DLR 25/2016/A [corpo] art. 122 n.º 5 (vigor 1900-01-01). Not adopting the corrective measures exposes the museum to cancellation; same for collections in art. 144 n.º 5. -/
def exposedToCancellation (o : ReviewOutcome) (adopted : Bool) : Bool :=
  match o with
  | .renewed => false
  | .corrective _ => !adopted

/-- Source: DLR 25/2016/A [corpo] art. 122 n.º 1 (vigor 1900-01-01). Museums: regular monitoring and whenever there is evidence of non-compliance. -/
def monitoringAllowedMuseum (regularAction evidence : Bool) : Bool := regularAction || evidence

/-- Source: DLR 25/2016/A [corpo] art. 144 n.º 1 (vigor 1900-01-01). Collections, literal reading: regular monitoring «sempre que haja evidência» of non-compliance. -/
def monitoringAllowedCollection (_regularAction evidence : Bool) : Bool := evidence

/-- Note: the two monitoring clauses differ for a regular action without evidence. -/
theorem monitoring_readings_differ :
    monitoringAllowedMuseum true false ≠ monitoringAllowedCollection true false := by decide

/-! ## Arts. 124 / 146 — cancellation on request -/

/-- Who asks for cancellation. -/
inductive Requester | museumItself | parentEntity
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 124 n.º 1 (vigor 1900-01-01). The museum may ask only if it has legal personality; the parent legal person always may. (For collections, art. 146 n.º 1: the holding entity.) -/
def mayRequestCancellation (r : Requester) (museumHasLegalPersonality : Bool) : Bool :=
  match r with
  | .museumItself => museumHasLegalPersonality
  | .parentEntity => true

/-- Source: DLR 25/2016/A [corpo] art. 124 n.º 2 (vigor 1900-01-01). The direção regional cancels within thirty days of the request; same in art. 146 n.º 2. -/
def cancellationLate (daysSinceRequest : Nat) (cancelled : Bool) : Bool :=
  !cancelled && decide (daysSinceRequest > 30)

/-- Effects of cancellation. -/
structure CancellationEffects where
  supportsLapse : Bool
  noPreference : Bool
  noTaxBenefits : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 124 n.º 3 (vigor 1900-01-01). Museum: supports lapse, no preference, no tax benefits. Source: DLR 25/2016/A [corpo] art. 146 n.º 3 (vigor 1900-01-01). Collection: supports lapse only. -/
def cancellationEffects : Procedure → CancellationEffects
  | .accreditation => ⟨true, true, true⟩
  | .certification => ⟨true, false, false⟩

theorem collection_cancellation_milder :
    (cancellationEffects .certification).noPreference = false ∧
    (cancellationEffects .accreditation).noPreference = true := by decide

/-! ## Arts. 126 / 148 — corrective notice -/

/-- Grounds for cancellation on the Region's initiative. -/
inductive CancellationGround
  | repeatedNonCompliance   -- a)
  | qualityDecrease         -- b)
  | unjustifiedRestriction  -- c)
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 125 (vigor 1900-01-01). Each ground leads to cancellation of the accreditation (art. 147 is the analogue for certification). -/
def cancelledOnGround (_g : CancellationGround) : Bool := true

/-- Source: DLR 25/2016/A [corpo] art. 126 (vigor 1900-01-01). For grounds a) and b), when correctable, notice to correct within at most six months; same for collections in art. 148. Returns the maximum period in months. -/
def correctiveNotice (g : CancellationGround) (correctable : Bool) : Option Nat :=
  if (g == .repeatedNonCompliance || g == .qualityDecrease) && correctable then some 6 else none

theorem cancellation_ground_c_no_notice (c : Bool) :
    correctiveNotice .unjustifiedRestriction c = none := by
  cases c <;> rfl

/-! ## Arts. 152 / 153 — contraordenações -/

/-- Offender type. -/
inductive Offender | singular | collective
  deriving DecidableEq, Repr

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents

/-- Source: DLR 25/2016/A [corpo] art. 152 (vigor 2021-11-25). Grave: 75,20–3.740,98 € (natural person) or 750,20–44.891,81 € (legal person). -/
def graveFrame : Offender → Frame
  | .singular => ⟨7520, 374098⟩
  | .collective => ⟨75020, 4489181⟩

/-- Source: DLR 25/2016/A [corpo] art. 153 (vigor 2021-11-25). Simple: 3,76–1.870,49 € (natural person) or 376,00–22.445,91 € (legal person). -/
def simpleFrame : Offender → Frame
  | .singular => ⟨376, 187049⟩
  | .collective => ⟨37600, 2244591⟩

/-- Offences of art. 152 a)–i). -/
inductive GraveOffence
  | art15n4 | art31 | art35Refusal | art36n345 | art37 | art38 | art75n1Despacho | art82
  | denominationArt94
  deriving DecidableEq, Repr

/-- Offences of art. 153 (f) revoked). -/
inductive SimpleOffence
  | art22n2 | art34Restrictions | art41n2 | art54n34 | art62n234 | art118
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 152 (vigor 2021-11-25). An amount is within the frame. -/
def coimaOk (f : Frame) (amount : Cents) : Bool := decide (f.min ≤ amount) && decide (amount ≤ f.max)

/-- Source: DL 433/1982 [corpo] art. 17 n.os 1-2 (vigor 2002-01-01). RGCO default maxima: 3740,98 € (singular), 44891,81 € (collective). -/
def rgcoMax : Offender → Cents
  | .singular => 374098
  | .collective => 4489181

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). RGCO default minimum for natural persons: 3,74 €. -/
def rgcoMinSingular : Cents := 374

/-- Source: DL 433/1982 [corpo] art. 17 n.º 3 (vigor 2002-01-01). RGCO default maxima for negligence: 1870,49 € / 22445,91 €. -/
def rgcoNegligentMax : Offender → Cents
  | .singular => 187049
  | .collective => 2244591

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). If the law does not distinguish dolo and negligence as to the maximum, negligence is punished up to half the maximum (floored to the cent). -/
def negligentCap (maxDolo : Cents) : Cents := maxDolo / 2

theorem grave_max_eq_rgco (o : Offender) : (graveFrame o).max = rgcoMax o := by cases o <;> rfl

theorem simple_max_eq_rgco_negligence (o : Offender) :
    (simpleFrame o).max = rgcoNegligentMax o := by cases o <;> rfl

theorem simple_min_above_rgco : rgcoMinSingular < (simpleFrame .singular).min := by decide

/-- Negligent grave offence by a natural person (art. 17 n.º 4 RGCO): cap equals the simple maximum. -/
theorem negligent_grave_singular_eq_simple_max :
    negligentCap (graveFrame .singular).max = (simpleFrame .singular).max := by decide

/-- For legal persons the half of 44.891,81 € is 22.445,905 €: one cent below the simple maximum. -/
theorem negligent_grave_collective_vs_simple :
    negligentCap (graveFrame .collective).max + 1 = (simpleFrame .collective).max := by decide

theorem frames_nonempty (o : Offender) :
    (graveFrame o).min ≤ negligentCap (graveFrame o).max ∧
    (simpleFrame o).min ≤ negligentCap (simpleFrame o).max := by
  cases o <;> decide

/-! ### Finding: art. 152 i) cites art. 94 -/

/-- Provisions relevant to the denomination offence. -/
inductive Provision | art87 | art94
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 87 n.os 2-3 (vigor 1900-01-01). Art. 87 restricts the use of the denominations «Museu Regional», «Museu de Ilha», «Museu Municipal». Source: DLR 25/2016/A [corpo] art. 94 (vigor 1900-01-01). Art. 94 only requires a Plenário opinion on partnerships: no denomination. -/
def providesDenomination : Provision → Bool
  | .art87 => true
  | .art94 => false

/-- Source: DLR 25/2016/A [corpo] art. 152 i) (vigor 2021-11-25). Abusive use of a museum denomination «prevista no artigo» `cited`. -/
def offenceIApplies (cited : Provision) (abusiveUse : Bool) : Bool :=
  abusiveUse && providesDenomination cited

/-- Finding, for the cross-reference only: art. 94, which art. 152 i) cites, has no rule on
denominations. This does not show that i) punishes nothing: its own words describe the conduct, and
the rule is in art. 87 n.os 2-3 (`grave_i_intended_nonempty`). -/
theorem grave_i_literal_empty (u : Bool) : offenceIApplies .art94 u = false := by
  cases u <;> rfl

/-- With art. 87, which has the rule on denominations, the offence of art. 152 i) covers the abusive
use. -/
theorem grave_i_intended_nonempty : offenceIApplies .art87 true = true := rfl

/-! ## Art. 155 — accessory sanctions -/

/-- Accessory sanctions of art. 155 n.º 1. -/
inductive AccessorySanction
  | seizure
  | subsidyDeprivation
  | tenderBan
  | accreditationSuspension (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 25/2016/A [corpo] art. 155 (vigor 1900-01-01). Together with a coima, at most one accessory sanction; suspension of accreditation lasts at most two years from the conviction. -/
def accessoryValid (coimaApplied : Bool) (s : List AccessorySanction) : Bool :=
  match s with
  | [] => true
  | [.accreditationSuspension m] => coimaApplied && decide (m ≤ 24)
  | [_] => coimaApplied
  | _ => false

theorem accessory_two_invalid (a b : AccessorySanction) (c : Bool) :
    accessoryValid c [a, b] = false := by
  cases a <;> cases b <;> rfl

/-! ## Art. 159 — entry into force -/

/-- Source: DLR 25/2016/A [corpo] art. 159 (vigor 1900-01-01). In force thirty days after publication (DR of 2016-11-22). -/
def entryIntoForce : Date := Date.addDays ⟨2016, 11, 22⟩ 30

example : entryIntoForce = ⟨2016, 12, 22⟩ := by decide

end Law.Acts.DLR_25_2016_A.P007
