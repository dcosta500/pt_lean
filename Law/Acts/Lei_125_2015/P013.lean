import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei n.º 125/2015 (Estatuto da Ordem dos Médicos Veterinários, OMV) — batch 013

## Articles formalized
* `decreto` art. 3 (transitional rules: organs and mandates in course, regulations, 180-day
  adaptation, mandate limits only for organs elected afterwards) and art. 6 (entry into force).
* `anexo2` (Estatuto da OMV): arts. 9, 19, 22, 23, 23-A, 24, 25, 27, 29, 34, 36, 40, 46, 56, 57-B,
  61, 63-A, 64, 70, 73, 77, 80.
Triaged: none.

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a 12 meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than twelve months from the day after the last one of
  them, and not only when one more month is complete.
* Periods in days are calendar days via `Law.Date.toDays`: `withinDays t a k` = `a` on or after `t`
  and at most `k` days later; "com a antecedência de k dias" = at least `k` days before.
  Long periods (years, months) are in months (ℕ) on an abstract month clock.
* Publication 2015-09-03 is the date in the DB header of the act (DR n.º 172/2015). Art. 6: entry into
  force = publication + 30 days = 2015-10-03; art. 3 n.º 3 counts 180 days from entry into force.
* Art. 22 n.º 2: the 8-year condition binds only the members of the conselho profissional e
  deontológico and of the conselho de supervisão "que sejam médicos veterinários inscritos"; the
  non-inscribed members of the conselho de supervisão (art. 57-B n.º 2 b)–c)) are outside n.º 1,
  which is read as permissive ("Podem ser eleitos"), not as an exhaustive eligibility list.
* Art. 22 n.º 3: the 40 % rule is checked on each list (n names, w women); the exception applies when
  the less represented sex is under 20 % of the electoral universe.
* Art. 23-A n.º 2 "três quartos dos membros da assembleia geral" = 4·fav ≥ 3·members; n.º 3 "a
  totalidade ou a maioria" = more than half of the organ's members (the totality is included).
* Art. 36: "um representante por cada 300" = ⌊n / 300⌋, with n.º 4 giving 1 when n < 300.
* Art. 40 "um terço" = 3·requesters ≥ seats; art. 46 "maioria dos seus membros" = more than half.
  Art. 57-B n.º 2 c) "maioria absoluta" of the four other voting members = at least 3.
  Art. 77 n.º 3 "maioria absoluta": the base (votes or members of the AG) is a parameter.
* Art. 73: the term is 5 years (60 months) or the longer criminal term; it starts at the moment fixed by
  n.º 4 for the kind of infraction; interruptions (n.º 9) restart it; suspensions (n.º 6) add their
  length. Suspension a) is bounded by the 1-year maximum of art. 70 n.º 4, b) by 2 years (n.º 7).
* Art. 80: gravity of the infraction, the qualified harm of n.ºs 5–6 and the culpability of n.º 3 are
  inputs. Fines in cents with the IAS as a parameter; suspension in months (3 to 120).

## Findings
* `post_revocation_election_conflict`, `post_revocation_election_conflict_example`: depends on the
  reading. After the AG revokes the mandate of the totality or majority of an organ, art. 23-A n.º 3
  orders «eleições, que devem ter lugar no prazo de 90 dias», while art. 25 n.º 1 says «As eleições
  para os diversos órgãos da Ordem realizam-se entre 1 e 20 de dezembro», with no exception, and no
  other article of the act provides for extraordinary elections.
  - Art. 25 n.º 1 covers every election of the Ordem: for every revocation between 1 March and 31
    August of any year, no election date satisfies both.
  - Art. 23-A n.º 3, later and only about the elections after a revocation, is the special rule and
    displaces the December window. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 22 n.º 2 (8 years for disciplinary and supervisory members) is within the 10-year cap of
  Lei 2/2013 art. 16 n.º 2 under either reading of "presidente" (`omv_seniority_within_lapp`).
* Art. 22 n.º 3 reproduces Lei 2/2013 art. 15 n.º 13; art. 23 matches art. 15 n.º 5
  (`omv_mandate_eq_lapp`); art. 57-B n.º 2 is the exact 40/40/20 split of art. 15-A n.º 3
  (`omv_supervision_split`); art. 80 n.ºs 7–9 reproduce Lei 2/2013 art. 18 n.ºs 3–5 for unpaid quotas
  (`omv_quota_eq_lapp`).
* Art. 80 n.º 8 lets culpable non-payment of quotas for more than 12 months lead to suspension, although
  n.º 5 limits suspension to grave infractions endangering life or gravely harmful to honour or
  property; n.º 8 is read as a special rule displacing n.º 5 as well as n.º 7.
* Art. 80 n.º 6 (expulsion for very grave infractions destroying professional dignity) does not repeat
  the harm condition of Lei 2/2013 art. 18 n.º 6 (life, physical integrity, honour, property); whether
  that is a conflict depends on reading 18 n.º 6 as a necessary condition. Recorded, not claimed.
* Art. 36 n.º 4 makes delegations with fewer than 300 members equal to those with 300–599
  (`small_delegation_cliff`). Art. 24 n.º 2 vs art. 25 n.º 2: the convocation may be published after
  the candidacy deadline (`convocation_after_candidacy_deadline`); the date itself is designated
  separately (art. 25 n.º 1), so this is a timing note only.
* Art. 3 n.º 4: mandates of organs elected before 2015-10-03 do not count for the limit of art. 23.
* Art. 73: with both interruptions and maximal suspension a procedure can last up to 3·T + 36 months
  after the start of the term (`omv_proc_bound`, 216 months for T = 60).

## Left out
Art. 3 n.ºs 1–2 only as Booleans; art. 9 n.ºs 1–2 (jurisdiction); art. 19 a)–e) (duties without
measure); art. 22 n.º 5 kept as named inputs; art. 24 n.ºs 1, 5 (form of candidacies); art. 27 n.ºs 1–2;
art. 34 n.ºs 2–3; art. 36 n.ºs 1–2; art. 56 n.º 1 a)–g), i)–n) as a list only; art. 57-B n.ºs 1, 3–4, 6;
art. 61 n.ºs 1–2; art. 64 n.º 1 kept as a Boolean; art. 70 n.ºs 1–3, 5, 7, 8; art. 77 n.ºs 1–2, 4;
art. 80 n.ºs 10, 12, 13.
-/

namespace Law.Acts.Lei_125_2015.P013

open Law
open Law.Profissoes

/-! ## Calendar helpers -/

/-- `act` happens on or after `trigger` and at most `k` calendar days later. -/
def withinDays (trigger act : Date) (k : Nat) : Prop :=
  trigger.toDays ≤ act.toDays ∧ act.toDays ≤ trigger.toDays + k

/-- `act` takes place at least `k` days before `event`. -/
def atLeastBefore (act event : Date) (k : Nat) : Prop := act.toDays + k ≤ event.toDays

/-! ## Decreto: entry into force and transitional rules -/

/-- Publication of Lei 125/2015 (DR n.º 172/2015, Série I, 2015-09-03), from the DB header. -/
def publication : Date := ⟨2015, 9, 3⟩

/-- Source: Lei 125/2015 [decreto] art. 6 (vigor 1900-01-01). Entry into force 30 days after
publication. -/
def entryIntoForce : Date := Date.addDays publication 30

example : entryIntoForce = ⟨2015, 10, 3⟩ := by decide +kernel

/-- Source: Lei 125/2015 [decreto] art. 3 n.ºs 1-2 (vigor 1900-01-01). Organs and mandates in course
stay; an old regulation stays in force until replaced, to the extent it does not contradict Lei 2/2013
or the Estatuto. -/
def oldRegulationApplies (replaced contradicts : Bool) : Bool := !replaced && !contradicts

/-- Source: Lei 125/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). A provision of an OMV regulation
incompatible with Lei 2/2013 or the Estatuto lapses unless amended within 180 days of entry into force;
`amended = none` means never amended. -/
def provisionLapsed (incompatible : Bool) (amended : Option Date) (today : Date) : Bool :=
  incompatible &&
    (match amended with
     | some a => decide (entryIntoForce.toDays + 180 < a.toDays) &&
                 decide (entryIntoForce.toDays + 180 < today.toDays)
     | none => decide (entryIntoForce.toDays + 180 < today.toDays))

/-- Source: Lei 125/2015 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Only mandates of organs elected
after entry into force count for the limit of mandates (election dates of consecutive mandates). -/
def countedMandates (elections : List Date) : Nat :=
  (elections.filter (fun e => decide (entryIntoForce.toDays < e.toDays))).length

/-- The adaptation deadline falls 210 days after publication. -/
theorem adaptation_deadline_from_publication :
    entryIntoForce.toDays + 180 = publication.toDays + 210 := by decide +kernel

/-! ## Art. 9 — administrative appeals -/

/-- Source: Lei 125/2015 [anexo2] art. 9 n.º 3 (vigor 1900-01-01). Time limit (days) to lodge an
administrative appeal: 30 days unless a provision states otherwise. -/
def appealDays (special : Option Nat) : Nat := special.getD 30

/-! ## Art. 19 — duties of members -/

/-- Source: Lei 125/2015 [anexo2] art. 19 f) (vigor 1900-01-01). A change of domicile or professional
situation is communicated within at most 30 days. -/
def changeCommunicatedInTime (change communication : Date) : Prop :=
  withinDays change communication 30

/-! ## Art. 22 — eligibility and incompatibilities -/

inductive Organ
  | assembleiaGeral | conselhoDiretivo | bastonario | conselhoPD | conselhoFiscal
  | conselhoSupervisao | regional
  deriving DecidableEq, Repr

/-- Source: Lei 125/2015 [anexo2] art. 22 n.ºs 1-2 (vigor 2024-03-01). A veterinarian with inscription in
force and full rights may be elected; for the conselho profissional e deontológico and the conselho de
supervisão an inscribed member also needs at least 8 years of practice. -/
def eligibleInscribed (o : Organ) (inForce fullRights : Bool) (yearsPractice : Nat) : Bool :=
  inForce && fullRights &&
    (match o with
     | .conselhoPD | .conselhoSupervisao => decide (8 ≤ yearsPractice)
     | _ => true)

/-- Seniority required by art. 22 n.º 2, in years, in the `Ordens.Office` vocabulary. -/
def omvReq : Ordens.Office → Nat
  | .disciplinary => 8
  | .supervision => 8
  | _ => 0

/-- Art. 22 n.º 2 stays within Lei 2/2013 art. 16 n.º 2 under both readings of "presidente". -/
theorem omv_seniority_within_lapp (r : Bool) : Ordens.violations omvReq r = [] := by
  cases r <;> decide

/-- Source: Lei 125/2015 [anexo2] art. 22 n.º 3 (vigor 2024-03-01). A list of `n` names with `w` women
complies if each sex is at least 40 %, unless the less represented sex is under 20 % of the electoral
universe (`menU`, `womenU`). -/
def listGenderOk (n w menU womenU : Nat) : Prop :=
  5 * min menU womenU < menU + womenU ∨ Ordens.genderOk n w

/-- Outside the exception, art. 22 n.º 3 is exactly the 40 % test of `Ordens.genderOk`, so a list of 1
or 3 names can never comply. -/
theorem omv_small_lists_need_exception (n w menU womenU : Nat)
    (hu : ¬ 5 * min menU womenU < menU + womenU) (h : listGenderOk n w menU womenU) :
    n ≠ 1 ∧ n ≠ 3 := by
  unfold listGenderOk at h
  rcases h with h | h
  · exact absurd h hu
  · exact (Ordens.gender_feasible_iff n).mp ⟨w, h⟩

/-- Functions of art. 22 n.º 4. -/
inductive OrgFunction
  | executive | disciplinary | fiscal | supervisory
  deriving DecidableEq, Repr

/-- Source: Lei 125/2015 [anexo2] art. 22 n.ºs 4-5 (vigor 2024-03-01). One person may not hold two
different functions among executive, disciplinary, fiscal and supervisory; nor any office in the Ordem
together with a public-service management post, a governing post in a union or employers' association
of the veterinary sector, a senior management post in a veterinary higher-education establishment, or
another manifest conflict of interests. -/
def officeCompatible (held : List OrgFunction) (publicManager unionOrEmployerBody seniorHigherEd
    manifestConflict : Bool) : Bool :=
  decide (held.eraseDups.length ≤ 1) &&
    !(publicManager || unionOrEmployerBody || seniorHigherEd || manifestConflict)

/-! ## Art. 23, 3 n.º 4 — mandates -/

/-- Source: Lei 125/2015 [anexo2] art. 23 (vigor 1900-01-01). Four-year mandates (48 months), one
re-election for the same functions: at most two consecutive mandates (`c` = their durations). -/
def omvMandateOk (c : List Nat) : Prop := c.length ≤ 2 ∧ ∀ d ∈ c, d ≤ 48

/-- Art. 23 coincides with Lei 2/2013 art. 15 n.º 5. -/
theorem omv_mandate_eq_lapp (c : List Nat) : omvMandateOk c ↔ Ordens.lappMandateOk c := Iff.rfl

/-! ## Art. 23-A — revocation of mandates -/

/-- Source: Lei 125/2015 [anexo2] art. 23-A n.ºs 1-2 (vigor 1900-01-01). Revocation of members of the
conselho diretivo, conselho profissional e deontológico, conselho fiscal or conselho de supervisão, in
an AG convened for that purpose, needs three quarters of the members of the AG. -/
def revocationApproved (convenedForIt : Bool) (fav agMembers : Nat) : Prop :=
  convenedForIt = true ∧ 4 * fav ≥ 3 * agMembers

/-- Source: Lei 125/2015 [anexo2] art. 23-A n.ºs 3-4 (vigor 1900-01-01). Revoking the totality or the
majority of an organ requires a transitional commission (until new organs are elected) and elections
within 90 days of the revocation. -/
def commissionRequired (revoked organSize : Nat) : Prop := 2 * revoked > organSize

def postRevocationElectionOk (revocation election : Date) : Prop :=
  withinDays revocation election 90

/-! ## Art. 24, 25, 27 — candidacies, election date, polling -/

/-- Source: Lei 125/2015 [anexo2] art. 24 n.ºs 2-4 (vigor 1900-01-01). Candidacies (one per organ),
subscribed by at least 50 (national organs) or 25 (regional organs) veterinarians with inscription in
force, at least 60 days before the elections. -/
def candidacyOk (national : Bool) (subscribers : Nat) (filed election : Date) : Prop :=
  (if national then 50 ≤ subscribers else 25 ≤ subscribers) ∧ atLeastBefore filed election 60

/-- Source: Lei 125/2015 [anexo2] art. 24 n.º 4 (vigor 1900-01-01). If organs lack candidacies at the
60-day mark, the conselho diretivo (national) or regional councils supply them, at the latest 30 days
before the elections. -/
def supplyOk (supplied election : Date) : Prop := atLeastBefore supplied election 30

/-- Source: Lei 125/2015 [anexo2] art. 25 n.ºs 1-3 (vigor 1900-01-01). Elections between 1 and 20
December, national and regional on the same date, convened at least 30 days before. -/
def electionDateOk (e : Date) : Prop := e.valid = true ∧ e.m = 12 ∧ 1 ≤ e.d ∧ e.d ≤ 20

def convocationOk (conv e : Date) : Prop := atLeastBefore conv e 30

def sameDate (national regional : Date) : Prop := national = regional

/-- Source: Lei 125/2015 [anexo2] art. 27 n.º 3 (vigor 1900-01-01). Polling stations open for at least
six hours. -/
def pollingHoursOk (hours : Nat) : Prop := 6 ≤ hours

/-- The 30-day convocation may be published after the 60-day candidacy deadline. -/
theorem convocation_after_candidacy_deadline :
    ∃ e conv cand : Date, electionDateOk e ∧ convocationOk conv e ∧ cand.toDays + 60 = e.toDays ∧
      cand.toDays < conv.toDays :=
  ⟨⟨2025, 12, 10⟩, ⟨2025, 11, 10⟩, ⟨2025, 10, 11⟩, by
    refine ⟨by unfold electionDateOk; decide, by unfold convocationOk atLeastBefore; decide, by decide, by decide⟩⟩

/-! ### Finding: elections after a revocation (art. 23-A n.º 3 vs art. 25 n.º 1) -/

/-- Finding that depends on the reading: for a revocation between 1 March and 31 August, no date
satisfies both the 90-day deadline of art. 23-A n.º 3 and the 1–20 December window of art. 25 n.º 1.
If art. 23-A n.º 3 is a special rule that displaces that window, there is no defect. -/
theorem post_revocation_election_conflict (r e : Date) (hm1 : 3 ≤ r.m) (hm2 : r.m ≤ 8)
    (hd : r.d ≤ 31) (he : electionDateOk e) : ¬ postRevocationElectionOk r e := by
  intro h
  unfold postRevocationElectionOk withinDays at h
  unfold electionDateOk at he
  obtain ⟨_, hem, hed1, _⟩ := he
  obtain ⟨h1, h2⟩ := h
  unfold Date.toDays at h1 h2
  have hr : ¬ r.m ≤ 2 := by omega
  have hee : ¬ e.m ≤ 2 := by omega
  simp only [hr, hee, if_false] at h1 h2
  rw [hem] at h1 h2
  have hb : (153 * (r.m - 3) + 2) / 5 ≤ 153 := by omega
  rcases Nat.lt_or_ge e.y r.y with hy | hy
  · -- earlier year: the election precedes the revocation
    have : e.y + 1 ≤ r.y := hy
    omega
  · rcases Nat.lt_or_ge r.y e.y with hy2 | hy2
    · omega
    · have : e.y = r.y := by omega
      rw [this] at h1 h2
      omega

/-- Concrete case: revocation on 2025-03-01. -/
theorem post_revocation_election_conflict_example (e : Date) (he : electionDateOk e) :
    ¬ postRevocationElectionOk ⟨2025, 3, 1⟩ e :=
  post_revocation_election_conflict _ e (by decide) (by decide) (by decide) he

/-! ## Art. 29 — resignation and suspension -/

/-- Source: Lei 125/2015 [anexo2] art. 29 n.ºs 1-2 (vigor 1900-01-01). A member of an organ may ask the
conselho profissional e deontológico to accept resignation or temporary suspension on a relevant ground,
by a reasoned request; a suspension lasts at most six months. -/
def suspensionRequestAdmissible (relevantGround reasoned : Bool) (months : Nat) : Prop :=
  relevantGround = true ∧ reasoned = true ∧ months ≤ 6

/-! ## Art. 34 — congress -/

/-- Source: Lei 125/2015 [anexo2] art. 34 n.º 1 (vigor 1900-01-01). Ordinary congress every two years;
extraordinary when convened by the conselho diretivo (own initiative or at the request of the conselho
profissional e deontológico). -/
def ordinaryCongressDue (lastYear year : Nat) : Bool := year == lastYear + 2

def extraordinaryCongressValid (convenedByCD : Bool) : Bool := convenedByCD

/-! ## Art. 36 — assembleia geral -/

/-- Source: Lei 125/2015 [anexo2] art. 36 n.ºs 3-4 (vigor 1900-01-01). Representatives of a territorial
circle: one per 300 veterinarians with inscription in force and professional domicile there; one when
there are fewer than 300. -/
def representatives (n : Nat) : Nat := if n < 300 then 1 else n / 300

theorem representatives_pos (n : Nat) : 1 ≤ representatives n := by
  unfold representatives; split <;> omega

theorem representatives_mono (a b : Nat) (h : a ≤ b) : representatives a ≤ representatives b := by
  unfold representatives
  split <;> split <;> first | omega | exact Nat.div_le_div_right h

/-- n.º 4 gives a delegation of any size under 300 the same weight as one of 300 to 599. -/
theorem small_delegation_cliff (n : Nat) (h : n < 600) : representatives n = 1 := by
  unfold representatives; split <;> omega

/-! ## Art. 40, 46 — extraordinary meetings -/

inductive AGInitiator
  | mesa | conselhoPD | conselhoDiretivo | conselhoFiscal | assembleiaRegional
  | members (requesters seats : Nat)

/-- Source: Lei 125/2015 [anexo2] art. 40 (vigor 1900-01-01). The AG meets extraordinarily on the
initiative of its mesa, the conselho profissional e deontológico, the conselho diretivo, the conselho
fiscal, a regional assembly, or one third of the members with a seat in the AG. -/
def agExtraordinaryValid : AGInitiator → Prop
  | .members r s => 3 * r ≥ s
  | _ => True

/-- Source: Lei 125/2015 [anexo2] art. 46 (vigor 1900-01-01). Extraordinary meeting of the conselho
diretivo convened by its president, on his initiative or at the request of the majority of members. -/
def cdExtraordinaryValid (presidentInitiative : Bool) (requesters members : Nat) : Prop :=
  presidentInitiative = true ∨ 2 * requesters > members

/-! ## Art. 56 — conselho regional -/

/-- Competences of art. 56 n.º 1 (letters a)–n)). -/
inductive RegionalCompetence
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n
  deriving DecidableEq, Repr

/-- Source: Lei 125/2015 [anexo2] art. 56 n.º 2 (vigor 1900-01-01). All competences may be delegated in a
member except c), e), g), j) and n). -/
def delegable : RegionalCompetence → Bool
  | .c | .e | .g | .j | .n => false
  | _ => true

/-- Source: Lei 125/2015 [anexo2] art. 56 n.º 1 h) (vigor 1900-01-01). The plan, budget and accounts are
sent within 15 days after approval by the regional assembly. -/
def regionalDocsSentInTime (approval sent : Date) : Prop := withinDays approval sent 15

/-- Source: Lei 125/2015 [anexo2] art. 56 n.º 3 (vigor 1900-01-01). Acts under delegated competence are
appealable to the conselho regional (only possible for delegable competences). -/
def appealToRegionalCouncil (comp : RegionalCompetence) (delegated : Bool) : Bool :=
  delegated && delegable comp

/-! ## Art. 57-B — conselho de supervisão -/

/-- Source: Lei 125/2015 [anexo2] art. 57-B n.ºs 2 e 6 (vigor 1900-01-01). Five voting members:
2 inscribed veterinarians, 2 from higher education (not inscribed), 1 co-opted personality (not
inscribed); the provedor sits ex officio without vote. -/
def supInscribed : Nat := 2
def supAcademic : Nat := 2
def supCoopted : Nat := 1
def supVoting : Nat := supInscribed + supAcademic + supCoopted

/-- The composition is the exact 40/40/20 split that Lei 2/2013 art. 15-A n.º 3 requires. -/
theorem omv_supervision_split : Ordens.splitOk supVoting supInscribed supAcademic supCoopted := by
  unfold Ordens.splitOk supVoting supInscribed supAcademic supCoopted; decide

/-- Source: Lei 125/2015 [anexo2] art. 57-B n.º 2 c) (vigor 1900-01-01). The fifth member is co-opted by
an absolute majority of the four other voting members. -/
def cooptationOk (votes : Nat) : Prop := 2 * votes > supInscribed + supAcademic

theorem cooptation_needs_three (v : Nat) : cooptationOk v ↔ 3 ≤ v := by
  unfold cooptationOk supInscribed supAcademic; omega

/-- Source: Lei 125/2015 [anexo2] art. 57-B n.º 5 (vigor 1900-01-01). The president is elected among the
members not inscribed in the Ordem. -/
def presidentEligible (inscribed : Bool) : Bool := !inscribed

/-! ## Art. 61, 63-A — EU/EEA professionals -/

/-- Source: Lei 125/2015 [anexo2] art. 61 n.º 3 (vigor 2024-03-01). A professional organisation joined
after the recognition request is identified to the Ordem within at most 60 days. -/
def organisationIdentifiedInTime (fact identification : Date) : Prop :=
  withinDays fact identification 60

/-- Source: Lei 125/2015 [anexo2] art. 61 n.º 4 (vigor 2024-03-01). An EU/EEA veterinarian suspended or
banned in the home State is automatically barred from practising in Portugal under the home title
while it lasts. -/
def mayPractiseUnderHomeTitle (homeSuspendedOrBanned : Bool) : Bool := !homeSuspendedOrBanned

/-- Source: Lei 125/2015 [anexo2] art. 63-A (vigor 1900-01-01). A permanent representation of an EU/EEA
professional organisation counts as a sociedade de médicos veterinários if its manager is a
professional and the voting capital belongs mostly to professionals (directly or via qualifying
organisations); without share capital, the majority of voting rights decides. -/
def equatedToSociety (managerIsProfessional hasCapital : Bool)
    (profVotingCapital totalVotingCapital profVotes totalVotes : Nat) : Prop :=
  managerIsProfessional = true ∧
    (if hasCapital then 2 * profVotingCapital > totalVotingCapital
     else 2 * profVotes > totalVotes)

/-! ## Art. 64 — incompatibilities -/

/-- Source: Lei 125/2015 [anexo2] art. 64 n.ºs 2-3 (vigor 1900-01-01). A member in an incompatible
situation (n.º 1) requests suspension within 30 days of its occurrence or knowledge; its end is
communicated within 30 days. -/
def suspensionRequestedInTime (incompatible : Bool) (factOrKnowledge request : Date) : Prop :=
  incompatible = true → withinDays factOrKnowledge request 30

def cessationCommunicatedInTime (cessation notice : Date) : Prop :=
  withinDays cessation notice 30

/-! ## Art. 70, 73 — disciplinary liability and prescription (months) -/

/-- Source: Lei 125/2015 [anexo2] art. 70 n.ºs 4 e 6 (vigor 1900-01-01). Suspension of the disciplinary
process pending criminal proceedings lasts at most one year; afterwards the question is decided in the
disciplinary process. -/
def suspensionPendingCriminalOk (months : Nat) : Prop := months ≤ 12

def decidedInDisciplinaryProcess (resolvedInCriminal : Bool) (monthsSuspended : Nat) : Bool :=
  !resolvedInCriminal && decide (12 ≤ monthsSuspended)

/-- Source: Lei 125/2015 [anexo2] art. 73 n.ºs 1-2 (vigor 1900-01-01). Prescription term: 5 years, or
the longer criminal prescription term if the fact is also a crime. -/
def procTerm (criminalTerm : Option Nat) : Nat := max 60 (criminalTerm.getD 0)

inductive InfractionKind
  | instantaneous (practice : Nat)
  | continued (lastAct : Nat)
  | permanent (cessation : Nat)

/-- Source: Lei 125/2015 [anexo2] art. 73 n.ºs 3-4 (vigor 1900-01-01). Start of the prescription term by
kind of infraction. -/
def termStart : InfractionKind → Nat
  | .instantaneous t => t
  | .continued t => t
  | .permanent t => t

/-- Source: Lei 125/2015 [anexo2] art. 73 n.ºs 6-10 (vigor 1900-01-01). The procedure is prescribed at
`now` when the full term, counted from the start or from the last interruption (notification of the
instauração or of the acusação), plus the suspended time, has elapsed. Suspension a) ≤ 12 months
(art. 70 n.º 4), b) ≤ 24 months (n.º 7). -/
def prescribed (term start : Nat) (lastInterruption : Option Nat) (suspA suspB now : Nat) : Bool :=
  let base := lastInterruption.getD start
  decide (base + term + min suspA 12 + min suspB 24 ≤ now)

/-- Source: Lei 125/2015 [anexo2] art. 73 n.º 5 (vigor 1900-01-01). The procedure also prescribes when
the process is not started within one year of knowledge or participation. -/
def prescribedForInaction (knowledge : Nat) (instaurated : Option Nat) (now : Nat) : Bool :=
  match instaurated with
  | some i => decide (knowledge + 12 < i)
  | none => decide (knowledge + 12 < now)

/-- A timely schedule: each interruption before the running term expired; suspensions within caps. -/
def schedOk (T start inst acus s1 s2 s3 : Nat) : Prop :=
  start ≤ inst ∧ inst ≤ start + T + s1 ∧ inst ≤ acus ∧ acus ≤ inst + T + s2 ∧ s1 + s2 + s3 ≤ 36

/-- With both interruptions and maximal suspension, the latest prescription is 3·T + 36 months after
the start of the term (216 months for the 5-year term). -/
theorem omv_proc_bound (T start inst acus s1 s2 s3 : Nat) (h : schedOk T start inst acus s1 s2 s3) :
    acus + T + s3 ≤ start + 3 * T + 36 := by
  unfold schedOk at h; omega

theorem omv_proc_bound_attained :
    schedOk 60 0 72 144 12 12 12 ∧ 144 + 60 + 12 = 0 + 3 * 60 + 36 := by
  unfold schedOk; decide

/-! ## Art. 77 — instauration -/

/-- Source: Lei 125/2015 [anexo2] art. 77 n.ºs 2-3 (vigor 1900-01-01). The process is opened by the
president of the conselho profissional e deontológico or by that council; against the bastonário or a
serving member of that council only by an AG deliberation by absolute majority (`base` = votes or
members, per reading). -/
def instaurationValid (againstBastonarioOrCPD byCPDOrPresident : Bool) (agFav base : Nat) : Prop :=
  if againstBastonarioOrCPD then 2 * agFav > base else byCPDOrPresident = true

/-! ## Art. 80 — disciplinary sanctions -/

inductive Sanction
  | advertencia
  | repreensao
  | multa (c : Cents)
  | suspensao (months : Nat)
  | expulsao

def Sanction.rank : Sanction → Nat
  | .advertencia => 0
  | .repreensao => 1
  | .multa _ => 2
  | .suspensao _ => 3
  | .expulsao => 4

/-- Source: Lei 125/2015 [anexo2] art. 80 n.º 1 (vigor 1900-01-01). Frames: fine 1–10 IAS (natural
persons) or 10–100 IAS (legal persons); suspension 3 months to 10 years. -/
def Sanction.valid (ias : Cents) (coletiva : Bool) : Sanction → Prop
  | .multa c => if coletiva then 10 * ias ≤ c ∧ c ≤ 100 * ias else ias ≤ c ∧ c ≤ 10 * ias
  | .suspensao m => 3 ≤ m ∧ m ≤ 120
  | _ => True

inductive Gravity
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Facts of the case relevant to art. 80 n.ºs 2–9. -/
structure Case where
  gravity : Gravity
  culpaExcludesWarning : Bool   -- n.º 3
  harmLifeOrProperty : Bool     -- n.º 5: life / physical integrity of persons or animals, honour, property
  dignityDestroyed : Bool       -- n.º 6
  pecuniaryOrigin : Bool        -- n.º 7
  quotaOrigin : Bool            -- n.º 8: the pecuniary duty is the quota
  culpable : Bool
  unpaidSince : Date
  today : Date
  paidVoluntarily : Bool        -- n.º 9

/-- Source: Lei 125/2015 [anexo2] art. 80 n.ºs 7-9 (vigor 1900-01-01). Suspension for unpaid quotas:
culpable, more than 12 months, and not paid voluntarily. -/
def quotaSuspension (k : Case) : Prop :=
  k.quotaOrigin = true ∧ k.culpable = true ∧
    Law.Prazos.addMonths k.unpaidSince 12 < k.today ∧ k.paidVoluntarily = false

/-- Source: Lei 125/2015 [anexo2] art. 80 n.ºs 2-8 (vigor 1900-01-01). Applicable sanction kinds by rank:
warning for minor, registered reprimand for minor when culpability excludes a mere warning, fine for
grave, suspension for grave with qualified harm, expulsion for very grave destroying professional
dignity; no suspension or expulsion of pecuniary origin, except suspension for unpaid quotas. -/
def applicable (k : Case) : Nat → Prop
  | 0 => k.gravity = .leve ∧ k.culpaExcludesWarning = false
  | 1 => k.gravity = .leve ∧ k.culpaExcludesWarning = true
  | 2 => k.gravity = .grave
  | 3 => if k.pecuniaryOrigin then quotaSuspension k
         else k.gravity = .grave ∧ k.harmLifeOrProperty = true
  | 4 => k.pecuniaryOrigin = false ∧ k.gravity = .muitoGrave ∧ k.dignityDestroyed = true
  | _ => False

/-- Source: Lei 125/2015 [anexo2] art. 80 n.º 11 (vigor 1900-01-01). A sanction above the registered
reprimand removes a member from office in the Ordem immediately. -/
def removedFromOffice (holdsOffice : Bool) (s : Sanction) : Bool := holdsOffice && decide (1 < s.rank)

/-- Art. 80 n.ºs 8–9 coincide with Lei 2/2013 art. 18 n.ºs 4–5 for unpaid quotas (not paid). -/
theorem omv_quota_eq_lapp (k : Case) (hq : k.quotaOrigin = true) (hp : k.paidVoluntarily = false) :
    quotaSuspension k ↔ Ordens.lappQuotaSusp k.culpable k.unpaidSince k.today := by
  unfold quotaSuspension Ordens.lappQuotaSusp; simp [hq, hp]

/-- Voluntary payment always excludes suspension for quotas. -/
theorem payment_excludes_suspension (k : Case) (hp : k.paidVoluntarily = true) (hpec : k.pecuniaryOrigin = true) :
    ¬ applicable k 3 := by
  simp [applicable, hpec, quotaSuspension, hp]

/-- A pecuniary-origin infraction can never lead to expulsion. -/
theorem no_pecuniary_expulsion (k : Case) (h : k.pecuniaryOrigin = true) : ¬ applicable k 4 := by
  simp [applicable, h]

/-- The fine frames for natural and legal persons meet only at 10 IAS. -/
theorem fine_frames_touch (ias c : Cents) (h0 : 0 < ias) :
    ((Sanction.multa c).valid ias false ∧ (Sanction.multa c).valid ias true) ↔ c = 10 * ias := by
  simp only [Sanction.valid, if_true]
  unfold Cents at *
  constructor
  · intro ⟨⟨_, h2⟩, h3, _⟩; omega
  · intro h; subst h; refine ⟨⟨by omega, by omega⟩, by omega, by omega⟩

end Law.Acts.Lei_125_2015.P013
