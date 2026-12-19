import Law.Common
import Law.Prazos.Counting

/-!
# DL 116/2019 batch 007 — co-management (cogestão) of protected areas

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 116/2019 [corpo] art. 4` (vigor 2023-12-16): cogestão mandatory in national protected areas
  (n.º 1); proposal by all municipalities → diligences within 120 days (n.º 3); regional/local
  areas may adopt it on the municipalities' proposal (n.º 4); proposal by ≥ 50 % of the
  municipalities holding > 50 % of the territory + favourable opinion of the conselho estratégico
  → cogestão concretized within 120 days (n.º 5).
* `art. 7` (vigor 2023-12-16): composition of the comissão de cogestão (n.º 1 a)–g)), which
  members need prior favourable opinions (n.º 5), mandate ≥ 4 years (n.º 8), ≥ 6 meetings a year
  with monthly ordinary meetings preferred (n.º 11), decisions by consensus (n.º 12), non-voting
  attendance of the other mayors (n.º 16).
* `art. 11` (vigor 2023-12-16) n.º 1 g): when the conselho estratégico must give an opinion on a
  municipal proposal (≥ 50 % of the municipalities, no territory condition).
* `art. 13` (vigor 1900-01-01) n.º 4–5: plan within one year of the designation of the comissão,
  execution horizon ≥ 3 years, revision begun before the end of execution.
* `art. 15` (vigor 1900-01-01) n.º 2: public consultation, notice ≥ 5 days ahead, period ≥ 20 days.
* `art. 16` (vigor 1900-01-01) n.º 2: portaria with minimum indicators within 90 days of entry into
  force.
* `art. 19` (vigor 1900-01-01): who receives the coimas of art. 2 n.º 1 c), and the preferred use.
* `art. 23` (vigor 1900-01-01): effects from the day after publication (2019-08-21, DR header);
  2019 opt-out communication to the DGAL within 60 calendar days ("dias corridos") of entry into
  force, after a deliberation of the municipal deliberative body.

## Modelling choices
* Shares of municipalities / territory are compared by cross-multiplication on natural numbers
  (`2 * k ≥ n`, `2 * a > A`), exact.
* Periods "em prazo não superior a 120 dias" (art. 4), "90 dias" (art. 16), "5 dias" / "20 dias"
  (art. 15) do not say how they are counted; they are read as calendar days (`Date.addDays`),
  a reading. Art. 23 n.º 2 says "dias corridos" explicitly. Years (art. 13) use the CC-style
  corresponding day (`Law.Prazos.addMonths`, 12 / 36 months).
* The act has no entry-into-force article in the DB (articles 1–23 only); the entry-into-force
  date that starts the art. 16 and art. 23 n.º 2 periods is a parameter. The publication date
  2019-08-21 comes from the act header shown by `batches.py show`.
* Judgments (favourable opinion, marine protected area, municipal deliberation) are `Bool` inputs.

## Theorems (selection)
* `art4_n3_implies_n5_shares`: a unanimous proposal always meets the n.º 5 thresholds; n.º 3 then
  binds without the conselho's opinion (`art4_n3_without_opinion`).
* `art4_n5_needs_territory`: 50 % of the municipalities with ≤ 50 % of the territory do not trigger
  n.º 5, although they do trigger the conselho's opinion under art. 11 n.º 1 g)
  (`art11g_wider_than_art4_n5`); conversely every n.º 5 case is an art. 11 g) case
  (`art4_n5_implies_art11g`).
* `committee_size_bounds`: the comissão has between 5 and 9 members (marine: 6–9).
* `monthly_meets_minimum`, `five_bimonthly_short`: 12 ordinary meetings satisfy n.º 11; fewer than 6
  never do.
* `plan_fits_min_mandate`: a plan approved within the one-year limit with the minimum 3-year horizon
  ends no later than the minimum 4-year mandate (in months: 12 + 36 = 48).
* `consultation_min_span`: the earliest consultation end is 25 days after the notice.
* `art19_mixed_case_uncovered`: see notes.

## Notes (not findings)
* Art. 4 n.º 3 imposes only "diligências para a sua concretização" within 120 days, while n.º 5
  imposes concretization itself within 120 days; with a unanimous proposal both n.ºs apply and the
  stronger n.º 5 duty requires the favourable opinion. Encoded as two separate duties.
* Art. 11 n.º 1 g) asks the conselho for an opinion on "pelo menos 50 % dos municípios" without the
  territory condition of art. 4 n.º 5: the opinion is asked in a superset of cases (harmless).
* Art. 16 n.º 3 sends the annual execution report to "alínea c) do n.º 1 do artigo 11.º"; the
  report is in alínea b) (alínea c) is "quaisquer outros instrumentos"). Drafting slip, no rule changes.
* Art. 7 n.º 4 "alíneas a) a f) e g)" simply means a) to g).
* Art. 19 n.º 1 gives the municipality the coimas only when both the inspection and the processing
  are its own, and ICNF / IGAMAOT when they both inspect and process. A mixed case (e.g. ICNF
  inspects, the municipality processes, as art. 2 n.º 1 c) allows) is not placed literally
  (`art19_mixed_case_uncovered`); the general coima regimes (not read) may fill it, so this is not
  claimed as a finding.
* Art. 23 n.º 2 is a spent 2019 transitional rule, encoded for completeness. Art. 22 (outside the
  batch, read) refers to a "prazo fixado no n.º 1 do artigo 4.º"; art. 4 n.º 1 now states no period.

## Left out
* Art. 7 n.º 2, 3, 6, 7, 9, 10, 13–15 (who designates whom, publication, internal rules);
  art. 11 n.º 1 a)–f), n.º 2 (competences); art. 13 n.º 1–3 and art. 15 n.º 1, 3 (content and
  principles of the plan, participation means); art. 16 n.º 1 (content of the indicators).
-/

namespace Law.Acts.DL_116_2019.P007

open Law

/-! ## Art. 4 — adoption of cogestão -/

/-- Scope of a protected area (RNAP). -/
inductive Scope | national | regional | local
  deriving DecidableEq, Repr

/-- A proposal by `k` of the `n` municipalities covered, whose territory within the area is `a`
out of the area's total `A` (any common unit, e.g. hectares). -/
structure Proposal where
  n : Nat
  k : Nat
  a : Nat
  A : Nat
  deriving Repr

/-- Source: DL 116/2019 [corpo] art. 4 n.º 1 (vigor 2023-12-16). Cogestão must be adopted in
national protected areas; for regional/local areas it is optional (n.º 4). -/
def cogestaoMandatory : Scope → Bool
  | .national => true
  | _ => false

/-- Source: DL 116/2019 [corpo] art. 4 n.º 4 (vigor 2023-12-16). A regional or local area may adopt
cogestão only on the proposal of the municipalities that integrate it. -/
def regionalMayAdopt (s : Scope) (municipalProposal : Bool) : Bool :=
  s != .national && municipalProposal

/-- Source: DL 116/2019 [corpo] art. 4 n.º 3 (vigor 2023-12-16). "o conjunto de municípios"
proposes: all covered municipalities. -/
def unanimous (p : Proposal) : Bool := p.n > 0 && p.k == p.n

/-- Source: DL 116/2019 [corpo] art. 4 n.º 5 (vigor 2023-12-16). "pelo menos 50 % dos municípios
... que perfaçam mais do que 50 % do total do respetivo território". -/
def n5Shares (p : Proposal) : Bool := p.n > 0 && 2 * p.k ≥ p.n && 2 * p.a > p.A

/-- Source: DL 116/2019 [corpo] art. 4 n.º 3 (vigor 2023-12-16). Duty to promote the diligences for
cogestão (national area, unanimous proposal), due within 120 days of the proposal. -/
def diligenceDuty (s : Scope) (p : Proposal) : Bool := s == .national && unanimous p

/-- Source: DL 116/2019 [corpo] art. 4 n.º 5 (vigor 2023-12-16). Duty to concretize cogestão
(national area, qualified proposal, favourable prior opinion of the conselho estratégico). -/
def concretizeDuty (s : Scope) (p : Proposal) (favourableOpinion : Bool) : Bool :=
  s == .national && n5Shares p && favourableOpinion

/-- Source: DL 116/2019 [corpo] art. 4 n.º 3 e n.º 5 (vigor 2023-12-16). "prazo não superior a 120
dias" from the proposal (calendar-day reading). -/
def art4Deadline (proposalDate : Date) : Date := proposalDate.addDays 120

/-- Source: DL 116/2019 [corpo] art. 4 n.º 3 e n.º 5 (vigor 2023-12-16). Compliance of an act
done on `actDate`. -/
def art4OnTime (proposalDate actDate : Date) : Bool := actDate ≤ art4Deadline proposalDate

/-- Source: DL 116/2019 [corpo] art. 11 n.º 1 g) (vigor 2023-12-16). The conselho estratégico
gives an opinion when at least 50 % of the municipalities propose (no territory condition). -/
def art11gOpinion (s : Scope) (p : Proposal) : Bool := s == .national && p.n > 0 && 2 * p.k ≥ p.n

/-- Unanimity entails the n.º 5 thresholds, given the municipalities' land lies in the area
(`a = A`, the whole area is theirs). -/
theorem art4_n3_implies_n5_shares (p : Proposal) (hA : p.A > 0) (hall : p.a = p.A)
    (h : unanimous p = true) : n5Shares p = true := by
  cases p; simp [unanimous, n5Shares] at *; omega

/-- n.º 3 binds even with an unfavourable opinion, where n.º 5 does not. -/
theorem art4_n3_without_opinion :
    diligenceDuty .national ⟨3, 3, 10, 10⟩ = true ∧
    concretizeDuty .national ⟨3, 3, 10, 10⟩ false = false := by decide

/-- Half of the municipalities with half or less of the territory: no n.º 5 duty. -/
theorem art4_n5_needs_territory (p : Proposal) (h : 2 * p.a ≤ p.A) (o : Bool) :
    concretizeDuty .national p o = false := by
  simp [concretizeDuty, n5Shares]; omega

/-- Every n.º 5 proposal triggers the art. 11 g) opinion. -/
theorem art4_n5_implies_art11g (p : Proposal) (o : Bool) (h : concretizeDuty .national p o = true) :
    art11gOpinion .national p = true := by
  simp [concretizeDuty, n5Shares, art11gOpinion] at *; omega

/-- art. 11 g) is wider: 2 of 4 municipalities with 40 % of the territory. -/
theorem art11g_wider_than_art4_n5 :
    art11gOpinion .national ⟨4, 2, 40, 100⟩ = true ∧ n5Shares ⟨4, 2, 40, 100⟩ = false := by decide

/-- A single municipality holding most of the territory cannot trigger n.º 5 alone once there are
three or more municipalities. -/
theorem art4_n5_single_large (p : Proposal) (h1 : p.k = 1) (h3 : p.n ≥ 3) : n5Shares p = false := by
  simp [n5Shares]; omega

/-! ## Art. 7 — the comissão de cogestão -/

/-- Source: DL 116/2019 [corpo] art. 7 n.º 1 (vigor 2023-12-16). Number of members: a) mayor
(chair), b) ICNF, c) higher education, d) ENGO, f) CCDR — one each; e) up to three other entities;
g) local fishing associations, only in a marine protected area. `None` if e) exceeds three. -/
def committeeSize (others : Nat) (marine : Bool) : Option Nat :=
  if others ≤ 3 then some (5 + others + (if marine then 1 else 0)) else none

/-- Source: DL 116/2019 [corpo] art. 7 n.º 5 (vigor 2023-12-16). Members of c), e) and g) (the last
only in marine areas) need prior favourable opinions of the conselho estratégico and of ICNF. -/
inductive Seat | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: DL 116/2019 [corpo] art. 7 n.º 5 (vigor 2023-12-16). Integration of a seat holder. -/
def seatAdmitted (s : Seat) (marine opinionCE opinionICNF : Bool) : Bool :=
  match s with
  | .c | .e => opinionCE && opinionICNF
  | .g => marine && opinionCE && opinionICNF
  | _ => true

/-- Source: DL 116/2019 [corpo] art. 7 n.º 8 (vigor 2023-12-16). Mandate fixed by despacho, "não
deve ser inferior a quatro anos" (in months). -/
def mandateValid (months : Nat) : Bool := 48 ≤ months

/-- Source: DL 116/2019 [corpo] art. 7 n.º 11 (vigor 2023-12-16). "mínimo obrigatório de seis
reuniões anuais"; ordinary meetings preferably monthly. -/
def meetingsCompliant (meetingsInYear : Nat) : Bool := 6 ≤ meetingsInYear

/-- Source: DL 116/2019 [corpo] art. 7 n.º 12 e n.º 16 (vigor 2023-12-16). A decision is adopted
by consensus of the members (each member assents); the other mayors attending under n.º 16 have no
vote and are not counted. `assents` lists the members' positions. -/
def decisionAdopted (assents : List Bool) : Bool := assents.all id

theorem committee_size_bounds (o : Nat) (m : Bool) (s : Nat) (h : committeeSize o m = some s) :
    5 ≤ s ∧ s ≤ 9 ∧ (m = true → 6 ≤ s) := by
  unfold committeeSize at h
  by_cases ho : o ≤ 3
  · rw [if_pos ho] at h
    cases m <;> (simp only [Option.some.injEq] at h; subst h; simp; omega)
  · simp [ho] at h

theorem fishing_seat_only_marine (ce icnf : Bool) : seatAdmitted .g false ce icnf = false := by
  simp [seatAdmitted]

theorem monthly_meets_minimum : meetingsCompliant 12 = true := by decide

theorem five_bimonthly_short (n : Nat) (h : n < 6) : meetingsCompliant n = false := by
  simp [meetingsCompliant]; omega

/-- One dissent blocks a decision (consensus, not majority). -/
theorem one_dissent_blocks (xs : List Bool) : decisionAdopted (false :: xs) = false := rfl

/-! ## Art. 13 — the plan de cogestão -/

/-- Source: DL 116/2019 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Plan drawn up and approved
"no prazo de um ano a contar da data de designação da comissão de cogestão". -/
def planDeadline (designation : Date) : Date := Law.Prazos.addMonths designation 12

/-- Source: DL 116/2019 [corpo] art. 13 n.º 4 (vigor 1900-01-01). The plan is valid when approved
by the deadline with an execution horizon of at least three years (36 months). -/
def planValid (designation approval : Date) (horizonMonths : Nat) : Bool :=
  approval ≤ planDeadline designation && 36 ≤ horizonMonths

/-- Source: DL 116/2019 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Revision must begin before the
end of the period fixed for global execution. -/
def revisionTimely (executionEnd revisionStart : Date) : Bool := revisionStart < executionEnd

/-- In months from designation: approval within 12 and minimum horizon of 36 fits within the
minimum mandate of 48 (art. 7 n.º 8). -/
theorem plan_fits_min_mandate (approvalMonth : Nat) (h : approvalMonth ≤ 12) :
    approvalMonth + 36 ≤ 48 ∧ mandateValid 48 = true := by
  refine ⟨by omega, by decide⟩

theorem revision_not_on_last_day (d : Date) : revisionTimely d d = false := by
  unfold revisionTimely
  exact decide_eq_false (Nat.lt_irrefl d.key)

/-! ## Art. 15 — public consultation -/

/-- Source: DL 116/2019 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The plan is always preceded by
public consultation: notice published at least 5 days before the start, consultation lasting not
less than 20 days (calendar-day reading). -/
def consultationValid (notice start finish : Date) : Bool :=
  notice.toDays + 5 ≤ start.toDays && start.toDays + 20 ≤ finish.toDays

/-- Source: DL 116/2019 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The plan may be approved only
after a valid consultation. -/
def planMayBeApproved (consulted : Bool) (notice start finish : Date) : Bool :=
  consulted && consultationValid notice start finish

theorem consultation_min_span (n s f : Date) (h : consultationValid n s f = true) :
    n.toDays + 25 ≤ f.toDays := by
  simp [consultationValid] at h; omega

/-! ## Art. 16 — indicators portaria -/

/-- Source: DL 116/2019 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Portaria with the minimum set of
indicators "no prazo de 90 dias após a entrada em vigor" (entry into force is a parameter). -/
def indicatorsPortariaDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-! ## Art. 19 — destination of coimas -/

inductive Entity | icnf | igamaot | municipality | other
  deriving DecidableEq, Repr

/-- Source: DL 116/2019 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Recipient of coimas applied under
art. 2 n.º 1 c): the entity that both inspects and processes (ICNF, IGAMAOT or the municipality
where the offence occurs); `none` where the text places no recipient. -/
def coimaRecipient (inspector processor : Entity) : Option Entity :=
  if inspector = processor && inspector ≠ .other then some inspector else none

/-- Source: DL 116/2019 [corpo] art. 19 n.º 2 (vigor 1900-01-01). ICNF, or the municipality when it
processes, should preferably allocate the proceeds to the cogestão plans (IGAMAOT not bound). -/
def preferentialAllocation (recipient : Entity) : Bool :=
  recipient == .icnf || recipient == .municipality

theorem art19_mixed_case_uncovered : coimaRecipient .icnf .municipality = none := by decide

/-! ## Art. 23 — effects and 2019 opt-out -/

/-- Source: DL 116/2019 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Effects from the day after
publication (DR n.º 159/2019 of 2019-08-21). -/
def effectsDate : Date := (⟨2019, 8, 21⟩ : Date).addDays 1

/-- Source: DL 116/2019 [corpo] art. 23 n.º 2 (vigor 1900-01-01). 2019 opt-out: the municipality
communicates to the DGAL, after a prior deliberation of its deliberative body, by 60 "dias
corridos" after entry into force. -/
def optOutValid (entryIntoForce communication : Date) (priorDeliberation : Bool) : Bool :=
  priorDeliberation && communication ≤ entryIntoForce.addDays 60

theorem effects_2019_08_22 : effectsDate = ⟨2019, 8, 22⟩ := by decide

/-- Without the prior deliberation the communication never counts. -/
theorem optOut_needs_deliberation (e c : Date) : optOutValid e c false = false := rfl

end Law.Acts.DL_116_2019.P007
