import Law.Common

/-!
# Varios batch 2004: DL 344/1990 art. 43, DL 21/1994 art. 7, DL 93/1997 arts. 7, 15, DL 21-A/1998 art. 5,
# DL 303/1998 arts. 6, 7, 9, DL 202/1998 arts. 17, 21, DL 264/1998 arts. 4, 5, DL 327/1998 art. 2,
# DL 31/1998 arts. 1, 9, DL 336/1998 arts. 10, 13, 14, 24, 25, DL 87/1999 arts. 2, 3, 4, 5

## Articles formalized
* DL 344/1990 art. 43: two-year term (from entry into force) for the regulating diplomas and their required content.
* DL 21/1994 art. 7: three-week window to ask the Commission for an opinion, three-month term to notify the decision,
  n.º 5 (private pilot licence of a member State allows flying Portuguese-registered aircraft).
* DL 93/1997 art. 7 (quorum of the CA), art. 15 (monitor career: categories and recruitment rules).
* DL 21-A/1998 art. 5 (arbitral commission: 10 working days to appoint an expert, decision by majority or by the
  mean of the two closest amounts).
* DL 303/1998 arts. 6, 7 (frames of the taxa de justiça in UC), art. 9 n.º 2 (exceptional reduction down to 1 UC).
* DL 202/1998 art. 17 (abandoned ship), art. 21; DL 327/1998 art. 2; DL 336/1998 art. 25 (entry into force).
* DL 264/1998 art. 4 (coima frames, legal-person aggravation, halving), art. 5 (allocation of proceeds).
* DL 31/1998 art. 1 (eligible elements, exclusions, reference date of the revaluation, balance sheet), art. 9
  (recapture of IRC with a 10 %-per-year surcharge; IRS add-back increased by 10 % per year or fraction).
* DL 336/1998 art. 10 (180-day evaluation term), art. 13 (30-day advance sending; quarterly reports), art. 14
  (first general meeting within 30 days; transitional mandate), art. 24 n.º 2 (90-day registration, no fees).
* DL 87/1999 art. 2 (competent authority, 30-to-60-day request window and its exception, maximum 7 days), art. 3
  (48 h publicity, 30-day accounts, 10-day bank report), art. 4 (coima frames in escudos, halving), art. 5 (60/40).

## Modelling choices and readings
* Days are `Nat`; "N dias após / a contar de" a date `t` ends on `t + N`. Entry "30 dias após a publicação" is read
  as the day `publication + 30`. Publication dates are those of the DR header shown in the DB.
* Months/years: the same calendar day `k` months/years later, clamped to the month's last day.
* DL 21/1994 art. 7 n.º 4 gives no trigger for the three months: read as from the receipt of the request (the
  trigger of n.º 3); the receipt date is an input.
* DL 93/1997 art. 7: "maioria dos seus membros" is strict (more than half of the members in office).
* DL 93/1997 art. 15 n.º 3 a): years "classificados de Bom" counted as years rated at least Bom (so Muito bom years
  count too); the counts are inputs.
* DL 21-A/1998 art. 5 n.º 4: a "majority" on a concrete value means at least two of the three experts' amounts
  coincide. Amounts are `Int` cents; the mean is kept doubled (`twice`) to stay exact.
* DL 303/1998: amounts in UC (the UC is a parameter). Art. 9 n.º 1 criteria are judgment and are not encoded: only
  the frame (the admissible range) is decidable. Art. 9 n.º 2 is read as lowering the minimum of any frame to 1 UC.
* DL 264/1998 art. 4: n.º 2 raises only the maximum, and only for a legal person acting with dolo. n.º 3 halves
  both limits for negligence and for attempt. Euros as cents.
* DL 87/1999 art. 4: amounts kept in escudos as in the DB text (no conversion). n.º 5 halves both limits for
  complicity, attempt and special mitigation; negligence (n.º 4) is punishable with the full frame in this text.
* DL 87/1999 art. 2 n.º 1: d) (presidente da câmara, for requests limited to one municipality) is read as special
  against a) and b). n.º 2 exception: read as covering public shows and street collections whose funds are meant
  for victims of disasters and public calamities (both qualified by the purpose).
* DL 202/1998 art. 17: the ship is without command and without agent from the later of the two dates; the agent
  ceases only on its notification to the capitania (n.º 2), so `none` means it still has an agent.
* DL 31/1998 art. 1 n.º 3: the tax period in progress on 1997-12-31 is an input; art. 9 n.º 2 "número de anos
  decorridos" and n.º 3 "cada ano ou fracção" are inputs (n.º 3 counts a started year as a whole one).

## Findings
* `arbitral_undetermined_equidistant`, `arbitral_undetermined_example` (depend on the reading): DL
  21-A/1998 art. 5 n.º 4 has the value «apurado pela média aritmética dos dois montantes que mais
  se aproximarem», and does not provide for a middle amount at the same distance from the other two
  (0, 10 and 20: two pairs are equally close, with means 5 and 15). By art. 15 n.º 2, «Em tudo
  quanto o presente diploma for omisso aplica-se, subsidiariamente e com as devidas adaptações, o
  disposto no diploma referido no número anterior»: the Código das Expropriações of 1991 (DL
  438/91, the one of n.º 1). N.º 3 keeps its precepts for this act even if revoked or replaced,
  «salvo os que se referem ao cálculo da indemnização». The present Code (Lei 168/1999) only enters
  by that exception. If the rule for equal distances is a precept on the calculation, art. 49 n.º 2
  of its anexo applies: «o laudo intermédio» counts, «se as diferenças entre ele e cada um dos
  restantes forem iguais», and the defect disappears. If it is not, the Code of 1991 decides: if it
  had no such rule, the value stays undetermined. Its text is not in the DB, and it is not known
  whether it had the same rule.

## Notes (not findings)
* DL 21-A/1998 art. 5: the two branches of n.º 4 agree when two amounts coincide (that pair is the closest one), so
  the majority branch never conflicts with the mean branch (`majority_is_closest_pair_mean`). The value is always
  between the lowest and highest amount (`arbitral_value_within_bounds` for the determined case).
* DL 303/1998: the frame for a reclamation of a summary decision (art. 7, 5 to 50 UC) starts above the minimum of the
  summary decision itself (art. 6 n.º 2, 2 to 10 UC); not an inconsistency.
* DL 264/1998: a negligent legal person faces at most 1 250 €, below the 2 500 € ceiling of a natural person with
  dolo (`negligent_colectiva_below_dolo_singular`); the 30 000 € aggravation needs dolo.
* DL 87/1999 art. 4: for natural persons the maximum of a) equals the minimum of b) (500 000$00); for legal persons the
  minimum of a) equals the natural-person maximum of a). Harmless.
* DL 336/1998: the first general meeting (by 1999-01-02) falls before the end of the 180-day evaluation term
  (1999-06-01), so the capital alteration of art. 10 n.º 1 necessarily comes after the first meeting.
* DL 31/1998 art. 1 n.º 3 a)/b): every tax period ending in 1998 gets a reference date (`semesters_cover_1998`).

## Left out
DL 344/1990 art. 43 n.º 2 detail (content items as `Bool` inputs only); DL 21/1994 art. 7 n.ºs 1, 2 (comparison
method); DL 93/1997 art. 7 n.ºs 2 to 4, art. 15 n.ºs 1, 2 (duties; mapa II not in the text); DL 21-A/1998 art. 5
n.ºs 3, 5 (designation by the court, appeal); DL 303/1998 art. 9 n.º 1 (judgment criteria); DL 264/1998 art. 4
n.º 4, art. 5 n.º 1 (accessory sanctions, competence); DL 336/1998 art. 10 n.º 3, art. 13 n.º 1 a), b) content,
art. 24 n.ºs 1, 3; DL 87/1999 art. 2 n.ºs 3 (content of the request) and 4, art. 3 n.º 1 c), n.º 2, art. 5 n.º 1.
-/

namespace Law.Acts.Varios.P2004

open Law

/-! ## Helpers -/

/-- The same calendar day `k` months later (clamped to the last day of the target month). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The same calendar day `k` years later (29 February maps to 28 February in a common year). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- `t` falls on or before the day `start + n`. -/
def withinDays (start t : Date) (n : Nat) : Prop := t.toDays ≤ start.toDays + n

/-- `t` is not later than date `d`. -/
def onOrBefore (t d : Date) : Prop := t.toDays ≤ d.toDays

/-- Working day: Monday to Friday and not a holiday (holidays are a parameter). -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- The day on which `k` working days counted after `t` end. -/
def addWorkingDays (holiday : Date → Bool) : Date → Nat → Date
  | t, 0 => t
  | t, k + 1 =>
    -- advance at most 30 calendar days to the next working day (fallback: next day)
    let rec next (d : Date) : Nat → Date
      | 0 => d.addDays 1
      | f + 1 => if isWorkingDay holiday (d.addDays 1) then d.addDays 1 else next (d.addDays 1) f
    addWorkingDays holiday (next t 30) k

/-! ## DL 344/1990 art. 43 -/

/-- Source: DL 344/1990 [corpo] art. 43 n.º 1 (vigor 1900-01-01). Last day for publishing the regulating diplomas:
two years from the entry into force of the decree (entry date is a parameter). -/
def regulationDeadline (entryIntoForce : Date) : Date := addYears entryIntoForce 2

/-- Source: DL 344/1990 [corpo] art. 43 n.º 1 (vigor 1900-01-01). A regulating diploma of an artistic-education
area complies with art. 43: published in time and containing (n.º 2) transition mechanisms and integration rules
for the schools and for teaching and non-teaching staff. -/
def regulationCompliant (entryIntoForce publication : Date)
    (hasTransition hasSchoolIntegration hasStaffIntegration : Bool) : Prop :=
  onOrBefore publication (regulationDeadline entryIntoForce) ∧
    hasTransition = true ∧ hasSchoolIntegration = true ∧ hasStaffIntegration = true

/-! ## DL 21/1994 art. 7 -/

/-- Source: DL 21/1994 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The DGAC may ask the Commission for an opinion on
the equivalence of a licence only within three weeks of the receipt of the request. -/
def mayRequestOpinion (receipt opinionRequest : Date) : Prop := withinDays receipt opinionRequest 21

/-- Source: DL 21/1994 [decreto] art. 7 n.º 4 (vigor 1900-01-01). The DGAC must notify its decision within three
months (read: from receipt of the request), whether or not it asked for the opinion. -/
def decisionDeadline (receipt : Date) : Date := addMonths receipt 3

/-- Source: DL 21/1994 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Holder of a private pilot licence issued by a
member State may fly aircraft registered in Portugal. -/
def mayFlyPortugueseAircraft (holdsPrivatePilotLicence issuedByMemberState aircraftRegisteredInPT : Bool) : Bool :=
  holdsPrivatePilotLicence && issuedByMemberState && aircraftRegisteredInPT

/-- The opinion window always closes before the decision term (three weeks < three months), for a valid
receipt date. Checked for every day of 1994. -/
theorem opinion_window_before_decision :
    ∀ m ∈ List.range 12, ∀ d ∈ List.range 28,
      (Date.addDays ⟨1994, m + 1, d + 1⟩ 21).toDays < (decisionDeadline ⟨1994, m + 1, d + 1⟩).toDays := by
  decide

/-! ## DL 93/1997 art. 7 and art. 15 -/

/-- Source: DL 93/1997 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The CA may deliberate only with a majority of its
members present, including the president or his substitute. Ordinary sessions are fortnightly. -/
def caQuorum (members present : Nat) (presidentOrSubstitutePresent : Bool) : Prop :=
  2 * present > members ∧ presidentOrSubstitutePresent = true

/-- A majority of members without the president or substitute is not a quorum. -/
theorem majority_without_president_no_quorum (members present : Nat) : ¬ caQuorum members present false := by
  simp [caQuorum]

/-- Categories of the monitor career (art. 15 n.º 2). -/
inductive MonitorCategory | segundaClasse | primeiraClasse | principal | especialista
  deriving DecidableEq, Repr

/-- Candidate profile for a recruitment (years in the immediately lower category, counted by rating). -/
structure MonitorCandidate where
  category : Option MonitorCategory   -- `none`: not yet in the career
  yearsMuitoBom : Nat                 -- years in the current category rated Muito bom
  yearsAtLeastBom : Nat               -- years in the current category rated at least Bom
  technicalCourseYears : Nat          -- duration of the technical-professional course
  schoolingYears : Nat                -- years of schooling completed with success
  deriving Repr

/-- Source: DL 93/1997 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Recruitment rules for each category of the monitor
career: a) especialista from principal with 3 years Muito bom or 5 years Bom; b) principal / 1.ª classe from
1.ª / 2.ª classe with 3 years Bom; c) 2.ª classe from holders of a course of at least 3 years beyond 9 years of
schooling. -/
def mayBeRecruited (target : MonitorCategory) (c : MonitorCandidate) : Prop :=
  match target with
  | .especialista => c.category = some .principal ∧ (c.yearsMuitoBom ≥ 3 ∨ c.yearsAtLeastBom ≥ 5)
  | .principal => c.category = some .primeiraClasse ∧ c.yearsAtLeastBom ≥ 3
  | .primeiraClasse => c.category = some .segundaClasse ∧ c.yearsAtLeastBom ≥ 3
  | .segundaClasse => c.technicalCourseYears ≥ 3 ∧ c.schoolingYears ≥ 9

instance (t : MonitorCategory) (c : MonitorCandidate) : Decidable (mayBeRecruited t c) := by
  cases t <;> unfold mayBeRecruited <;> infer_instance

/-- Minimum years in category before each promotion (fastest track). -/
def minYearsBefore : MonitorCategory → Nat
  | .especialista => 3
  | .principal => 3
  | .primeiraClasse => 3
  | .segundaClasse => 0

/-- No promotion is possible with fewer years in the lower category than `minYearsBefore` (so at least 3 + 3 + 3
years from 2.ª classe to especialista). -/
theorem promotion_needs_min_years (t : MonitorCategory) (c : MonitorCandidate)
    (h : mayBeRecruited t c) (ht : t ≠ .segundaClasse) :
    c.yearsMuitoBom ≥ minYearsBefore t ∨ c.yearsAtLeastBom ≥ minYearsBefore t := by
  cases t <;> simp [mayBeRecruited, minYearsBefore] at * <;> omega

/-! ## DL 21-A/1998 art. 5 -/

/-- Source: DL 21-A/1998 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Last day for the expropriated party, notified by
registered letter, to name its expert: 10 working days (holidays are a parameter). -/
def expertNominationDeadline (holiday : Date → Bool) (notification : Date) : Date :=
  addWorkingDays holiday notification 10

/-- Distance between two amounts. -/
def dist (x y : Int) : Nat := (x - y).natAbs

/-- Sums (twice the mean) of every pair of amounts at the smallest mutual distance. -/
def closestPairSums (a b c : Int) : List Int :=
  let m := min (dist a b) (min (dist b c) (dist a c))
  (if dist a b = m then [a + b] else []) ++ (if dist b c = m then [b + c] else []) ++
    (if dist a c = m then [a + c] else [])

/-- Outcome of the arbitral decision on a concrete value: `value twice` (twice the amount, exact) or undetermined. -/
inductive ArbitralOutcome | value (twice : Int) | undetermined
  deriving DecidableEq, Repr

/-- Source: DL 21-A/1998 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Decision of the three-expert
commission on a concrete value: the majority value if two experts agree; otherwise the mean of the
two closest amounts (`undetermined` by n.º 4 alone if two different pairs are equally close). n.º 1:
one expert per party, the third (chair) named by the president of the Relação de Évora failing
agreement. -/
def arbitralOutcome (a b c : Int) : ArbitralOutcome :=
  if a = b ∨ a = c then .value (2 * a)
  else if b = c then .value (2 * b)
  else match closestPairSums a b c with
    | s :: rest => if rest.all (· == s) then .value s else .undetermined
    | [] => .undetermined

/-- Finding (depends on the reading): art. 5 n.º 4 alone gives no value when the middle one of
three distinct amounts is equidistant from the others. Art. 15 n.º 2 refers to the Code of 1991 (DL
438/91). There is no defect if the exception of n.º 3 brings the rule of the «laudo intermédio»
(Lei 168/1999, anexo, art. 49 n.º 2). -/
theorem arbitral_undetermined_equidistant (a : Int) (d : Nat) (hd : 0 < d) :
    arbitralOutcome a (a + d) (a + 2 * d) = .undetermined := by
  have h1 : dist a (a + d) = d := by simp [dist]; omega
  have h2 : dist (a + d) (a + 2 * d) = d := by simp [dist]; omega
  have h3 : dist a (a + 2 * d) = 2 * d := by simp [dist]; omega
  simp only [arbitralOutcome, closestPairSums, h1, h2, h3]
  have hne1 : ¬ (a = a + d ∨ a = a + 2 * d) := by omega
  have hne2 : ¬ (a + d = a + 2 * d) := by omega
  have hm : min d (min d (2 * d)) = d := by omega
  have h2d : ¬ (2 * d = d) := by omega
  simp [hne1, hne2, hm, h2d]
  omega

/-- Finding (depends on the reading, as the previous one): the amounts 0, 10 and 20. -/
theorem arbitral_undetermined_example : arbitralOutcome 0 10 20 = .undetermined := by decide +kernel

/-- The majority branch agrees with the closest-pair rule: two equal amounts are the closest pair, and their mean
is the common value. -/
theorem majority_is_closest_pair_mean (a c : Int) (h : a ≠ c) :
    closestPairSums a a c = [a + a] := by
  have h1 : dist a a = 0 := by simp [dist]
  have h2 : dist a c ≠ 0 := by simp [dist]; omega
  simp [closestPairSums, h1, h2]

/-- The determined value (doubled) lies between twice the lowest and twice the highest amount. -/
def withinBounds (a b c : Int) : Bool :=
  match arbitralOutcome a b c with
  | .value t => decide (2 * min a (min b c) ≤ t ∧ t ≤ 2 * max a (max b c))
  | .undetermined => true

/-- A determined value lies between the lowest and the highest amount (checked on a grid). -/
theorem arbitral_value_within_bounds :
    ((List.range 6).all fun a => (List.range 6).all fun b => (List.range 6).all fun c =>
      withinBounds a b c) = true := by
  decide +kernel

/-! ## DL 303/1998 arts. 6, 7, 9 -/

/-- Kinds of decision of the Constitutional Court with a taxa frame. -/
inductive TCCase
  | recursoArt84n2       -- art. 6 n.º 1
  | decisaoSumaria       -- art. 6 n.º 2
  | naoConhecimento      -- art. 6 n.º 3
  | reclamacao           -- art. 7 (reclamações, nulidades, esclarecimento/reforma)
  deriving DecidableEq, Repr

/-- Source: DL 303/1998 [corpo] art. 6 (vigor 1900-01-01). Frames in UC (min, max): recursos of art. 84 n.º 2 of
Lei 28/82: 10 to 50; summary decisions: 2 to 10; non-admission of the appeal: 2 to 20. -/
def frameArt6 : TCCase → Option (Nat × Nat)
  | .recursoArt84n2 => some (10, 50)
  | .decisaoSumaria => some (2, 10)
  | .naoConhecimento => some (2, 20)
  | .reclamacao => none

/-- Source: DL 303/1998 [corpo] art. 7 (vigor 1900-01-01). Reclamações (including of summary decisions),
nullity claims and requests for clarification or reform: 5 to 50 UC. -/
def frameUC : TCCase → Nat × Nat
  | .reclamacao => (5, 50)
  | k => (frameArt6 k).getD (0, 0)

/-- Source: DL 303/1998 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The taxa (in UC) is admissible if within the frame;
in exceptional cases the minimum may be reduced down to 1 UC (n.º 1 criteria are judgment, not encoded). -/
def taxaAdmissible (k : TCCase) (exceptional : Bool) (taxaUC : Nat) : Prop :=
  (if exceptional then 1 else (frameUC k).1) ≤ taxaUC ∧ taxaUC ≤ (frameUC k).2

/-- Amount of the taxa in cents for a given UC value (parameter). -/
def taxaCents (uc : Cents) (taxaUC : Nat) : Cents := uc * taxaUC

/-- Every frame is non-empty and its minimum is at least 1 UC, so the exceptional reduction always lowers or keeps
the minimum and never makes a frame empty. -/
theorem frames_nonempty (k : TCCase) : 1 ≤ (frameUC k).1 ∧ (frameUC k).1 ≤ (frameUC k).2 := by
  cases k <;> decide

theorem ordinary_implies_exceptional (k : TCCase) (t : Nat) (h : taxaAdmissible k false t) :
    taxaAdmissible k true t := by
  have := frames_nonempty k
  simp [taxaAdmissible] at *
  omega

/-! ## DL 202/1998 arts. 17, 21; DL 327/1998 art. 2; DL 336/1998 art. 25 -/

/-- Source: DL 202/1998 [corpo] art. 17 n.º 1 (vigor 2005-03-20). A ship within Portuguese jurisdiction is
abandoned when it stays there more than 30 days without master (or whoever commands it) and without shipping agent.
n.º 2: the agent ceases from the date it notifies the capitania (`agentCeased = none`: still has an agent). -/
def shipAbandoned (inJurisdictionThroughout : Bool) (noCommandSince : Date) (agentCeased : Option Date)
    (today : Date) : Prop :=
  inJurisdictionThroughout = true ∧
    match agentCeased with
    | none => False
    | some n => today.toDays > max noCommandSince.toDays n.toDays + 30

theorem ship_not_abandoned_with_agent (j : Bool) (s t : Date) : ¬ shipAbandoned j s none t := by
  simp [shipAbandoned]

/-- "Por um período superior a 30 dias": the 30th day is not enough, the 31st is (counted from the later of the two
dates). -/
theorem ship_abandoned_threshold (s n t : Date) (k : Nat) (ht : t.toDays = max s.toDays n.toDays + k) :
    shipAbandoned true s (some n) t ↔ k > 30 := by
  simp [shipAbandoned, ht]

/-- Publication dates (DR header) of the three decrees. -/
def pubDL202_1998 : Date := ⟨1998, 7, 10⟩
def pubDL327_1998 : Date := ⟨1998, 11, 2⟩
def pubDL336_1998 : Date := ⟨1998, 11, 3⟩

/-- Source: DL 202/1998 [corpo] art. 21 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryDL202_1998 : Date := pubDL202_1998.addDays 30

/-- Source: DL 327/1998 [corpo] art. 2 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryDL327_1998 : Date := pubDL327_1998.addDays 30

/-- Source: DL 336/1998 [decreto] art. 25 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryDL336_1998 : Date := pubDL336_1998.addDays 30

example : entryDL202_1998 = ⟨1998, 8, 9⟩ := by decide +kernel
example : entryDL327_1998 = ⟨1998, 12, 2⟩ := by decide +kernel
example : entryDL336_1998 = ⟨1998, 12, 3⟩ := by decide +kernel

/-! ## DL 336/1998 arts. 10, 13, 14, 24 -/

/-- Source: DL 336/1998 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Last day for concluding the evaluation of the
assets of the Administração do Porto de Lisboa: 180 days after entry into force, plus any extension the Minister of
Finance considers justified (`extensionDays`, 0 if none). -/
def evaluationDeadline (extensionDays : Nat) : Date := entryDL336_1998.addDays (180 + extensionDays)

/-- Source: DL 336/1998 [decreto] art. 13 (vigor 1900-01-01). n.º 1: report and accounts reach the Ministers at
least 30 days before the annual general meeting; n.º 2: the sole auditor reports every quarter. -/
def reportingCompliant (sent annualMeeting : Date) (quarterlyReports : List Bool) : Prop :=
  sent.toDays + 30 ≤ annualMeeting.toDays ∧ quarterlyReports.length = 4 ∧ quarterlyReports.all id = true

/-- Source: DL 336/1998 [decreto] art. 14 (vigor 1900-01-01). n.º 1: first general meeting of APL, S. A., within 30
days of entry into force; n.º 2: the former board and audit commission stay in office until the election date. -/
def firstMeetingInTime (meeting : Date) : Prop := withinDays entryDL336_1998 meeting 30

/-- Source: DL 336/1998 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The former board keeps its powers on day `t`
iff the new governing bodies have not yet been elected (election date `none` = not yet). -/
def formerBoardInOffice (election : Option Date) (t : Date) : Prop :=
  match election with
  | none => True
  | some e => t.toDays < e.toDays

/-- Source: DL 336/1998 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Registration of the transformation, without fees,
must be requested within the 90 days after entry into force (effects on third parties do not depend on it). -/
def registrationInTime (request : Date) : Prop := withinDays entryDL336_1998 request 90

/-- The first general meeting must take place before the evaluation term (without extension) ends:
1999-01-02 against 1999-06-01. -/
theorem firstMeeting_before_evaluation (m : Date) (h : firstMeetingInTime m) :
    m.toDays < (evaluationDeadline 0).toDays := by
  have h1 : (evaluationDeadline 0).toDays = entryDL336_1998.toDays + 180 := by decide +kernel
  simp only [firstMeetingInTime, withinDays] at h
  omega

example : evaluationDeadline 0 = ⟨1999, 6, 1⟩ := by decide +kernel

/-! ## DL 264/1998 arts. 4, 5 -/

/-- Offender type. -/
inductive Offender | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 264/1998 [decreto] art. 4 (vigor 1900-01-01). Coima frame in cents (min, max) for placing on the
market or using annex II substances in breach of annex I: 500 € to 2 500 € (n.º 1); for a legal person acting with
dolo the maximum may rise to 30 000 € (n.º 2); negligence and attempt halve both limits (n.º 3). -/
def coimaFrame264 (o : Offender) (dolo attempt : Bool) : Cents × Cents :=
  let hi : Cents := if o = .colectiva ∧ dolo = true then 3000000 else 250000
  if dolo = false ∨ attempt = true then (25000, hi / 2) else (50000, hi)

theorem coimaFrame264_nonempty (o : Offender) (dolo attempt : Bool) :
    (coimaFrame264 o dolo attempt).1 ≤ (coimaFrame264 o dolo attempt).2 := by
  cases o <;> cases dolo <;> cases attempt <;> decide

theorem negligent_colectiva_below_dolo_singular :
    (coimaFrame264 .colectiva false false).2 < (coimaFrame264 .singular true false).2 := by decide

/-- Source: DL 264/1998 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Allocation of the proceeds of the coimas
(milli-percent): 30 % to the investigating entity, 60 % to the State, 10 % to the Direcção-Geral da Indústria. -/
def allocation264 : List (String × Rate) :=
  [("entidade instrutora", 30000), ("Estado", 60000), ("Direcção-Geral da Indústria", 10000)]

theorem allocation264_total : (allocation264.map (·.2)).sum = 100000 := by decide

/-! ## DL 31/1998 arts. 1, 9 -/

/-- An element considered for the fiscal revaluation. -/
structure RevalElement where
  taxpayerIRCorIRS : Bool
  tangibleOrPropertyInvestment : Bool      -- imobilização corpórea or investimento financeiro em imóveis
  usedInCommercialIndustrialAgricultural : Bool
  minUsefulLifeYears : Nat
  existsAndInUse : Bool                    -- at the revaluation date
  fullyDepreciatedAndAlreadyRevalued : Bool -- n.º 2 a)
  lowValueExpensedInOneYear : Bool          -- n.º 2 b)
  insurerLifeProvisionsProperty : Bool      -- n.º 2 c)
  deriving Repr

/-- Source: DL 31/1998 [corpo] art. 1 n.ºs 1, 2 (vigor 1900-01-01). The element may be revalued: IRC/IRS taxpayer,
tangible fixed asset or property investment used in a commercial, industrial or agricultural activity, minimum useful
life of at least five years, existing and in use, and none of the exclusions of n.º 2. -/
def revaluable (e : RevalElement) : Prop :=
  e.taxpayerIRCorIRS = true ∧ e.tangibleOrPropertyInvestment = true ∧
    e.usedInCommercialIndustrialAgricultural = true ∧ e.minUsefulLifeYears ≥ 5 ∧ e.existsAndInUse = true ∧
    e.fullyDepreciatedAndAlreadyRevalued = false ∧ e.lowValueExpensedInOneYear = false ∧
    e.insurerLifeProvisionsProperty = false

/-- Source: DL 31/1998 [corpo] art. 1 n.º 3 (vigor 1900-01-01). Reference date of the revaluation: 1997-12-31; if
the tax period does not coincide with the calendar year, for the period in progress on 1997-12-31: its start date
if it ends in the 2nd half of 1998 (a), its end date if it ends in the 1st half of 1998 (b). -/
def revaluationReferenceDate (calendarYear : Bool) (periodStart periodEnd : Date) : Option Date :=
  if calendarYear then some ⟨1997, 12, 31⟩
  else if periodEnd.y = 1998 ∧ 7 ≤ periodEnd.m ∧ periodEnd.m ≤ 12 then some periodStart
  else if periodEnd.y = 1998 ∧ 1 ≤ periodEnd.m ∧ periodEnd.m ≤ 6 then some periodEnd
  else none

theorem semesters_cover_1998 (s e : Date) (he : e.y = 1998) (hm : 1 ≤ e.m ∧ e.m ≤ 12) :
    (revaluationReferenceDate false s e).isSome := by
  unfold revaluationReferenceDate
  by_cases h : 7 ≤ e.m
  · have h' : e.m ≤ 12 := hm.2
    simp [he, h, h']
  · have h1 : 1 ≤ e.m := hm.1
    have h2 : e.m ≤ 6 := by omega
    simp [he, h, h1, h2]

/-- Source: DL 31/1998 [corpo] art. 1 n.º 4 (vigor 1900-01-01). The revaluation is recorded in the balance sheet of
the period containing the reference date (index `k`) or, if it could not be done in time, of the next one. -/
def balanceSheetOk (k balancePeriod : Nat) (couldNotInTime : Bool) : Prop :=
  balancePeriod = k ∨ (couldNotInTime = true ∧ balancePeriod = k + 1)

/-- Source: DL 31/1998 [corpo] art. 9 2) (vigor 1900-01-01). IRC to add in the year the leased assets are returned,
in units of 10⁻⁵ cent: for each earlier year, the IRC not assessed because of the revaluation plus that IRC times
(10 % × years elapsed). Input: list of (IRC not assessed, years elapsed). -/
def ircRecaptureScaled (years : List (Cents × Nat)) : Int :=
  (years.map fun p => scaled p.1 100000 + scaled p.1 (10000 * p.2)).sum

/-- Source: DL 31/1998 [corpo] art. 9 3) (vigor 1900-01-01). IRS: amount added to the taxable income of the year the
assets are returned, in units of 10⁻⁵ cent: each accepted increase in depreciation increased by 10 % per year or
fraction elapsed since the year it was accepted (input: years, a started year counting as one). n.º 1): the result
is computed as if there had been no revaluation. -/
def irsAddBackScaled (increments : List (Cents × Nat)) : Int :=
  (increments.map fun p => scaled p.1 (100000 + 10000 * p.2)).sum

/-- The surcharge doubles the recaptured IRC after ten years elapsed (single year). -/
theorem irc_recapture_doubles_at_ten (x : Cents) : ircRecaptureScaled [(x, 10)] = 2 * scaled x 100000 := by
  simp [ircRecaptureScaled, scaled]; omega

/-- For a single earlier year, IRC (2) and IRS (3) use the same multiplier 1 + 10 % × years. -/
theorem irc_irs_same_multiplier (x : Cents) (n : Nat) :
    ircRecaptureScaled [(x, n)] = irsAddBackScaled [(x, n)] := by
  simp [ircRecaptureScaled, irsAddBackScaled, scaled]; rw [Int.mul_add]

/-! ## DL 87/1999 arts. 2, 3, 4, 5 -/

/-- Territorial scope of a request for authorisation of public shows or street collections. -/
inductive Scope | continente | regiaoAutonoma | municipio
  deriving DecidableEq, Repr

inductive Authority | ministroAdministracaoInterna | presidenteGovernoRegional | presidenteCamara
  deriving DecidableEq, Repr

/-- Source: DL 87/1999 [corpo] art. 2 n.º 1 (vigor 2011-12-01). Authority to which the request is addressed:
MAI for the continent (a), the regional government president for the Autonomous Regions (b), the mayor when the
request is limited to one municipality (d, read as special). -/
def competentAuthority : Scope → Authority
  | .continente => .ministroAdministracaoInterna
  | .regiaoAutonoma => .presidenteGovernoRegional
  | .municipio => .presidenteCamara

/-- Source: DL 87/1999 [corpo] art. 2 n.ºs 2, 3 (vigor 2011-12-01). The request is timely if made between 60 and 30
days before the start, unless it concerns shows or street collections for victims of disasters and public
calamities; the duration requested is at most seven days. -/
def requestValid (request start : Date) (durationDays : Nat) (forDisasterVictims : Bool) : Prop :=
  (forDisasterVictims = true ∨
    (request.toDays + 30 ≤ start.toDays ∧ start.toDays ≤ request.toDays + 60)) ∧ durationDays ≤ 7

/-- Obligations after authorisation (times in hours from a common origin for n.º 1 a)). -/
structure CollectionCompliance where
  publicityHour : Nat
  startHour : Nat
  authorisedEnd : Date
  accountsRendered : Date
  bankReport : Option Date   -- `none` when no bank account / phone line was used
  deriving Repr

/-- Source: DL 87/1999 [corpo] art. 3 (vigor 1900-01-01). n.º 1 a): dates publicised at least 48 hours before;
b): accounts rendered and published within 30 days of the end of the authorised date; n.º 3: credit institutions and
telecom operators report the amounts within 10 days of that end. -/
def collectionCompliant (c : CollectionCompliance) : Prop :=
  c.publicityHour + 48 ≤ c.startHour ∧ withinDays c.authorisedEnd c.accountsRendered 30 ∧
    match c.bankReport with
    | none => True
    | some r => withinDays c.authorisedEnd r 10

/-- The two contra-ordenações of art. 4 n.º 1. -/
inductive Offence87 | semAutorizacao | naoPrestacaoContas
  deriving DecidableEq, Repr

/-- Source: DL 87/1999 [corpo] art. 4 (vigor 1900-01-01). Coima frame in escudos (min, max): legal persons a)
500 000$00 to 1 000 000$00, b) 1 000 000$00 to 2 000 000$00 (n.º 2); natural persons a) 250 000$00 to 500 000$00,
b) 500 000$00 to 750 000$00 (n.º 3); negligence punishable (n.º 4); complicity, attempt or special mitigation halve
both limits (n.º 5). -/
def coimaFrame87 (o : Offender) (f : Offence87) (halved : Bool) : Int × Int :=
  let base : Int × Int := match o, f with
    | .colectiva, .semAutorizacao => (500000, 1000000)
    | .colectiva, .naoPrestacaoContas => (1000000, 2000000)
    | .singular, .semAutorizacao => (250000, 500000)
    | .singular, .naoPrestacaoContas => (500000, 750000)
  if halved then (base.1 / 2, base.2 / 2) else base

theorem coimaFrame87_nonempty (o : Offender) (f : Offence87) (h : Bool) :
    (coimaFrame87 o f h).1 ≤ (coimaFrame87 o f h).2 := by
  cases o <;> cases f <;> cases h <;> decide

/-- Legal persons are never below natural persons, at either limit. -/
theorem colectiva_dominates (f : Offence87) (h : Bool) :
    (coimaFrame87 .singular f h).1 ≤ (coimaFrame87 .colectiva f h).1 ∧
      (coimaFrame87 .singular f h).2 ≤ (coimaFrame87 .colectiva f h).2 := by
  cases f <;> cases h <;> decide

/-- Source: DL 87/1999 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Proceeds of the coimas: 60 % to the State, 40 % to
the entity that issued the notice (milli-percent). n.º 1: instruction and application by the art. 2 n.º 1
authorities. -/
def allocation87 : List (String × Rate) := [("Estado", 60000), ("entidade autuante", 40000)]

theorem allocation87_total : (allocation87.map (·.2)).sum = 100000 := by decide

end Law.Acts.Varios.P2004
