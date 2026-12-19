import Law.Common
import Law.Prazos.Counting

/-!
# DL 82/2019 — identification of companion animals (SIAC), batch 007

## Articles formalized ([corpo])
4 (species subject to identification, 120-day presence), 5 (120-day deadline from birth, milk-incisor fallback,
breeders/establishments before leaving, prior identification before compulsory prophylaxis), 9 (registration
immediately after marking, manual form 15 days, proof valid 30 days, who may be titular), 11 (animals entering
the territory, optional registration, CRO after 15 days, transfer of exempt animals, voluntary registration),
13 (15-day communication of changes, dematerialised transfer), 16 (duties of the titular, 10-day period for
dangerous-breed dogs, 120-day stay; presumption of abandonment), 21 (coima frame 50 € – 3 740 € / 44 890 €,
attempt and negligence punishable), 24 (10/30/60 split of coima proceeds), 25 n.º 2 (proceeds collected in the
Autonomous Regions are regional revenue), 27 (annual dog licence, initial registration valid one year, 30 days
for dangerous dogs, fee ≤ 3 × taxa N, exemptions), 29 (transitional deadlines 12 / 36 months), 32 (entry into
force 120 days after publication on 2019-06-27).

## Modelling choices and readings
* Day periods are day numbers (`Date.toDays`); a period of `n` days from a trigger day `t` ends on day `t + n`
  (trigger excluded) and is met iff the act happens on or before that day. No weekend rolling is stated.
* Art. 32: publication day excluded, so entry into force = 2019-06-27 + 120 days = 2019-10-25 (`entryIntoForce`).
  Art. 29 "meses" counted with `Law.Prazos.addMonths` from that date.
* Art. 5 n.º 3 overrides the age-based deadline: for cães/gatos/furões leaving a breeder or authorised
  establishment, identification must precede leaving, whatever the age (`identDeadlineOk`).
* Judgment / external facts (whether a despacho under art. 4 n.º 2 exists, whether a vaccination campaign is
  declared, "insuficiência económica", dangerous-dog classification) are Bool inputs.
* Art. 21: only the frame is encoded (in cents); the list of conducts a)–i) is a `Conduct` enumeration, all
  sharing the same frame. Art. 21 n.º 2 "tentativa e negligência são puníveis" is a flag; the RGCO reduction
  for negligence is not reproduced here (not read in this session).

## Notes (not findings)
* Art. 9 n.º 5 reads «Só podem figurar ... como titulares ... as pessoas singulares ou coletivas, exceto nos
  seguintes casos». Every holder is a natural or legal person or not a person at all; read literally the
  exceptions a)–b) never widen the set of admissible titulares for persons (`art9_exceptions_idle_for_persons`),
  and only matter for holders without legal personality (e.g. an establishment as such). Consequently the
  correction duty of art. 29 n.º 5 (registrations in the name of a pessoa coletiva must be corrected "nos termos
  do n.º 5 do artigo 9.º") has an empty scope (`art29_n5_empty_scope`). Art. 29 n.º 5 was a spent transitional
  rule (deadline 2020-10-25), so this changes nothing today; noted as a drafting artefact.
* Art. 21 n.º 1 c) and d) overlap (art. 16 n.º 1 b) includes changes under art. 13); same frame, harmless.
  Art. 16 n.º 2 also refers the failure to report death/disappearance to DL 276/2001 (not read; not encoded).
* Art. 29 n.ºs 1–3, 5 are spent: the last deadline (n.º 2) ended on 2022-10-25 (`art29_deadlines`).
* Art. 9 n.º 2–3: the manual-registration window (15 days) ends before the proof expires (30 days), so a
  compliant vet always registers while the holder's proof is still valid (`manual_window_within_proof`).

## Findings
None.

## Left out
Art. 9 n.º 4, 6, art. 11 n.º 2 (who may register: lists of entities), art. 13 n.º 1, 6, art. 16 n.º 1 a), c), d),
g) as content of duties (encoded only as a Bool "duty breached" feeding art. 21 d)), art. 25 n.ºs 1 and 3
(regional competences, data integration), the EU regulations referred to.
-/

namespace Law.Acts.DL_82_2019.P007

open Law

/-! ## Art. 4 — who must be identified -/

inductive Species | cao | gato | furao | partB | other
  deriving DecidableEq, Repr

/-- Source: DL 82/2019 [corpo] art. 4 n.º 1, n.º 2 (vigor 1900-01-01). Identification is compulsory for cães,
gatos and furões; for part-B species or other companion species only if a DGAV despacho so determines
(sanitary grounds, a Bool input). -/
def identCompulsorySpecies (s : Species) (despacho : Bool) : Bool :=
  match s with
  | .cao | .gato | .furao => true
  | .partB | .other => despacho

/-- Source: DL 82/2019 [corpo] art. 4 n.º 3 (vigor 1900-01-01). The obligation covers animals born in Portugal
or present there for 120 days or more. -/
def presenceThreshold : Nat := 120

/-- Source: DL 82/2019 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Animal within the territorial scope. -/
def inScope (bornInPT : Bool) (daysPresent : Nat) : Bool :=
  bornInPT || decide (presenceThreshold ≤ daysPresent)

/-- Source: DL 82/2019 [corpo] art. 4 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Whether marking and registration
are compulsory. -/
def mustIdentify (s : Species) (despacho bornInPT : Bool) (daysPresent : Nat) : Bool :=
  identCompulsorySpecies s despacho && inScope bornInPT daysPresent

/-! ## Art. 5 — when -/

/-- Source: DL 82/2019 [corpo] art. 5 n.º 1 (vigor 1900-01-01). 120 days after birth. -/
def identDaysAfterBirth : Nat := 120

/-- How the deadline of art. 5 is determined. -/
structure IdentCase where
  /-- birth day number, if the exact date is known (n.º 2 otherwise) -/
  birth : Option Nat
  /-- day number the milk incisors were lost (n.º 2 fallback) -/
  milkTeethLost : Nat
  /-- cão/gato/furão ceded or sold from a breeder or authorised establishment (n.º 3) -/
  fromEstablishment : Bool
  /-- day number it leaves the installation of birth or housing -/
  leaves : Nat

/-- Source: DL 82/2019 [corpo] art. 5 n.º 1, n.º 2 (vigor 1900-01-01). Age-based last day: birth + 120 days, or
(birth date unknown) the loss of the milk incisors. -/
def ageDeadline (c : IdentCase) : Nat :=
  match c.birth with
  | some b => b + identDaysAfterBirth
  | none => c.milkTeethLost

/-- Source: DL 82/2019 [corpo] art. 5 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Identification on day `d` is timely:
by the age deadline, and, for animals leaving a breeder/establishment, before leaving ("independentemente da
sua idade"). -/
def identDeadlineOk (c : IdentCase) (d : Nat) : Bool :=
  decide (d ≤ ageDeadline c) && (!c.fromEstablishment || decide (d < c.leaves))

/-- Source: DL 82/2019 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Compulsory rabies vaccination or other
prophylaxis may be performed only on identified animals; the vet must identify first. Returns whether the
vet may proceed with the act now, and whether he must first mark and register. -/
def prophylaxisAllowed (declaredCompulsory identified : Bool) : Bool × Bool :=
  if declaredCompulsory then (identified, !identified) else (true, false)

/-- Art. 5 n.º 3 can bind earlier than the 120 days: a puppy from a breeder leaving at day 60 must be
identified before day 60 although the age deadline is day 120. -/
theorem establishment_earlier :
    identDeadlineOk ⟨some 0, 0, true, 60⟩ 90 = false ∧ identDeadlineOk ⟨some 0, 0, false, 60⟩ 90 = true := by
  decide

/-- Art. 5 n.º 3 never relaxes n.ºs 1–2. -/
theorem establishment_never_later (c : IdentCase) (d : Nat) (h : identDeadlineOk c d = true) :
    d ≤ ageDeadline c := by
  unfold identDeadlineOk at h
  simp at h
  exact h.1

/-! ## Art. 9 — registration in the SIAC -/

/-- Source: DL 82/2019 [corpo] art. 9 n.º 2 (vigor 2020-04-01). Manual form: the vet registers in the SIAC within
15 consecutive days. -/
def manualRegDays : Nat := 15

/-- Source: DL 82/2019 [corpo] art. 9 n.º 3 (vigor 2020-04-01). The proof handed to the titular is valid 30
consecutive days. -/
def proofValidityDays : Nat := 30

/-- Source: DL 82/2019 [corpo] art. 9 n.º 1, n.º 2 (vigor 2020-04-01). Registration on day `r` after marking on
day `m`: immediately (same day) when the SIAC is available; within 15 days with a manual form when it is not. -/
def registrationOk (siacAvailable : Bool) (m r : Nat) : Bool :=
  if siacAvailable then r == m else decide (m ≤ r ∧ r ≤ m + manualRegDays)

/-- Source: DL 82/2019 [corpo] art. 9 n.º 3 (vigor 2020-04-01). Proof of the manual form is valid on day `d`. -/
def proofValid (m d : Nat) : Bool := decide (m ≤ d ∧ d ≤ m + proofValidityDays)

theorem manual_window_within_proof (m r : Nat) (h : registrationOk false m r = true) :
    proofValid m r = true := by
  simp [registrationOk, proofValid, manualRegDays, proofValidityDays] at *
  omega

inductive HolderKind | singular | coletiva | nonPerson
  deriving DecidableEq, Repr

/-- Source: DL 82/2019 [corpo] art. 9 n.º 5 (vigor 2020-04-01). Admissible titulares in the SIAC: natural or legal
persons, "exceto" a) animals in an authorised establishment, b) public entities, rescue organisations or licensed
private-security firms. -/
def admissibleHolder (k : HolderKind) (inEstablishment publicOrRescueOrSecurity : Bool) : Bool :=
  match k with
  | .singular | .coletiva => true
  | .nonPerson => inEstablishment || publicOrRescueOrSecurity

theorem art9_exceptions_idle_for_persons (k : HolderKind) (hk : k ≠ .nonPerson) (a b : Bool) :
    admissibleHolder k a b = admissibleHolder k false false := by
  cases k <;> simp_all [admissibleHolder]

/-! ## Art. 11 — special situations -/

/-- Source: DL 82/2019 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Duly marked animals entering from abroad must be
registered if they stay 120 days or more. -/
def importedMustRegister (dulyMarked : Bool) (daysStay : Nat) : Bool :=
  dulyMarked && decide (presenceThreshold ≤ daysStay)

/-- Holder categories with optional registration. -/
inductive Holder | ordinary | forcesDog | research | cro
  deriving DecidableEq, Repr

/-- Source: DL 82/2019 [corpo] art. 11 n.º 3, n.º 4, n.º 6 (vigor 1900-01-01). Registration is optional for dogs of
the armed/security forces (if marked and equivalent records exist) and for animals in research centres, until
they are transmitted, when registration in the new titular's name is required. -/
def registrationOptional (h : Holder) (isDog markedWithRecords transmitted : Bool) : Bool :=
  match h with
  | .forcesDog => isDog && markedWithRecords && !transmitted
  | .research => !transmitted
  | _ => false

/-- Source: DL 82/2019 [corpo] art. 11 n.º 5 (vigor 1900-01-01). Unclaimed animals at a CRO are registered in the
CRO titular's name after the 15-day period (of Portaria 146/2017 art. 8 n.º 4, as referred). -/
def croUnclaimedDays : Nat := 15

/-- Source: DL 82/2019 [corpo] art. 11 n.º 5 (vigor 1900-01-01). Registration in the CRO's name is due on day `d`
for an animal collected on day `c` and not claimed. -/
def croRegisterDue (claimed : Bool) (c d : Nat) : Bool :=
  !claimed && decide (c + croUnclaimedDays < d)

/-- Source: DL 82/2019 [corpo] art. 11 n.º 7 (vigor 1900-01-01). A voluntarily registered animal of a species not
subject to identification becomes subject to the decree from registration. -/
def boundByDecree (compulsory voluntarilyRegistered : Bool) : Bool := compulsory || voluntarilyRegistered

/-! ## Art. 13 — changes -/

inductive ChangeEvent | transfer | residence | housing | disappearance | death
  deriving DecidableEq, Repr

/-- Source: DL 82/2019 [corpo] art. 13 n.º 2, n.º 3 (vigor 1900-01-01). Each event in a)–e) must be communicated to
the SIAC within 15 days. -/
def changeDays : Nat := 15

/-- Source: DL 82/2019 [corpo] art. 13 n.º 2, n.º 3 (vigor 1900-01-01). Communication on day `c` of an event on day
`e` is timely. -/
def changeTimely (_ev : ChangeEvent) (e c : Nat) : Bool := decide (c ≤ e + changeDays)

/-- Source: DL 82/2019 [corpo] art. 13 n.º 4 (vigor 1900-01-01). A dematerialised transfer is effective only when
the titular registered it and the new titular validated it. -/
def transferEffective (registeredByTitular validatedByNew : Bool) : Bool :=
  registeredByTitular && validatedByNew

/-! ## Art. 16 — duties -/

/-- Source: DL 82/2019 [corpo] art. 16 n.º 1 e) (vigor 2020-04-01). Dangerous-breed dog introduced for
reproduction: comply with DL 315/2009 art. 5 within 10 days of entry. -/
def dangerousEntryDays : Nat := 10

/-- Source: DL 82/2019 [corpo] art. 16 n.º 1 e) (vigor 2020-04-01). Timely compliance on day `c`, entry on day `e`. -/
def dangerousEntryTimely (e c : Nat) : Bool := decide (c ≤ e + dangerousEntryDays)

/-- Source: DL 82/2019 [corpo] art. 16 n.º 1 f) (vigor 2020-04-01). The titular must request registration of an
introduced animal staying 120 days or more (consistent with art. 11 n.º 1). -/
def mustRequestImportReg (subjectToIdent : Bool) (daysStay : Nat) : Bool :=
  subjectToIdent && decide (presenceThreshold ≤ daysStay)

/-- Source: DL 82/2019 [corpo] art. 16 n.º 2 (vigor 2020-04-01). Failure to report death or disappearance raises
the presumption of abandonment. -/
def presumedAbandoned (diedOrDisappeared reported : Bool) : Bool := diedOrDisappeared && !reported

/-! ## Art. 21 — coimas -/

inductive Agent | singular | coletiva
  deriving DecidableEq, Repr

/-- The conducts of art. 21 n.º 1 a)–i) (with the six subcases of e)). -/
inductive Conduct
  | a_unidentified | b_badRecord | c_noChangeUpdate | d_art16Duty
  | e_vet (i : Fin 6) | f_transponder | g_art13n6 | h_reg576Holder | i_reg576Vet
  deriving DecidableEq

/-- Source: DL 82/2019 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Frame (cents): minimum 50 €, maximum 3 740 €
(natural person) or 44 890 € (legal person), same for every conduct a)–i). -/
def frame (_c : Conduct) : Agent → Cents × Cents
  | .singular => (5000, 374000)
  | .coletiva => (5000, 4489000)

/-- Source: DL 82/2019 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Attempt and negligence are punishable. -/
def punishable (_completed _attempt _negligent : Bool) : Bool := true

/-- Source: DL 82/2019 [corpo] art. 21 n.º 1 (vigor 1900-01-01). A coima is within the frame. -/
def coimaInFrame (c : Conduct) (a : Agent) (x : Cents) : Bool :=
  decide ((frame c a).1 ≤ x ∧ x ≤ (frame c a).2)

theorem frame_nonempty (c : Conduct) (a : Agent) : (frame c a).1 < (frame c a).2 := by
  cases a <;> simp [frame]

/-! ## Arts. 24 and 25 n.º 2 — proceeds -/

/-- Shares of the proceeds, in milli-percent. -/
structure Split where
  autuante : Rate
  dgav : Rate
  estado : Rate
  regiao : Rate
  deriving DecidableEq, Repr

/-- Source: DL 82/2019 [corpo] art. 24 a), b), c) (vigor 1900-01-01). 10 % acting authority, 30 % DGAV, 60 % State.
Source: DL 82/2019 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Coimas collected in the Autonomous Regions are regional
revenue (100 %). -/
def proceedsSplit (collectedInRegion : Bool) : Split :=
  if collectedInRegion then ⟨0, 0, 0, 100000⟩ else ⟨10000, 30000, 60000, 0⟩

theorem split_total (r : Bool) :
    let s := proceedsSplit r; s.autuante + s.dgav + s.estado + s.regiao = 100000 := by
  cases r <;> decide

/-! ## Art. 27 — dog licence -/

/-- Source: DL 82/2019 [corpo] art. 27 n.º 2 (vigor 2022-06-28). The initial SIAC registration is valid as a
licence for one year from registration, except for dangerous or potentially dangerous dogs. -/
def registrationIsLicence (dangerous : Bool) : Bool := !dangerous

/-- Source: DL 82/2019 [corpo] art. 27 n.º 3 (vigor 2022-06-28). Dangerous dogs: licence within 30 days after SIAC
registration. -/
def dangerousLicenceDays : Nat := 30

/-- Source: DL 82/2019 [corpo] art. 27 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 2022-06-28). Whether a dog registered on day
`reg` (a `Date`) is licensed on `d`: exempt dogs (military, police, State security) need no licence; non-dangerous
dogs are covered by the registration for one year; dangerous dogs are in time within 30 days. `licensedUntil` is
the expiry of the last licence/renewal obtained, if any. -/
def licenceOk (exempt dangerous : Bool) (reg d : Date) (licensedUntil : Option Date) : Bool :=
  if exempt then true
  else
    let byLicence := match licensedUntil with | some u => decide (d ≤ u) | none => false
    let initial :=
      if dangerous then decide (d.toDays ≤ reg.toDays + dangerousLicenceDays)
      else decide (d < ⟨reg.y + 1, reg.m, reg.d⟩)
    byLicence || initial

/-- Source: DL 82/2019 [corpo] art. 27 n.º 5 (vigor 2022-06-28). Without hunting card, guard declaration or guide-dog
proof, a dog is licensed as a companion dog. -/
def licensedAsCompanion (huntingCard guardDecl guideDog : Bool) : Bool :=
  !(huntingCard || guardDecl || guideDog)

/-- Source: DL 82/2019 [corpo] art. 27 n.º 6, n.º 7, n.º 8, n.º 9 (vigor 2022-06-28). Licence fee set by the
assembleia de freguesia (input `fee`), capped at 3 × taxa N; zero for the statutory exemptions of n.º 7 a)–d) and
n.º 8 (economic insufficiency, adoption from CRO / zoophile association). Until approval, the previous values apply
(input). Returns `none` if the approved fee breaks the cap. -/
def licenceFee (fee taxaN : Cents) (exemptN7 insufficiency adoptedCRO : Bool) : Option Cents :=
  if exemptN7 || insufficiency || adoptedCRO then some 0
  else if fee ≤ 3 * taxaN then some fee else none

theorem licenceFee_le (fee taxaN x : Cents) (a b c : Bool) (h0 : 0 ≤ taxaN)
    (h : licenceFee fee taxaN a b c = some x) : x ≤ 3 * taxaN := by
  unfold licenceFee at h
  unfold Cents at *
  split at h
  · cases h; omega
  · split at h
    · cases h; assumption
    · cases h

/-! ## Arts. 32 and 29 — entry into force and transitional deadlines -/

/-- Source: DL 82/2019 [corpo] art. 32 (vigor 1900-01-01). Enters into force 120 days after publication
(DR 2019-06-27), publication day not counted. -/
def entryIntoForce : Date := Date.addDays ⟨2019, 6, 27⟩ 120

/-- Source: DL 82/2019 [corpo] art. 29 n.º 1, n.º 3, n.º 5 (vigor 1900-01-01). Dogs born before 2008-07-01, marked but
unregistered animals, and coletiva registrations: 12 months after entry into force. -/
def deadline12 : Date := Law.Prazos.addMonths entryIntoForce 12

/-- Source: DL 82/2019 [corpo] art. 29 n.º 2 (vigor 1900-01-01). Cats and ferrets born before entry into force:
36 months. -/
def deadline36 : Date := Law.Prazos.addMonths entryIntoForce 36

inductive TransitCase | oldDog | oldCatFerret | markedUnregistered | coletivaRecord
  deriving DecidableEq, Repr

/-- Source: DL 82/2019 [corpo] art. 29 n.º 1, n.º 2, n.º 3, n.º 5 (vigor 1900-01-01). Applicable transitional
deadline; `none` when the case is not covered (dog born on/after 2008-07-01, cat/ferret born after entry). -/
def transitDeadline (c : TransitCase) (birth : Date) : Option Date :=
  match c with
  | .oldDog => if birth < ⟨2008, 7, 1⟩ then some deadline12 else none
  | .oldCatFerret => if birth < entryIntoForce then some deadline36 else none
  | .markedUnregistered | .coletivaRecord => some deadline12

/-- Source: DL 82/2019 [corpo] art. 29 n.º 5 (vigor 1900-01-01). A record in the name of a pessoa coletiva needs
correction iff that titular is not admissible under art. 9 n.º 5. -/
def needsCorrection (inEstablishment publicOrRescueOrSecurity : Bool) : Bool :=
  !admissibleHolder .coletiva inEstablishment publicOrRescueOrSecurity

theorem art29_n5_empty_scope (a b : Bool) : needsCorrection a b = false := by
  cases a <;> cases b <;> rfl

/-- Source: DL 82/2019 [corpo] art. 29 n.º 4 (vigor 1900-01-01). Old Boletins Sanitários replace the DIAC if they bear
the marking number and the animal is correctly registered in the SIAC. -/
def boletimReplacesDIAC (issuedBeforeEntry hasMarkingNo correctlyRegistered : Bool) : Bool :=
  issuedBeforeEntry && hasMarkingNo && correctlyRegistered

theorem art29_deadlines :
    entryIntoForce = ⟨2019, 10, 25⟩ ∧ deadline12 = ⟨2020, 10, 25⟩ ∧ deadline36 = ⟨2022, 10, 25⟩ := by
  decide +kernel

/-- All transitional deadlines had passed at the DB snapshot. -/
theorem art29_spent (c : TransitCase) (b u : Date) (h : transitDeadline c b = some u) : u < snapshot := by
  obtain ⟨_, h12, h36⟩ := art29_deadlines
  have k12 : deadline12 < snapshot := by rw [h12]; decide
  have k36 : deadline36 < snapshot := by rw [h36]; decide
  cases c
  · simp only [transitDeadline] at h
    split at h
    · cases h; exact k12
    · cases h
  · simp only [transitDeadline] at h
    split at h
    · cases h; exact k36
    · cases h
  · simp only [transitDeadline] at h; cases h; exact k12
  · simp only [transitDeadline] at h; cases h; exact k12

end Law.Acts.DL_82_2019.P007
