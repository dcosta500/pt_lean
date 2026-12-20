import Law.Common

/-!
# Lei 15-A/1998 (Lei Orgânica do Regime do Referendo), arts. 135 – 251 (selected)

## Articles formalized
* 135 (journalists at polling stations: images near the booths, reporting within 500 m, disturbance).
* 149 (polling-station documents to the intermediate assembly within 24 h, in person against receipt or
  registered post).
* 150 (one intermediate assembly per continental district and per Autonomous Region; splitting only in Lisboa,
  Porto, Aveiro, Braga, Setúbal, decided by the 14th day before, contiguous municipalities).
* 156 (intermediate count starts at 9 h of the 2nd day after the vote; after postponement / nullity it meets on the
  2nd day after that vote), 157 (missing elements: start anyway, new meeting within 48 h; provisional telegraphic
  basis only in the Autonomous Regions), 160 (acta; two copies posted to the general assembly within 2 days after
  conclusion), 162 (certificates within 3 days to intervening parties / groups that request them).
* 165 (general assembly constituted by the antevéspera; starts at 9 h of the 9th day after the vote),
  167 (acta posted to the CNE within 2 days after conclusion), 170 (official results map: contents and the
  denominators of each percentage; publication within 8 days of receiving the acta).
* 183 (travel of persons outside the public administration: public-servant regime, allowances at the category
  "técnico superior de 1.ª classe, 1.º escalão").
* 191 (accessory suspension of political rights, 6 months – 5 years, by "concreta gravidade").
* 251 (regionalisation referendum: national and regional favourable majority, turnout condition for an affirmative
  answer, a region answering "no" is not instituted until a new regional consultation says "yes").
* Locally restated from other articles of the same act (read from the DB): art. 122 n.º 1 a) (new vote "no mesmo
  dia da semana seguinte"), art. 171 n.ºs 1 – 2 and 4 (special counting rules after postponement / nullity),
  art. 240 (general turnout condition).

## Modelling choices and readings
* Days are `Nat` day numbers; `R` is the referendum day. "o 2.º dia seguinte" = `R + 2`, "até ao 14.º dia anterior"
  = on or before `R - 14`, "antevéspera" = `R - 2`, "nos dois dias posteriores àquele em que se concluir" = on or
  before `c + 2`, "dentro das quarenta e oito horas seguintes" = within 2 days. Art. 149's 24 h are counted in hours
  from the end of the vote.
* Judgment facts ("por forma que possa comprometer o segredo de voto", "geograficamente contíguos", "concreta
  gravidade") are `Bool` inputs. The public-servant travel regime and pay tables (art. 183) are parameters.
* Art. 251 n.º 1, "maioria dos cidadãos eleitores que se tenham pronunciado": reading `A` counts only "sim" and
  "não" answers as having pronounced; reading `B` also counts blank answers. `readings_differ_iff` gives the exact
  cases. Art. 251 n.º 2's turnout is taken over the electorate that voted on the question (national or regional).
* Art. 170 opens with alíneas a) – e) unnumbered and then "2 -": the unnumbered part is read as n.º 1 (drafting
  artefact, no effect).

## Findings
* `postponed_count_conflict`: depends on the reading. After a postponed vote (art. 122 n.º 1 a): new
  vote on `R + 7`), by art. 156 n.º 2 the intermediate assembly «reúne no 2.º dia seguinte ao da
  votação para completar as operações de apuramento» (`R + 9`). By art. 171 n.º 2 the intermediate
  operations «ainda não efectuadas» «competem à assembleia de apuramento geral, que se reúne para o
  efeito no dia seguinte ao da votação» (`R + 8`); n.º 4 extends it to nullity.
  - neither rule displaces the other: the same operation belongs to two bodies on two different
    days;
  - art. 171, «Regras especiais de apuramento», prevails: the general assembly completes the count
    and art. 156 n.º 2 is not applied. No defect.

## Other theorems
* `intermediate_acta_slack`: if the intermediate count ends within art. 157 n.º 2's 48 h after its start, its acta is
  posted by `R + 6`, at least 3 days before the general assembly starts (art. 165 n.º 2). Postal transit is not
  bounded by the law.
* `journalist_beyond_500`: outside the station and beyond 500 m, gathering reporting material is never caught by
  art. 135 b); only disturbance (c) remains.
* `split_only_listed`: only the five named districts can have more than one intermediate assembly.
* `national_no_blocks_every_region`, `regional_no_blocks`: art. 251 matches CRP-style dependence of the regional
  answers on the national one; a region's "no" blocks it whatever the national result.
* `affirmative_needs_turnout_251_eq_240`: for an affirmative answer, art. 251 n.º 2 adds nothing to art. 240.

## Notes
* Art. 251 n.º 2 restricts only affirmative answers; art. 240 states the turnout condition for every referendum, and
  since institution needs a favourable vote anyway (n.º 1), a non-binding "no" changes nothing: no finding.
* Art. 150 is cited at vigor 2011-12-01 (director-geral de Administração Interna).

## Left out
Purely organisational parts: who receives art. 150 n.º 3's communication, the contents of the actas (160 n.º 1,
167 n.º 1) beyond the posting deadlines, the elements of art. 157 n.º 1.
-/

namespace Law.Acts.Lei_15_A_1998.P021

open Law

/-! ## Art. 135: journalists at polling stations -/

/-- Facts about a journalist's conduct at a polling station. -/
structure PressConduct where
  imagesOrApproachBooths : Bool   -- a) colher imagens ou aproximar-se das câmaras de voto
  imagesMayCompromise : Bool      -- judgment: "por forma que possa comprometer o segredo de voto"
  otherReportingElements : Bool   -- b) outros elementos de reportagem
  elementsMayCompromise : Bool    -- judgment for b)
  inside : Bool                   -- inside the assembleia de voto
  distanceM : Nat                 -- distance from the assembly, metres (when outside)
  disturbsVoting : Bool           -- c) perturbar de qualquer modo o acto da votação

/-- Source: Lei 15-A/1998 [decreto] art. 135 (vigor 1900-01-01). A journalist at a polling station breaches the
article iff a) images / approaching the booths that may compromise secrecy, b) other reporting elements that may
compromise secrecy, inside or outside up to 500 m, or c) any disturbance of the vote. -/
def pressForbidden (c : PressConduct) : Bool :=
  (c.imagesOrApproachBooths && c.imagesMayCompromise)
  || (c.otherReportingElements && c.elementsMayCompromise && (c.inside || decide (c.distanceM ≤ 500)))
  || c.disturbsVoting

theorem journalist_beyond_500 (c : PressConduct) (hout : c.inside = false) (hd : 500 < c.distanceM)
    (ha : c.imagesOrApproachBooths = false) :
    pressForbidden c = c.disturbsVoting := by
  have : decide (c.distanceM ≤ 500) = false := by simp; omega
  simp [pressForbidden, hout, ha, this]

/-! ## Art. 149: documents to the intermediate assembly -/

inductive Delivery where
  | personalAgainstReceipt
  | registeredPost
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 15-A/1998 [decreto] art. 149 (vigor 1900-01-01). The mesa president's sending of actas, cadernos and
documents is lawful iff done in person against receipt or by registered post ("seguro do correio") within the 24 h
following the vote (`h` = hours after the end of the vote). -/
def documentsSentOk (how : Delivery) (h : Nat) : Bool :=
  (how == .personalAgainstReceipt || how == .registeredPost) && decide (h ≤ 24)

/-! ## Art. 150: intermediate assemblies -/

inductive Area where
  | district (name : String)
  | autonomousRegion (name : String)
  deriving DecidableEq, Repr

/-- Source: Lei 15-A/1998 [decreto] art. 150 n.º 2 (vigor 2011-12-01). The districts where more than one
intermediate assembly may be constituted. -/
def splittableDistricts : List String := ["Lisboa", "Porto", "Aveiro", "Braga", "Setúbal"]

/-- Source: Lei 15-A/1998 [decreto] art. 150 n.ºs 1 – 2 (vigor 2011-12-01). `n` intermediate assemblies in an area
are lawful iff `n = 1`, or `n > 1` in one of the five listed districts by a decision of the director-geral taken on
or before day `R - 14`, with each assembly covering geographically contiguous municipalities (judgment). -/
def assembliesOk (a : Area) (n R decisionDay : Nat) (contiguous : Bool) : Bool :=
  n == 1 ||
  (match a with
   | .district name => decide (name ∈ splittableDistricts)
   | .autonomousRegion _ => false)
  && decide (1 < n) && decide (decisionDay + 14 ≤ R) && contiguous

theorem split_only_listed (a : Area) (n R d : Nat) (cg : Bool) (h : 1 < n)
    (hok : assembliesOk a n R d cg = true) :
    ∃ name, a = .district name ∧ name ∈ splittableDistricts := by
  cases a with
  | district name =>
    refine ⟨name, rfl, ?_⟩
    have hn : (n == 1) = false := by simp; omega
    simp [assembliesOk, hn] at hok
    exact hok.1.1.1
  | autonomousRegion name =>
    have hn : (n == 1) = false := by simp; omega
    simp [assembliesOk, hn] at hok

/-! ## Arts. 156, 157, 160, 162: intermediate count -/

/-- Source: Lei 15-A/1998 [decreto] art. 156 n.º 1 (vigor 1900-01-01). The intermediate assembly starts at 9 h of the
2nd day after the referendum day `R`. -/
def intermediateStartDay (R : Nat) : Nat := R + 2
def intermediateStartHour : Nat := 9

/-- Source: Lei 15-A/1998 [decreto] art. 156 n.º 2 (vigor 1900-01-01). After postponement or nullity of the vote in
some polling station, the intermediate assembly meets on the 2nd day after that vote (`V`) to complete the count. -/
def intermediateReconveneDay (V : Nat) : Nat := V + 2

/-- Source: Lei 15-A/1998 [decreto] art. 157 n.º 2 (vigor 1900-01-01). With elements missing, the count starts with
those received and the new meeting to conclude must be within 48 h (2 days) of the start day `s`. -/
def newMeetingOk (s m : Nat) : Bool := decide (s ≤ m ∧ m ≤ s + 2)

/-- Source: Lei 15-A/1998 [decreto] art. 157 n.º 3 (vigor 1900-01-01). A provisional count based on telegraphic
correspondence from the câmara presidents is allowed only in the Autonomous Regions. -/
def telegraphicBasisAllowed : Area → Bool
  | .autonomousRegion _ => true
  | .district _ => false

/-- Source: Lei 15-A/1998 [decreto] art. 160 n.º 2 (vigor 1900-01-01). Two copies of the intermediate acta are
posted (registered) to the general assembly within the two days after the conclusion day `c`. -/
def intermediateActaPostedOk (c p : Nat) : Bool := decide (c ≤ p ∧ p ≤ c + 2)

/-- Source: Lei 15-A/1998 [decreto] art. 162 (vigor 1900-01-01). The court registry must issue certificates or
photocopies of the intermediate acta within 3 days, to parties or citizen groups that took part in the campaign and
requested them (request on day `q`; result is the last day to issue). -/
def certificateDue (intervening requested : Bool) (q : Nat) : Option Nat :=
  if intervening && requested then some (q + 3) else none

/-! ## Arts. 165, 167, 170: general count -/

/-- Source: Lei 15-A/1998 [decreto] art. 165 n.º 1 (vigor 1900-01-01). The general assembly must be constituted by
the antevéspera of the referendum day. -/
def generalConstitutedOk (R d : Nat) : Bool := decide (d + 2 ≤ R)

/-- Source: Lei 15-A/1998 [decreto] art. 165 n.º 2 (vigor 1900-01-01). The general assembly starts at 9 h of the 9th
day after the referendum day. -/
def generalStartDay (R : Nat) : Nat := R + 9

/-- Source: Lei 15-A/1998 [decreto] art. 167 n.º 2 (vigor 1900-01-01). Two copies of the general acta are posted
(registered) to the CNE within the two days after the conclusion day `c`. -/
def generalActaPostedOk (c p : Nat) : Bool := decide (c ≤ p ∧ p ≤ c + 2)

theorem intermediate_acta_slack (R m c p : Nat)
    (hm : newMeetingOk (intermediateStartDay R) m = true) (hc : c ≤ m)
    (hp : intermediateActaPostedOk c p = true) :
    p ≤ R + 6 ∧ p + 3 ≤ generalStartDay R := by
  simp [newMeetingOk, intermediateActaPostedOk, intermediateStartDay, generalStartDay] at *
  omega

/-- A percentage as an exact fraction `num / den` (den = 0 means undefined). -/
structure Pct where
  num : Nat
  den : Nat
  deriving DecidableEq, Repr

/-- Counts of one question. -/
structure QuestionCount where
  yes : Nat
  no : Nat
  blank : Nat
  deriving DecidableEq, Repr

/-- Inputs of the official map. -/
structure MapInput where
  registered : Nat
  voters : Nat
  valid : Nat
  blank : Nat
  null : Nat
  questions : List QuestionCount
  deriving Repr

/-- Source: Lei 15-A/1998 [decreto] art. 170 a) – e) (vigor 1900-01-01). The percentages of the official map with
their denominators: voters / non-voters over registered; valid / blank / null over voters; yes / no per question over
valid votes; blank answers per question over voters. -/
structure ResultsMap where
  registered : Nat
  votersPct : Pct
  nonVotersPct : Pct
  validPct : Pct
  blankPct : Pct
  nullPct : Pct
  perQuestion : List (Pct × Pct × Pct)   -- yes, no, blank answers
  deriving Repr

def buildMap (m : MapInput) : ResultsMap :=
  { registered := m.registered
    votersPct := ⟨m.voters, m.registered⟩
    nonVotersPct := ⟨m.registered - m.voters, m.registered⟩
    validPct := ⟨m.valid, m.voters⟩
    blankPct := ⟨m.blank, m.voters⟩
    nullPct := ⟨m.null, m.voters⟩
    perQuestion := m.questions.map fun q => (⟨q.yes, m.valid⟩, ⟨q.no, m.valid⟩, ⟨q.blank, m.voters⟩) }

/-- Source: Lei 15-A/1998 [decreto] art. 170 n.º 2 (vigor 1900-01-01). The CNE publishes the map in the Diário da
República within the 8 days following receipt (day `r`) of the general acta. -/
def mapPublishedOk (r p : Nat) : Bool := decide (r ≤ p ∧ p ≤ r + 8)

theorem map_voters_nonvoters_sum (m : MapInput) (h : m.voters ≤ m.registered) :
    (buildMap m).votersPct.num + (buildMap m).nonVotersPct.num = (buildMap m).votersPct.den := by
  simp [buildMap]; omega

/-! ## Art. 183: travel allowances -/

/-- Public-service categories relevant here (only the one named by the article is distinguished). -/
inductive Category where
  | tecnicoSuperior1aClasse1Escalao
  | otherCategory
  deriving DecidableEq, Repr

/-- Source: Lei 15-A/1998 [decreto] art. 183 n.ºs 1 – 2 (vigor 1900-01-01). A person not bound to the public
administration, travelling in functions to which they were legally designated for the referendum, is paid allowances
under the public-servant regime (`regime`, parameter) at the category "técnico superior de 1.ª classe, 1.º escalão";
otherwise the article grants nothing. -/
def travelAllowance (regime : Category → Nat → Cents) (notPublicAdmin legallyDesignated : Bool) (days : Nat) :
    Option Cents :=
  if notPublicAdmin && legallyDesignated then some (regime .tecnicoSuperior1aClasse1Escalao days) else none

/-! ## Art. 191: accessory penalty -/

/-- Source: Lei 15-A/1998 [decreto] art. 191 (vigor 1900-01-01). Accessory suspension of the rights of CRP arts. 49,
50, 52 n.º 3, 124 n.º 1 and 207, from 6 months to 5 years, may be imposed for referendum crimes "atenta a concreta
gravidade do facto" (judgment input). Months. -/
def suspensionOk (crimeRelatedToReferendum gravityWarrants : Bool) (months : Nat) : Bool :=
  crimeRelatedToReferendum && gravityWarrants && decide (6 ≤ months ∧ months ≤ 60)

/-- Source: Lei 15-A/1998 [decreto] art. 191 (vigor 1900-01-01). The constitutional provisions whose rights can be
suspended. -/
def suspendedRights : List String := ["49", "50", "52.3", "124.1", "207"]

/-! ## Postponement: arts. 122, 156 n.º 2, 171 -/

/-- Source: Lei 15-A/1998 [decreto] art. 122 n.º 1 a) (vigor 2011-12-01). A postponed vote is held "no mesmo dia da
semana seguinte". -/
def postponedVoteDay (R : Nat) : Nat := R + 7

/-- Source: Lei 15-A/1998 [decreto] art. 171 n.ºs 1 – 2 and 4 (vigor 1900-01-01). After postponement or nullity, the
outstanding intermediate operations and the conclusion of the general count belong to the general assembly, which
meets "no dia seguinte ao da votação". -/
def generalCompletesDay (V : Nat) : Nat := V + 1

inductive Body where
  | intermediateAssembly
  | generalAssembly
  deriving DecidableEq, Repr

/-- Art. 156 n.º 2: who completes the outstanding intermediate count, and when. -/
def byArt156 (V : Nat) : Body × Nat := (.intermediateAssembly, intermediateReconveneDay V)
/-- Art. 171 n.º 2: who completes the outstanding intermediate count, and when. -/
def byArt171 (V : Nat) : Body × Nat := (.generalAssembly, generalCompletesDay V)

/-- Finding that depends on the reading: if neither art. 156 n.º 2 nor art. 171 displaces the other,
the count after a postponed vote belongs to two bodies on two days. No defect if art. 171 prevails.
-/
theorem postponed_count_conflict (R : Nat) :
    let V := postponedVoteDay R
    byArt156 V = (.intermediateAssembly, R + 9) ∧ byArt171 V = (.generalAssembly, R + 8) ∧
    byArt156 V ≠ byArt171 V := by
  simp [postponedVoteDay, byArt156, byArt171, intermediateReconveneDay, generalCompletesDay]

/-! ## Art. 251: the regionalisation referendum -/

/-- Counts on one question, in the electorate entitled to answer it. -/
structure QResult where
  E : Nat
  yes : Nat
  no : Nat
  blank : Nat
  null : Nat
  deriving DecidableEq, Repr

def QResult.voters (r : QResult) : Nat := r.yes + r.no + r.blank + r.null

inductive Reading where
  | A   -- only "sim"/"não" answers have "pronounced"
  | B   -- blank answers also count
  deriving DecidableEq, Repr

def pronounced : Reading → QResult → Nat
  | .A, r => r.yes + r.no
  | .B, r => r.yes + r.no + r.blank

/-- Source: Lei 15-A/1998 [decreto] art. 251 n.º 1 (vigor 1900-01-01). Favourable vote of the majority of the electors
who pronounced. -/
def favourable (rd : Reading) (r : QResult) : Bool := decide (2 * r.yes > pronounced rd r)

/-- Source: Lei 15-A/1998 [decreto] art. 240 (vigor 1900-01-01). Binding only when voters exceed half the registered
electors. -/
def binding240 (r : QResult) : Bool := decide (2 * r.voters > r.E)

/-- Source: Lei 15-A/1998 [decreto] art. 251 n.º 2 (vigor 1900-01-01). "No caso de resposta afirmativa, o referendo só
tem efeito vinculativo quando o número de votantes for superior a metade dos eleitores inscritos". -/
def bindingAffirmative251 (rd : Reading) (r : QResult) : Bool :=
  favourable rd r && decide (2 * r.voters > r.E)

/-- Source: Lei 15-A/1998 [decreto] art. 251 n.ºs 1 and 3 (vigor 1900-01-01). The instituting law of a region can be
approved iff the national question and that region's question both receive a favourable majority; if the national
answer is favourable and the region's is negative, the region is not instituted until a new consultation restricted
to it is favourable (`retry`). -/
def regionInstitutable (rd : Reading) (national regional : QResult) (retry : Option QResult) : Bool :=
  favourable rd national &&
    (favourable rd regional || match retry with
      | some r => favourable rd r
      | none => false)

theorem national_no_blocks_every_region (rd : Reading) (n reg : QResult) (t : Option QResult)
    (h : favourable rd n = false) : regionInstitutable rd n reg t = false := by
  simp [regionInstitutable, h]

theorem regional_no_blocks (rd : Reading) (n reg : QResult)
    (h : favourable rd reg = false) : regionInstitutable rd n reg none = false := by
  simp [regionInstitutable, h]

theorem affirmative_needs_turnout_251_eq_240 (rd : Reading) (r : QResult) (h : favourable rd r = true) :
    bindingAffirmative251 rd r = binding240 r := by
  simp [bindingAffirmative251, binding240, h]

theorem readings_differ_iff (r : QResult) :
    favourable .A r ≠ favourable .B r ↔ (r.yes > r.no ∧ r.yes ≤ r.no + r.blank) := by
  simp only [favourable, pronounced]
  constructor
  · intro h
    by_cases h1 : 2 * r.yes > r.yes + r.no <;> by_cases h2 : 2 * r.yes > r.yes + r.no + r.blank <;>
      simp_all <;> omega
  · intro ⟨h1, h2⟩
    have a : 2 * r.yes > r.yes + r.no := by omega
    have b : ¬ 2 * r.yes > r.yes + r.no + r.blank := by omega
    simp [a, b]

end Law.Acts.Lei_15_A_1998.P021
