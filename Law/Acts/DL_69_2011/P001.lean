import Law.Common
import Law.LGT.Deadlines
import Law.Prazos.Counting

/-!
# DL 69/2011: construction activity (annex I, the InCI regime) and its transitional provisions

## Articles formalized
Decree (`[decreto]`): 8 (transitional rules), 10 (regulatory acts stay in force, 60 days to approve new ones).
Annex (`[anexo]`): 4 (alvará), 5 (validity of the alvará), 6 (título de registo), 6-A (EU providers),
8 (idoneidade), 10 (economic and financial capacity), 11 (entry), 14 (raising a class), 15 (new subcategories),
17 (technicians), 18 (minimum conditions to stay), 19 (revalidation), 20 (reassessment), 22 (procedure),
25 (duties towards InCI), 26 (consortia), 29 (form and content of contracts), 32 (information from owners),
34 (auto de notícia), 37 (contra-ordenações), 38 (accessory sanctions).

## Modelling choices and readings
* The class table of the portaria (art. 4 n.º 5) is a parameter `Classes` (limit of each class, highest class).
  "Valor limite da classe anterior" is `limit (c - 1)`. Percentages are tested without rounding
  (`p * limit ≤ 100 * value`). Money is in cents (integers).
* Periods of the annex: its art. 55 says «Na contagem de todos os prazos fixados no presente diploma
  aplicam-se as regras do Código do Procedimento Administrativo». Under that Code (art. 72 of that
  of 1991, now art. 87 of that of 2015) the day of the event is not counted, the period is suspended
  on Saturdays, Sundays and holidays, and an end on a day when the service before which the act is
  done is closed passes to the next working day (`Law.Prazos.cpaEnd`; `C : Cal` is any calendar).
  The 30 days of art. 8 n.º 6 b) and the 22 of art. 17 n.º 3 are not for an act before a service, so
  their end is not transferred (`addC`).
* Periods in months or years end on the corresponding day (`addMonths`, `addYears` of
  `Law.LGT.Deadlines`). Those over six months include weekends and holidays (CPA 87 d)). For the six
  months of art. 20 n.º 5 the CPA would also suspend the count on those days, but it does not say
  how in a period of months; `addMonths` gives the earliest end. All of them are validities,
  durations of a sanction or a suspension, times to wait before a new request, the time for which a
  decision still counts (art. 8 n.º 5, `decisionsStillCount`) or for which the contracts are kept
  (art. 29 n.º 5, `archiveUntil`). None is for an act
  before a service, so the end is not transferred: it may be a Sunday or a holiday.
* The 24 hours of art. 32 n.º 2 are an input in hours. Art. 87 e) of the CPA of 2015 takes a period
  of 24 hours as one day, which would then be a working day; the Code of 1991 had no such rule.
* Art. 55 is in the annex, the regime of DL 12/2004 republished, and «presente diploma» is that
  regime. The decree has no rule of its own, so for the 10 days of its art. 8 n.º 7 the rule is an
  argument (`Contagem`): administrative, because the title is handed in to a public institute (CPA
  of 1991 art. 2 n.º 2 b)), or civil (Código Civil arts. 279 and 296). The 60 days of its art. 10
  n.º 3 are for regulations to be approved, not for a procedure: they are calendar days (Código
  Civil 296).
* Facts left to judgment (technical capacity "adequada", "razões atendíveis", "gravidade que o justifique") and
  facts that come from other provisions (minimum technical staff, art. 9 n.º 4) are named inputs.
* Art. 8 n.º 6 b): a legal person whose representative is no longer idóneo stays idóneo for 30 days from the
  knowledge of the fact (counted under the CPA) and regains idoneidade if the representative is
  replaced.
* Art. 18 n.º 2: each of the conditions b), c), d) and e) is satisfied by the last year or by the three-year
  average (the sum of the three years against three times the threshold); e) is taken as one unit (both indicators
  by the last year, or both by their averages). Art. 18 n.º 4 and the n.ºs 5 and 6 for holders of class 1 only are
  read as: first revalidation after entry, no test at all; second, only non-null personnel costs and non-negative
  own capital; otherwise the n.º 3 test. Art. 18 n.º 7: during the first two revalidations after a raise of the highest
  class, conditions b) and d) are tested against the previously highest class (`classForBD`); the new class is not
  tested on them, and no extra minimum is applied for it.
* Art. 14 n.º 4 b) and art. 15 n.º 2 c): the reference to art. 18 n.º 1 e) with n.ºs 2, 4 and 5 is read as "the
  e)-test accepted by last year or average, unless the company is exempt" (`eExempt` is an input).
* Art. 19 n.º 8 says that failing n.ºs 2, 4 and 5 prevents revalidation, while n.º 4 lets a late filer revalidate
  with an aggravated fee. Both are kept: `Leitura.especial` lets n.º 4 operate, `Leitura.literal` reads n.º 8 as
  failing every late filing (`n4_vazio_na_leitura_literal`).
* Art. 37 n.º 1 a): the maximum for a natural person is cut to the maximum of the general regime when 44 800 € is
  above it. That maximum is not in the text and is a parameter. Art. 37 n.º 5: attempt and negligence halve both
  limits once, also when both are present; halving rounds down to the cent.
* Art. 38 n.º 3: the two years run from the final conviction, not from when the sanction starts to be served.
* Art. 25: the 22 days run from the event (from the knowledge for n.º 1 d)); for n.º 2 b) from the request.
* In arts. 6-A n.º 3, 19 n.º 5, 22 n.ºs 2, 5 and 7, 25 n.ºs 1 d) and 2, and 38 n.º 2 the act is
  about something that must exist first (a file, a request, a decision), and is not in time before
  it. A title handed in early complies (decreto art. 8 n.ºs 7 and 8). So does a notice of a change
  given before the change (arts. 17 n.º 2 and 25 n.º 1, except d)): the text does not exclude it,
  art. 19 n.º 1 admits it for the cessation of e) («que pretende cessar a sua actividade»), and InCI
  already knows of the change.

## Findings
None. The annex republishes DL 12/2004, which Lei 41/2015 art. 54.º a) revoked («São revogados: a) O
Decreto-Lei n.º 12/2004, de 9 de janeiro»); the DB prints it here without that mark.

## Notes (not findings)
* `prazo_17_vs_25`: the cessation of a technician of the company is a change in a condition of art.
  9 that may change the classification, which art. 25 n.º 1 a) requires to be communicated in 22
  days; art. 17 n.º 2 requires the same event to be communicated in 15 days. Withdrawn as a finding:
  it concerns the revoked regime.

## Observations (not claimed as errors)
* `portarias_sem_lacuna`, `portarias_disjuntas`: the annual class tables (31 October, 1 February to 31 January)
  cover every date once; art. 5's 31 January is the last day of a table.
* `art6_art29_complementares`: the value a título de registo may cover is exactly the value for which no written
  contract is required.
* `capMin_monotona`, `capMin_topo`: the 20 % rule for the highest class never makes it cheaper
  than a lower class, and is stricter than 10 % of its own limit iff the limit of the highest class is less than
  twice that of the one before.
* `idoneidade_N3c_sem_fim`: art. 8 n.º 3 c) never stops counting while the last decision has not been fully
  complied with (n.º 5 only starts then). `graca_30_dias`: art. 8 n.º 1 asks idoneidade of representatives, but
  n.º 6 b) lets a legal person stay idónea for 30 days.
* `n4_vazio_na_leitura_literal`: see readings. `art25_todas_classificadas`: every duty of art. 25 is an offence in
  art. 37; `art29_n2_n4_sem_coima`: art. 29 n.º 2 is not, while n.ºs 1, 3 and 5 are.
* `suspensao_max_18_meses`: the suspension of a revalidation by a reavaliação lasts at most 9 months, 18 with the
  extension for insolvency.
* `prazo_decisao_sem_teto`: art. 22 n.º 2 sets a minimum for the period to supply documents but no maximum,
  so the 20 days of n.º 4 may start arbitrarily late.

## Left out
Art. 4 n.º 4 and 5 (content of the portaria is a parameter), art. 6 n.º 5, 10 n.º 3 and 5, art. 22 n.º 1 (the
electronic system) and n.º 9 (issue of the title), art. 19 n.º 2 (collection of data by InCI), art. 20 n.º 1, 3
(what the reassessment looks at; InCI's power to ask for documents) and n.º 10 (the duties of art. 19 stay),
art. 32 n.º 4 (confirmation of declarations), art. 34 n.º 3 (signature), art. 10 decree n.º 2 (references
re-read), the list of portarias of art. 10 decree n.º 1, and art. 26 n.º 3 a) (joint liability of each member for the contract).
-/

namespace Law.Acts.DL_69_2011.P001
open Law
open Law.LGT.Deadlines (addYears addMonths)
open Law.Prazos (Cal cpaEnd ccEnd addC)

/-! ## The class table and the financial tests -/

/-- The class table fixed by the portaria of art. 4 n.º 5: the limit value of each class and the number of the highest
class. Parameters of every rule below. -/
structure Classes where
  limit : Nat → Int
  top : Nat

/-- Minimum own capital for class `c` for a test taken over `k` years added together (`k = 1`: one year;
`k = 3`: the sum of three years, to compare with three times the threshold). -/
def capMinK (cl : Classes) (c : Nat) (k : Nat) (cap : Int) : Prop :=
  if c = cl.top then 20 * k * cl.limit (c - 1) ≤ 100 * cap else 10 * k * cl.limit c ≤ 100 * cap

/-- Source: DL 69/2011 [anexo] art. 11 n.º 1 c) (vigor 1900-01-01). Own capital at least 10 % of the limit of the class, or
20 % of the limit of the previous class for the highest class; the same threshold is used by the other provisions that
refer to it. -/
def capMin (cl : Classes) (c : Nat) (cap : Int) : Prop := capMinK cl c 1 cap

/-- With a monotone, non-negative class table, the own-capital threshold never falls as the class rises, also at the
highest class: the 20 % rule never makes the highest class cheaper than a lower one. -/
theorem capMin_monotona (cl : Classes) (hm : ∀ i j, i ≤ j → cl.limit i ≤ cl.limit j)
    (h0 : 0 ≤ cl.limit 0) {c c' : Nat} (hc : c ≤ c') (hc' : c' ≤ cl.top) (cap : Int)
    (h : capMin cl c' cap) : capMin cl c cap := by
  by_cases hcc : c = c'
  · subst hcc; exact h
  · have hne : c ≠ cl.top := by omega
    have h1 := hm c c' hc
    have h2 := hm c (c' - 1) (by omega)
    have h3 := hm 0 c (by omega)
    unfold capMin capMinK at *
    by_cases e' : c' = cl.top
    · simp only [e', hne, if_true, if_false] at h ⊢
      subst e'
      omega
    · simp only [e', hne, if_false] at h ⊢
      omega

/-- If the limit of the highest class is at most twice that of the class before it, whoever meets the 20 % rule for the
highest class also meets 10 % of its own limit; if it is more than twice (and the previous limit is a multiple of 5 cents),
some capital meets the 20 % rule and not the 10 % one. -/
theorem capMin_topo (cl : Classes) :
    (cl.limit cl.top ≤ 2 * cl.limit (cl.top - 1) → ∀ cap, 20 * 1 * cl.limit (cl.top - 1) ≤ 100 * cap →
        10 * 1 * cl.limit cl.top ≤ 100 * cap) ∧
    (2 * cl.limit (cl.top - 1) < cl.limit cl.top → cl.limit (cl.top - 1) % 5 = 0 →
        ∃ cap, 20 * 1 * cl.limit (cl.top - 1) ≤ 100 * cap ∧ ¬ 10 * 1 * cl.limit cl.top ≤ 100 * cap) := by
  constructor
  · intro h cap h2; omega
  · intro h h5
    exact ⟨cl.limit (cl.top - 1) / 5, by omega, by omega⟩

/-- The year's figures used by the conditions of permanence: personnel costs, own capital, turnover in works,
general liquidity and financial autonomy (the last two as integers in the unit of the portaria). -/
structure Exercicio where
  custosPessoal : Int
  capitalProprio : Int
  volumeObra : Int
  liquidez : Int
  autonomia : Int

/-- The reference values of liquidity and autonomy fixed by the portaria of art. 10 n.º 5. -/
structure RefIndicadores where
  liquidezMin : Int
  autonomiaMin : Int

/-- Last year or three-year average: `p 1 x` for the last year `x`, `p 3 (x + y + z)` for the average of the last three. -/
def ultimoOuMedia (p : Nat → Int → Prop) (x y z : Int) : Prop := p 1 x ∨ p 3 (x + y + z)

/-! ## Art. 4 to 6-A: alvará, título de registo, EU providers -/

/-- Source: DL 69/2011 [anexo] art. 4 n.º 1 (vigor 1900-01-01). The activity may be exercised with an alvará, or under the
título de registo or the EU-provider regime that the same article ressalva. -/
def mayExercise (hasAlvara tituloRegistoApplies prestadorUEApplies : Prop) : Prop :=
  hasAlvara ∨ tituloRegistoApplies ∨ prestadorUEApplies

/-- Source: DL 69/2011 [anexo] art. 4 n.º 2 (vigor 1900-01-01). The alvará cannot be transferred, for any reason and any effect. -/
def alvaraTransferAllowed : Prop := False

/-- Source: DL 69/2011 [anexo] art. 4 n.º 3 (vigor 1900-01-01). May be classified: a person whose domicile or seat is in
a Member State of the EEA and, if a legal person, constituted under the law of one of them. -/
def mayBeClassified (isLegalPerson seatInEEA constitutedUnderEEALaw : Bool) : Prop :=
  seatInEEA = true ∧ (isLegalPerson = true → constitutedUnderEEALaw = true)

/-- Source: DL 69/2011 [anexo] art. 4 n.º 5 (vigor 1900-01-01). Last day for publishing the portaria of year `y`. -/
def portariaDeadline (y : Nat) : Date := ⟨y, 10, 31⟩

/-- Source: DL 69/2011 [anexo] art. 4 n.º 5 (vigor 1900-01-01). The portaria of year `y` applies from 1 February of the next year for 12 months. -/
def portariaApplies (y : Nat) (d : Date) : Prop := ⟨y + 1, 2, 1⟩ ≤ d ∧ d ≤ ⟨y + 2, 1, 31⟩

/-- Source: DL 69/2011 [anexo] art. 4 n.º 5 (vigor 1900-01-01). The portaria for year `y` was published in time. -/
def portariaOnTime (y : Nat) (published : Date) : Prop := published ≤ portariaDeadline y

theorem portariaApplies_iff (y : Nat) (d : Date) :
    portariaApplies y d ↔ (y + 1) * 10000 + 201 ≤ d.key ∧ d.key ≤ (y + 2) * 10000 + 131 := by
  simp only [portariaApplies, LE.le, Date.key]

/-- Two different annual tables never apply on the same day. -/
theorem portarias_disjuntas {y y' : Nat} (h : y ≠ y') (d : Date) :
    ¬ (portariaApplies y d ∧ portariaApplies y' d) := by
  rw [portariaApplies_iff, portariaApplies_iff]
  intro ⟨⟨a, b⟩, ⟨c, e⟩⟩
  omega

/-- Every date from year 2 onwards, with a valid month and day, falls in a table's period (no day is left without a
table). -/
theorem portarias_sem_lacuna (d : Date) (hy : 2 ≤ d.y) (hm1 : 1 ≤ d.m) (hm2 : d.m ≤ 12) (hd1 : 1 ≤ d.d)
    (hd2 : d.d ≤ 31) : ∃ y, portariaApplies y d := by
  by_cases h : 2 ≤ d.m
  · exact ⟨d.y - 1, by rw [portariaApplies_iff]; simp only [Date.key]; omega⟩
  · exact ⟨d.y - 2, by rw [portariaApplies_iff]; simp only [Date.key]; omega⟩

/-- Source: DL 69/2011 [anexo] art. 5 (vigor 1900-01-01). An alvará not revalidated has lapsed from 31 January of year `y`. -/
def alvaraLapsed (y : Nat) (revalidated : Bool) (today : Date) : Prop :=
  revalidated = false ∧ (⟨y, 1, 31⟩ : Date) ≤ today

/-- Source: DL 69/2011 [anexo] art. 5 (vigor 1900-01-01). The alvará is valid for at most one year. -/
def alvaraValidityOk (issued expiry : Date) : Prop := expiry ≤ addYears issued 1

/-- Source: DL 69/2011 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Work that a holder of a título de registo may do: of a
subcategory of the portaria, and of value not above 10 % of the limit of class 1. -/
def tituloRegistoWork (cl : Classes) (subcategoryInPortaria : Bool) (value : Int) : Prop :=
  subcategoryInPortaria = true ∧ 100 * value ≤ 10 * cl.limit 1

/-- Source: DL 69/2011 [anexo] art. 6 n.º 2 (vigor 1900-01-01). The título de registo cannot be transferred, for any reason and any effect. -/
def tituloTransferAllowed : Prop := False

/-- Source: DL 69/2011 [anexo] art. 6 n.º 3 (vigor 1900-01-01). May hold a título de registo: same EEA test as for the alvará. -/
def mayHoldTitulo (isLegalPerson seatInEEA constitutedUnderEEALaw : Bool) : Prop :=
  mayBeClassified isLegalPerson seatInEEA constitutedUnderEEALaw

/-- Source: DL 69/2011 [anexo] art. 6 n.º 4 (vigor 1900-01-01). The título de registo lasts five years from the grant
or from the previous revalidation (revalidated for equal periods). -/
def tituloValidUntil (grantedOrRevalidated : Date) : Date := addYears grantedOrRevalidated 5

/-- An EU provider's situation (art. 6-A). -/
structure PrestadorUE where
  establishedInOtherMemberState : Bool
  /-- "configurem o exercício efectivo de actividade" in Portugal -/
  effectiveActivityInPortugal : Bool
  staffAtLeastMinimum : Bool
  ownCapitalForClass : Bool
  workAccidentInsuranceValid : Bool
  registered : Bool

/-- Source: DL 69/2011 [anexo] art. 6-A n.º 1 (vigor 1900-01-01). Conditions for providing services without an alvará: legally
established elsewhere in the EU, no effective activity in Portugal, minimum technical staff, own capital and valid work-accident
insurance for the class and category of the work. -/
def PrestadorUE.conditions (p : PrestadorUE) : Prop :=
  p.establishedInOtherMemberState = true ∧ p.effectiveActivityInPortugal = false ∧ p.staffAtLeastMinimum = true ∧
  p.ownCapitalForClass = true ∧ p.workAccidentInsuranceValid = true

/-- Source: DL 69/2011 [anexo] art. 6-A n.º 5 (vigor 1900-01-01). The services may be provided only with the conditions met and
the registration made (providing without registration is forbidden). -/
def PrestadorUE.mayProvide (p : PrestadorUE) : Prop := p.conditions ∧ p.registered = true

/-- Source: DL 69/2011 [anexo] art. 6-A n.º 2 (vigor 1900-01-01). The file before each service: the declaration of the service and
either the copy of the title (when it is enough and required) or other documents proving the requirements. -/
def dossierComplete (declaration titleCopy titleSufficientAndRequired otherDocuments : Bool) : Prop :=
  declaration = true ∧ ((titleCopy = true ∧ titleSufficientAndRequired = true) ∨ otherDocuments = true)

/-- Source: DL 69/2011 [anexo] art. 6-A n.º 3, with art. 55 (vigor 1900-01-01). InCI verifies the
requirements within 20 days of the submission, not before it, and then issues the payment guide. -/
def verificationInTime (C : Cal) (submitted verified : Nat) : Prop :=
  submitted ≤ verified ∧ verified ≤ cpaEnd C false submitted 20

/-- Source: DL 69/2011 [anexo] art. 6-A n.º 4 (vigor 1900-01-01). The registration is made automatically as soon as the fee is paid. -/
def registrationMade (feePaid : Bool) : Prop := feePaid = true

/-- Source: DL 69/2011 [anexo] art. 6-A n.º 7 (vigor 1900-01-01). The provider is subject to the conditions of exercise while
providing services in Portugal, and afterwards only as to facts related to the service provided. -/
def subjectToConditions (providing : Bool) (factRelatedToService : Bool) : Prop :=
  providing = true ∨ factRelatedToService = true

/-! ## Art. 8: idoneidade -/

/-- The crimes of art. 8 n.º 2 a) to r) (there is no alínea k). -/
inductive Crime
  | ameacaCoaccaoSequestro      -- a)
  | burla                       -- b)
  | insolvenciaDolosaEOutras    -- c)
  | falsificacaoDocumento       -- d), only in the construction activity
  | incendiosEOutrasCondutas    -- e)
  | infraccaoRegrasConstrucao   -- f)
  | associacaoCriminosa         -- g)
  | trafico_influencia          -- h)
  | desobediencia               -- i), only in the construction activity
  | corrupcaoActiva             -- j)
  | traficoEstupefacientes      -- l)
  | fraudeSubsidio              -- m)
  | chequeSemProvisao           -- n)
  | concorrenciaDesleal         -- o), only in the construction activity
  | branqueamento               -- p)
  | crimesTributarios           -- q)
  | trabalhoDeMenor             -- r)
  deriving DecidableEq, Repr

/-- d), i) and o) count only when committed in the construction activity. -/
def Crime.needsConstructionContext : Crime → Bool
  | .falsificacaoDocumento | .desobediencia | .concorrenciaDesleal => true
  | _ => false

/-- A conviction of a natural person. -/
structure Conviction where
  crime : Crime
  /-- "decisão transitada em julgado" -/
  final : Bool
  /-- "pena de prisão" (as opposed to a fine or other penalty) -/
  prison : Bool
  suspended : Bool
  inConstructionActivity : Bool

/-- Source: DL 69/2011 [anexo] art. 8 n.º 2 (vigor 1900-01-01). A conviction that bars idoneidade: final, unsuspended prison
sentence for one of the listed crimes (d, i and o only when committed in the construction activity). -/
def Conviction.bars (c : Conviction) : Prop :=
  c.final = true ∧ c.prison = true ∧ c.suspended = false ∧
    (c.crime.needsConstructionContext = true → c.inConstructionActivity = true)

/-- Final decisions for wilful very serious offences under the diploma (art. 8 n.º 3 c) and n.º 4). -/
structure MOSCount where
  /-- decisions against the natural person himself -/
  individual : Nat
  /-- decisions against him as legal representative of a legal person -/
  asRepresentative : Nat
  /-- decisions against legal persons of which he was legal representative -/
  ofCompaniesRepresented : List Nat

/-- Source: DL 69/2011 [anexo] art. 8 n.º 4 (vigor 1900-01-01). For a natural person the decisions against him, as
representative, and against the legal persons he represented are added. -/
def MOSCount.total (m : MOSCount) : Nat := m.individual + m.asRepresentative + m.ofCompaniesRepresented.sum

/-- Source: DL 69/2011 [anexo] art. 8 n.º 5 (vigor 1900-01-01). The three decisions of n.º 3 c) count until two years after
the last decision was fully complied with; as long as it was not, they still count. -/
def decisionsStillCount (fullCompliance : Option Date) (today : Date) : Prop :=
  match fullCompliance with
  | none => True
  | some d => today ≤ addYears d 2

/-- The facts of a person tested by art. 8 n.º 3. -/
structure Standing where
  /-- "proibidos do exercício do comércio ou da actividade da construção" -/
  prohibitionInForce : Bool
  decisions : Nat
  lastDecisionFullyComplied : Option Date

/-- Source: DL 69/2011 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Not idóneo under n.º 3: under a prohibition of trade or of the
construction activity, or three final decisions for wilful very serious offences that still count. -/
def Standing.barred (s : Standing) (today : Date) : Prop :=
  s.prohibitionInForce = true ∨ (3 ≤ s.decisions ∧ decisionsStillCount s.lastDecisionFullyComplied today)

/-- A natural person, or a legal representative of a legal person. -/
structure Natural where
  convictions : List Conviction
  standing : Standing

/-- Source: DL 69/2011 [anexo] art. 8 n.º 6 a) (vigor 1900-01-01). A natural person (or representative) is idóneo unless a
conviction of n.º 2 or a situation of n.º 3 applies. -/
def Natural.idoneo (p : Natural) (today : Date) : Prop :=
  (∀ c ∈ p.convictions, ¬ c.bars) ∧ ¬ p.standing.barred today

/-- A legal representative who is not idóneo, with the day the company learned of it and the day he was replaced. -/
structure RepresentativeLoss where
  knownOn : Nat
  replacedOn : Option Nat

/-- Source: DL 69/2011 [anexo] art. 8 n.º 6 b), with art. 55 (vigor 1900-01-01). The company has
failed to replace the representative: 30 days from knowledge passed without the replacement by
`today`. -/
def RepresentativeLoss.unreplaced (C : Cal) (r : RepresentativeLoss) (today : Nat) : Prop :=
  addC C.biz r.knownOn 30 < today ∧ ¬ (∃ d, r.replacedOn = some d ∧ d ≤ today)

/-- A legal person: its own standing and the representatives who are not idóneos. -/
structure Legal where
  standing : Standing
  lostRepresentatives : List RepresentativeLoss

/-- Source: DL 69/2011 [anexo] art. 8 n.º 6 b), with art. 55 (vigor 1900-01-01). A legal person is
idónea unless n.º 3 applies to it or a representative who is not idóneo was not replaced within 30
days from the knowledge of the fact. -/
def Legal.idonea (C : Cal) (l : Legal) (today : Date) (todayDay : Nat) : Prop :=
  ¬ l.standing.barred today ∧ ∀ r ∈ l.lostRepresentatives, ¬ r.unreplaced C todayDay

/-- While a representative who has lost idoneidade is within his 30 days, the legal person is still idónea. -/
theorem graca_30_dias (C : Cal) (l : Legal) (r : RepresentativeLoss) (today : Date) (n : Nat)
    (hr : r ∈ l.lostRepresentatives) (hn : n ≤ addC C.biz r.knownOn 30)
    (hs : ¬ l.standing.barred today)
    (hother : ∀ r' ∈ l.lostRepresentatives, r' ≠ r → ¬ r'.unreplaced C n) :
    l.idonea C today n := by
  refine ⟨hs, fun r' hr' => ?_⟩
  by_cases h : r' = r
  · subst h; intro ⟨h1, _⟩; omega
  · exact hother r' hr' h

/-- With the last decision never fully complied with, the three decisions never stop counting. -/
theorem idoneidade_N3c_sem_fim (today : Date) : decisionsStillCount none today := trivial

/-! ## Art. 10: economic and financial capacity -/

/-- What the company proves: own capital, turnover in works, financial balance. -/
structure Capacity where
  capital : Bool
  turnoverInWorks : Bool
  financialBalance : Bool

/-- Source: DL 69/2011 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Only a company able to prove capital, turnover in works and
financial balance may be classified above class 1. -/
def mayBeClassifiedAbove1 (class_ : Nat) (p : Capacity) : Prop :=
  class_ ≤ 1 ∨ (p.capital = true ∧ p.turnoverInWorks = true ∧ p.financialBalance = true)

/-- Source: DL 69/2011 [anexo] art. 10 n.º 4 (vigor 1900-01-01). InCI may demand an external audit, in duly grounded
cases, of companies qualified for the three highest classes. -/
def mayDemandAudit (cl : Classes) (grounded : Bool) (highestHeld : Nat) : Prop :=
  grounded = true ∧ cl.top ≤ highestHeld + 2 ∧ highestHeld ≤ cl.top

/-! ## Art. 11: entry -/

/-- The highest of the classes requested. -/
def maxClass (l : List Nat) : Nat := l.foldl max 0

/-- Source: DL 69/2011 [anexo] art. 11 (vigor 1900-01-01). Entry: idoneidade, technical capacity adequate to the work (input),
and own capital by n.º 1 c); for class 1 only non-negative own capital (n.º 2). -/
def entry (cl : Classes) (requested : List Nat) (idoneo adequateTechnicalCapacity : Prop) (capital : Int) : Prop :=
  idoneo ∧ adequateTechnicalCapacity ∧
    (if maxClass requested ≤ 1 then 0 ≤ capital else capMin cl (maxClass requested) capital)

/-! ## Art. 18: conditions of permanence -/

/-- The phase of the company after entry: ordinary, or at its first or second revalidation after entry. -/
inductive Fase
  | normal
  | primeiraRevalidacao
  | segundaRevalidacao
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo] art. 18 n.º 8 (vigor 1900-01-01). The relief of the first two revalidations applies only to a
company that did not benefit in the five years before the request, in particular not to one that already held an alvará or
came from a split or merger of one that did. -/
def faseEfectiva (fase : Fase) (benefitedInFiveYears priorHolder fromSplitOrMergerOfHolder : Bool) : Fase :=
  if benefitedInFiveYears || priorHolder || fromSplitOrMergerOfHolder then Fase.normal else fase

/-- A company that already benefited never gets the relief again. -/
theorem faseEfectiva_beneficiou (fase : Fase) (a b : Bool) : faseEfectiva fase true a b = Fase.normal := by
  simp [faseEfectiva]

/-- Source: DL 69/2011 [anexo] art. 18 n.º 7 and n.º 9 (vigor 1900-01-01). The class against which conditions b) and d) are
tested: after a raise of the highest class (`previous`), during its first two revalidations, the previous highest class; not
when the raise followed a cancellation or reduction in the same economic year. -/
def classForBD (current : Nat) (previous : Option Nat) (fase : Fase) (sameYearCancellation : Bool) : Nat :=
  match previous with
  | none => current
  | some p => if fase ≠ Fase.normal ∧ sameYearCancellation = false then p else current

/-- Source: DL 69/2011 [anexo] art. 18 n.º 1 b) (vigor 1900-01-01). Personnel costs of the last year at least 7 % of the limit of the
class before the highest one held (`k`: years added). -/
def condB (cl : Classes) (m k : Nat) (v : Int) : Prop := 7 * k * cl.limit (m - 1) ≤ 100 * v

/-- Source: DL 69/2011 [anexo] art. 18 n.º 1 c) (vigor 1900-01-01). Own capital at least 10 % of the limit of the highest class held,
or 20 % of the previous class's limit for the highest class of the portaria. -/
def condC (cl : Classes) (m k : Nat) (v : Int) : Prop := capMinK cl m k v

/-- Source: DL 69/2011 [anexo] art. 18 n.º 1 d) (vigor 1900-01-01). Turnover in works at least 50 % of the limit of the class before
the highest one held. -/
def condD (cl : Classes) (m k : Nat) (v : Int) : Prop := 50 * k * cl.limit (m - 1) ≤ 100 * v

/-- Source: DL 69/2011 [anexo] art. 18 n.º 1 e) (vigor 1900-01-01). Liquidity and autonomy at least the values of the portaria;
`k` years added (the thresholds are multiplied by `k`). -/
def condE (r : RefIndicadores) (k : Nat) (liq aut : Int) : Prop := k * r.liquidezMin ≤ liq ∧ k * r.autonomiaMin ≤ aut

/-- Source: DL 69/2011 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Condition e) is also accepted when both indicators are met by the
average of the three last years. -/
def eAccepted (r : RefIndicadores) (x y z : Exercicio) : Prop :=
  condE r 1 x.liquidez x.autonomia ∨ condE r 3 (x.liquidez + y.liquidez + z.liquidez) (x.autonomia + y.autonomia + z.autonomia)

/-- Source: DL 69/2011 [anexo] art. 18 n.º 3 and n.º 4 (vigor 1900-01-01). The test for a holder of class 1 only: non-null
personnel costs, non-negative own capital and turnover in works at least 10 % of the limit of class 1, each by the last year or
by the three-year average. -/
def testClass1 (cl : Classes) (x y z : Exercicio) : Prop :=
  ultimoOuMedia (fun _ v => v ≠ 0) x.custosPessoal y.custosPessoal z.custosPessoal ∧
  ultimoOuMedia (fun _ v => 0 ≤ v) x.capitalProprio y.capitalProprio z.capitalProprio ∧
  ultimoOuMedia (fun k v => 10 * k * cl.limit 1 ≤ 100 * v) x.volumeObra y.volumeObra z.volumeObra

/-- Source: DL 69/2011 [anexo] art. 18 n.º 6 (vigor 1900-01-01). The test at the second revalidation: non-null personnel costs and
non-negative own capital, by the last year or the three-year average. -/
def testSecond (x y z : Exercicio) : Prop :=
  ultimoOuMedia (fun _ v => v ≠ 0) x.custosPessoal y.custosPessoal z.custosPessoal ∧
  ultimoOuMedia (fun _ v => 0 ≤ v) x.capitalProprio y.capitalProprio z.capitalProprio

/-- Source: DL 69/2011 [anexo] art. 18 n.º 1 (vigor 1900-01-01). The conditions of permanence of an alvará holder: idoneidade
and technical staff (always); then b) to e) by the last year or the three-year average (n.º 2), replaced by n.º 3 for class 1
only, and relieved by n.º 5 (first revalidation after entry) and n.º 6 (second). `mBD` is the class for b) and d)
(`classForBD`), `m` the highest class held. -/
def permanence (cl : Classes) (r : RefIndicadores) (m mBD : Nat) (fase : Fase) (x y z : Exercicio)
    (idoneo technicalStaff : Prop) : Prop :=
  idoneo ∧ technicalStaff ∧
    match fase with
    | Fase.primeiraRevalidacao => True
    | Fase.segundaRevalidacao => testSecond x y z
    | Fase.normal =>
      if m ≤ 1 then testClass1 cl x y z
      else
        ultimoOuMedia (condB cl mBD) x.custosPessoal y.custosPessoal z.custosPessoal ∧
        ultimoOuMedia (condC cl m) x.capitalProprio y.capitalProprio z.capitalProprio ∧
        ultimoOuMedia (condD cl mBD) x.volumeObra y.volumeObra z.volumeObra ∧
        eAccepted r x y z

/-- The first revalidation after entry asks for nothing beyond idoneidade and technical staff. -/
theorem primeira_so_idoneidade_e_quadro (cl : Classes) (r : RefIndicadores) (m mBD : Nat) (x y z : Exercicio)
    (idoneo staff : Prop) : permanence cl r m mBD Fase.primeiraRevalidacao x y z idoneo staff ↔ idoneo ∧ staff := by
  simp [permanence]

/-- The second revalidation is not harder than the ordinary test for a company above class 1, whenever the limit of the
class before the highest one is positive and the limit of the highest class is not negative. -/
theorem segunda_mais_leve (cl : Classes) (r : RefIndicadores) (m : Nat) (hm : 2 ≤ m) (x y z : Exercicio)
    (idoneo staff : Prop) (hL : 0 < cl.limit (m - 1)) (hL' : 0 ≤ cl.limit m)
    (h : permanence cl r m m Fase.normal x y z idoneo staff) :
    permanence cl r m m Fase.segundaRevalidacao x y z idoneo staff := by
  unfold permanence at *
  obtain ⟨hi, hs, hb⟩ := h
  refine ⟨hi, hs, ?_⟩
  simp only [show ¬ m ≤ 1 by omega, if_false] at hb
  obtain ⟨b, c, _, _⟩ := hb
  simp only [testSecond, ultimoOuMedia, condB, condC, capMinK] at *
  constructor
  · rcases b with b | b
    · left; omega
    · right; omega
  · by_cases e : m = cl.top
    · simp only [if_pos e] at c
      rcases c with c | c
      · left; omega
      · right; omega
    · simp only [if_neg e] at c
      rcases c with c | c
      · left; omega
      · right; omega

/-! ## Art. 14 and 15: raising a class, new subcategories -/

/-- What is asked for a class above the highest one the company holds: technical capacity by the minimum staff, own capital
(`capMin`) and the permanence condition e) (accepted by the last year or the average, or exempt). -/
def aboveHighestHeld (cl : Classes) (target : Nat) (capital : Int) (staffAtLeastMinimum : Prop)
    (eAccepted eExempt : Prop) : Prop :=
  staffAtLeastMinimum ∧ capMin cl target capital ∧ (eExempt ∨ eAccepted)

/-- Source: DL 69/2011 [anexo] art. 14 n.º 1 and n.º 4 (vigor 1900-01-01). Raising a class: idoneidade and the minimum technical
staff; when the class asked is above the highest one held in the subcategories where the company is classified, also own
capital and the condition e) of permanence (by last year or average, or exempt). -/
def classRaise (cl : Classes) (target highestHeld : Nat) (idoneo : Prop) (capital : Int)
    (staffAtLeastMinimum eAccepted eExempt : Prop) : Prop :=
  idoneo ∧ staffAtLeastMinimum ∧
    (highestHeld < target → aboveHighestHeld cl target capital staffAtLeastMinimum eAccepted eExempt)

/-- Source: DL 69/2011 [anexo] art. 15 n.º 1 and n.º 2 (vigor 1900-01-01). Entering new subcategories: idoneidade and adequate
technical staff; when the class asked is above the highest one held, also the technical capacity of the minimum staff, own
capital and the condition e) of permanence. -/
def newSubcategory (cl : Classes) (target highestHeld : Nat) (idoneo : Prop) (capital : Int)
    (staffAdequate staffAtLeastMinimum eAccepted eExempt : Prop) : Prop :=
  idoneo ∧ staffAdequate ∧
    (highestHeld < target → aboveHighestHeld cl target capital staffAtLeastMinimum eAccepted eExempt)

/-! ## Art. 17: technicians -/

/-- A technician on the staff of a company registered with InCI. -/
structure Tecnico where
  alsoOnStaffOfAnotherRegisteredCompany : Bool
  technicalRoleInLicensingBodyOrPublicOwner : Bool
  authorizedUnderIncompatibilityRules : Bool

/-- Source: DL 69/2011 [anexo] art. 17 n.º 1 (vigor 1900-01-01). A technician may not be on the staff of another registered
company, nor perform technical functions in licensing bodies or public owners unless authorized. -/
def Tecnico.compatible (t : Tecnico) : Prop :=
  t.alsoOnStaffOfAnotherRegisteredCompany = false ∧
    (t.technicalRoleInLicensingBodyOrPublicOwner = true → t.authorizedUnderIncompatibilityRules = true)

/-- Source: DL 69/2011 [anexo] art. 17 n.º 2, with art. 55 (vigor 1900-01-01). A cessation of
functions or a new incompatibility is communicated to InCI within 15 days, by the company or by the
technician, with proof to InCI that the other was told.

«no prazo de 15 dias contados da sua verificação»: the occurrence fixes the end of the period. A
notice of the same cessation given ahead also complies (see the header). -/
def communicationOk17 (C : Cal) (occurrence submitted : Nat) (provedOtherWasTold : Bool) : Prop :=
  submitted ≤ cpaEnd C false occurrence 15 ∧ provedOtherWasTold = true

/-- Source: DL 69/2011 [anexo] art. 17 n.º 3, with art. 55 (vigor 1900-01-01). A company left with
too few technicians must regularize within 22 days of the occurrence: it is in breach when still
short after that day. -/
def staffRegularizationBreached (C : Cal) (occurrence today : Nat) (stillShort : Bool) : Prop :=
  stillShort = true ∧ addC C.biz occurrence 22 < today

/-! ## Art. 25: duties towards InCI -/

/-- The duties of art. 25 n.º 1 a) to f), n.º 2 a), b) and n.º 3. -/
inductive Duty25
  | n1a | n1b | n1c | n1d | n1e | n1f | n2a | n2b | n3
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo] art. 25 (vigor 1900-01-01). The period in days of each duty: 22 for n.º 1 and n.º 2; none for the
access of n.º 3. -/
def Duty25.period : Duty25 → Option Nat
  | .n3 => none
  | _ => some 22

/-- Source: DL 69/2011 [anexo] art. 25 n.º 1 d), n.º 2 a) and b) (vigor 1900-01-01). Before the
trigger there is nothing to send: the insolvency is not known, the decision was not given or the
information was not asked for. -/
def Duty25.presupposesTrigger : Duty25 → Bool
  | .n1d | .n2a | .n2b => true
  | _ => false

/-- Source: DL 69/2011 [anexo] art. 25 n.º 1 and n.º 2, with art. 55 (vigor 1900-01-01). The
communication is in time when made within 22 days of the trigger (the event; the knowledge for n.º 1
d); the request for n.º 2 b)).

«comunicar ao InCI, I. P., no prazo de 22 dias»: for the changes of n.º 1 a) to c), e) and f), a
notice given ahead also complies (see the header). -/
def communicationInTime25 (C : Cal) (d : Duty25) (trigger submitted : Nat) : Prop :=
  match d.period with
  | some p => (d.presupposesTrigger = true → trigger ≤ submitted) ∧
      submitted ≤ cpaEnd C false trigger p
  | none => True

/-- Art. 17 against art. 25 (not a finding: the regime was revoked by Lei 41/2015): after the end of
the 15 days and up to the end of the 22 days counted from the cessation of a technician, a
communication is in time for art. 25 n.º 1 a) and late for art. 17 n.º 2. -/
theorem prazo_17_vs_25 (C : Cal) (occ sub : Nat) (h1 : cpaEnd C false occ 15 < sub)
    (h2 : sub ≤ cpaEnd C false occ 22) :
    communicationInTime25 C Duty25.n1a occ sub ∧ ¬ communicationOk17 C occ sub true := by
  refine ⟨?_, ?_⟩
  · exact ⟨nofun, h2⟩
  · simp only [communicationOk17]; omega

/-! ## Art. 37: contra-ordenações -/

/-- The seriousness of an offence of art. 37. -/
inductive Gravidade
  | muitoGrave | grave | simples
  deriving DecidableEq, Repr

/-- The provisions whose breach art. 37 makes an offence (n.º 2 to n.º 4); the Código dos Contratos Públicos ones are `ccp_*`. -/
inductive Provisao
  | a4n1 | a4n2 | a6n1 | a6n2 | a6An5 | a12n1 | a27n1 | ccp456
  | a24n2f | a24n2g | a25n1a | a25n1d | a25n1e | a25n2b | a25n3 | a27n4 | a29n1
  | ccp457 | ccp383n2 | ccp384n1 | ccp385n2e386 | ccp405n1b
  | a24n3 | a24n4 | a25n1b | a25n1c | a25n1f | a25n2a | a27n3 | a29n3 | a29n5 | ccp384n4 | ccp385n3e4
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo] art. 37 n.º 2, n.º 3 and n.º 4 (vigor 1900-01-01). The seriousness of the breach of each provision
listed. -/
def Provisao.gravidade : Provisao → Gravidade
  | .a4n1 | .a4n2 | .a6n1 | .a6n2 | .a6An5 | .a12n1 | .a27n1 | .ccp456 => .muitoGrave
  | .a24n2f | .a24n2g | .a25n1a | .a25n1d | .a25n1e | .a25n2b | .a25n3 | .a27n4 | .a29n1
  | .ccp457 | .ccp383n2 | .ccp384n1 | .ccp385n2e386 | .ccp405n1b => .grave
  | .a24n3 | .a24n4 | .a25n1b | .a25n1c | .a25n1f | .a25n2a | .a27n3 | .a29n3 | .a29n5
  | .ccp384n4 | .ccp385n3e4 => .simples

/-- The provision of art. 37 breached by a duty of art. 25. -/
def Duty25.provision : Duty25 → Provisao
  | .n1a => .a25n1a | .n1b => .a25n1b | .n1c => .a25n1c | .n1d => .a25n1d | .n1e => .a25n1e | .n1f => .a25n1f
  | .n2a => .a25n2a | .n2b => .a25n2b | .n3 => .a25n3

/-- The provisions of art. 29 that impose duties (n.º 1 to n.º 5). -/
inductive Provisao29
  | n1 | n2 | n3 | n4 | n5
  deriving DecidableEq, Repr

/-- The offence of art. 37 that punishes a breach of the provision of art. 29, if any. -/
def Provisao29.offence : Provisao29 → Option Provisao
  | .n1 => some .a29n1 | .n3 => some .a29n3 | .n5 => some .a29n5
  | .n2 | .n4 => none

/-- Every duty of art. 25 is an offence in art. 37. -/
theorem art25_todas_classificadas : ∀ d : Duty25, ∃ p, d.provision = p := fun _ => ⟨_, rfl⟩

/-- Art. 29 n.º 2 (the duty of the company that receives the work) and n.º 4 (nullity) are not offences; n.º 1, 3 and 5 are. -/
theorem art29_n2_n4_sem_coima :
    Provisao29.offence .n2 = none ∧ Provisao29.offence .n4 = none ∧
    Provisao29.offence .n1 ≠ none ∧ Provisao29.offence .n3 ≠ none ∧ Provisao29.offence .n5 ≠ none := by decide

/-- A coima frame, in cents. -/
structure Frame where
  lo : Int
  hi : Int
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo] art. 37 n.º 1 (vigor 1900-01-01). The frame by seriousness and by kind of person: very serious
7 500 to 44 800 euros (natural person: from 2 000, and the maximum cut to `maxGeneralRegime`, the maximum of the general regime
for a natural person, when 44 800 is above it); serious 1 000 to 3 000 (natural), 5 000 to 30 000 (legal); simple 500 to
1 500 (natural), 3 000 to 20 000 (legal). -/
def frame (g : Gravidade) (isLegalPerson : Bool) (maxGeneralRegime : Int) : Frame :=
  match g, isLegalPerson with
  | .muitoGrave, true => ⟨750000, 4480000⟩
  | .muitoGrave, false => ⟨200000, min 4480000 maxGeneralRegime⟩
  | .grave, false => ⟨100000, 300000⟩
  | .grave, true => ⟨500000, 3000000⟩
  | .simples, false => ⟨50000, 150000⟩
  | .simples, true => ⟨300000, 2000000⟩

/-- Source: DL 69/2011 [anexo] art. 37 n.º 5 (vigor 1900-01-01). Attempt and negligence are punishable and halve the minimum and
the maximum (once, also when both are present). -/
def effectiveFrame (g : Gravidade) (isLegalPerson attemptOrNegligence : Bool) (maxGeneralRegime : Int) : Frame :=
  let f := frame g isLegalPerson maxGeneralRegime
  if attemptOrNegligence then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- A frame is well formed (minimum not above maximum) for every seriousness and kind of person as long as the general-regime
maximum for natural persons is at least 2 000 euros; below that, the frame of a very serious offence by a natural person has
minimum above maximum. -/
theorem frame_bem_formado (g : Gravidade) (b : Bool) (M : Int) :
    (frame g b M).lo ≤ (frame g b M).hi ↔ (g = .muitoGrave ∧ b = false → 200000 ≤ M) := by
  cases g <;> cases b <;> simp [frame] <;> omega

/-- The minimum rises with seriousness for each kind of person (while the frames overlap). -/
theorem minimos_crescem (b : Bool) (M : Int) :
    (frame .simples b M).lo ≤ (frame .grave b M).lo ∧ (frame .grave b M).lo ≤ (frame .muitoGrave b M).lo := by
  cases b <;> simp [frame]

/-! ## Art. 38: accessory sanctions -/

/-- The accessory sanctions of art. 38 n.º 1 a) to d). -/
inductive Sancao
  | interdicao | suspensao | privacaoFeiras | privacaoConcursos
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo] art. 38 n.º 1 (vigor 1900-01-01). Any of the four may be applied when the gravity of the offence
justifies it (a judgment; input), under the general regime of the contra-ordenações. -/
def sancaoApplicable (_ : Sancao) (gravityJustifies : Bool) : Prop := gravityJustifies = true

/-- Source: DL 69/2011 [anexo] art. 38 n.º 2, with art. 55 (vigor 1900-01-01). On suspension or
interdiction the company communicates to InCI, within 10 days of the decision becoming final, the
works then in progress, which an earlier list does not show. -/
def worksCommunicationInTime (C : Cal) (s : Sancao) (finalDecision submitted : Nat) : Prop :=
  (s = .interdicao ∨ s = .suspensao) →
    finalDecision ≤ submitted ∧ submitted ≤ cpaEnd C false finalDecision 10

/-- Source: DL 69/2011 [anexo] art. 38 n.º 3 (vigor 1900-01-01). Each sanction lasts at most two years from the final convicting
decision. -/
def sanctionDurationOk (finalDecision end_ : Date) : Prop := end_ ≤ addYears finalDecision 2

/-- Source: DL 69/2011 [anexo] art. 38 n.º 4 (vigor 1900-01-01). To restart after suspension or interdiction the company must meet
the conditions of entry. -/
def mayRestart (entryConditionsMet : Prop) : Prop := entryConditionsMet

/-! ## Art. 19: revalidation; art. 20: reassessment -/

/-- When the company filed the balance sheet and the profit-and-loss account. -/
inductive Filing
  | inTime
  | lateByDec31
  | notByDec31
  deriving DecidableEq, Repr

/-- The two readings of art. 19 n.º 8: the special one lets a late filing until 31 December through with the aggravated fee of
n.º 4; the literal one treats any late filing as failing n.º 2. -/
inductive Leitura
  | especial
  | literal
  deriving DecidableEq, Repr

/-- The facts of an annual revalidation. -/
structure Revalidation where
  /-- the company told InCI that it will not renew or will cease its activity (art. 25 n.º 1 e)) -/
  notRenewOrCease : Bool
  /-- the conditions of permanence hold (`permanence`) -/
  conditionsMet : Prop
  feePaid : Bool
  finesPaid : Bool
  otherFeesPaid : Bool
  filing : Filing
  aggravatedFeePaid : Bool
  seatInOtherMemberState : Bool
  /-- the copies with translation delivered within 30 days of the request -/
  foreignDocumentsInTime : Bool

/-- Source: DL 69/2011 [anexo] art. 19 n.º 2, n.º 4, n.º 5 and n.º 8 (vigor 1900-01-01). The filing duties are met: in time, or
late until 31 December with the aggravated fee (special reading only); a company with its seat in another Member State also
delivered its documents in time after InCI's request. -/
def Revalidation.dutiesMet (l : Leitura) (r : Revalidation) : Prop :=
  (r.filing = Filing.inTime ∨ (l = Leitura.especial ∧ r.filing = Filing.lateByDec31 ∧ r.aggravatedFeePaid = true)) ∧
  (r.seatInOtherMemberState = true → r.foreignDocumentsInTime = true)

/-- Source: DL 69/2011 [anexo] art. 19 n.º 1 (vigor 1900-01-01). The alvará is revalidated ex officio unless the company said it will
not renew or will cease, when the conditions of permanence hold and the fee, the fines made final and other fees owed to InCI
are paid (with the duties of n.º 2, n.º 4, n.º 5 and n.º 8 met). -/
def Revalidation.revalidated (l : Leitura) (r : Revalidation) : Prop :=
  r.notRenewOrCease = false ∧ r.dutiesMet l ∧ r.conditionsMet ∧ r.feePaid = true ∧ r.finesPaid = true ∧ r.otherFeesPaid = true

/-- Under the literal reading of n.º 8, no company that filed late is ever revalidated, so n.º 4 achieves nothing. -/
theorem n4_vazio_na_leitura_literal (r : Revalidation) (h : r.filing = Filing.lateByDec31) :
    ¬ r.revalidated Leitura.literal := by
  intro ⟨_, ⟨h1, _⟩, _⟩
  rcases h1 with h1 | ⟨h1, _⟩
  · rw [h] at h1; cases h1
  · cases h1

/-- Under the special reading a late filer with the aggravated fee can be revalidated. -/
theorem n4_efeito_na_leitura_especial (r : Revalidation) (h : r.filing = Filing.lateByDec31) (ha : r.aggravatedFeePaid = true)
    (hs : r.seatInOtherMemberState = false) (hn : r.notRenewOrCease = false) (hc : r.conditionsMet)
    (h1 : r.feePaid = true) (h2 : r.finesPaid = true) (h3 : r.otherFeesPaid = true) :
    r.revalidated Leitura.especial :=
  ⟨hn, ⟨Or.inr ⟨rfl, h, ha⟩, fun e => by rw [hs] at e; cases e⟩, hc, h1, h2, h3⟩

/-- Source: DL 69/2011 [anexo] art. 19 n.º 5, with art. 55 (vigor 1900-01-01). A company with its
seat in another Member State delivers the documents within 30 days of InCI's request.

«no prazo de 30 dias após solicitação do InCI, I. P.» has two readings. Here the delivery comes
after the request, to the letter. In the other, the request only fixes the end, and documents
already delivered comply with the duty. -/
def foreignDocumentsOk (C : Cal) (requested delivered : Nat) : Prop :=
  requested ≤ delivered ∧ delivered ≤ cpaEnd C false requested 30

/-- What happens to a habilitação in a revalidation or reassessment. -/
inductive Resultado
  | mantida
  | reclassificada (nova : Nat)
  | cancelada
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo] art. 19 n.º 6 (vigor 1900-01-01). A habilitação for which the company does not show the conditions
of its class is reclassified to the class shown, or cancelled when none is shown (`demonstrated = 0`). -/
def resultadoHabilitacao (held demonstrated : Nat) : Resultado :=
  if held ≤ demonstrated then .mantida else if demonstrated = 0 then .cancelada else .reclassificada demonstrated

/-- Source: DL 69/2011 [anexo] art. 19 n.º 7 (vigor 1900-01-01). When condition e) of permanence is not met, all the habilitações
may be reclassified to class 1. -/
def mayReclassifyAllToClass1 (eMet : Prop) : Prop := ¬ eMet

/-- Source: DL 69/2011 [anexo] art. 19 n.º 10 (vigor 1900-01-01). With no revalidation of the alvará all its habilitações lapse. -/
def habilitacoesLapse (revalidated : Prop) : Prop := ¬ revalidated

/-- Source: DL 69/2011 [anexo] art. 19 n.º 11 and n.º 12, and art. 20 n.º 6 and n.º 7 (vigor 1900-01-01). Finishing a work in progress,
given the result for the habilitação the work needs: allowed after a reclassification only with the owner's agreement; not after
a cancellation (a work that fits a subcategory not cancelled has the result of that subcategory). -/
def mayFinishWork (r : Resultado) (ownerAgrees : Bool) : Prop :=
  match r with
  | .mantida => True
  | .reclassificada _ => ownerAgrees = true
  | .cancelada => False

/-- Source: DL 69/2011 [anexo] art. 19 n.º 11 and n.º 12, and art. 20 n.º 6 and n.º 7 (vigor 1900-01-01). After a reclassification the owner
may instead terminate the contract for the company's culpable impossibility; after a cancellation the contracts of the works in
progress are terminated at once for that reason. -/
def contractTerminationFor (r : Resultado) : Option Bool :=
  match r with
  | .mantida => none
  | .reclassificada _ => some false  -- at the owner's option
  | .cancelada => some true          -- immediate

/-- Source: DL 69/2011 [anexo] art. 20 n.º 2 (vigor 1900-01-01). A company may be reassessed when it ceases to be idónea, when its
own capital was negative in any year, after an inspection, in an insolvency proceeding, or whenever another circumstance or InCI
so advises. -/
def mayBeReassessed (notIdoneo negativeCapitalInAnyYear afterInspection insolvencyProceeding otherCircumstanceOrInCIDecides : Bool) : Prop :=
  notIdoneo = true ∨ negativeCapitalInAnyYear = true ∨ afterInspection = true ∨ insolvencyProceeding = true ∨
    otherCircumstanceOrInCIDecides = true

/-- Source: DL 69/2011 [anexo] art. 20 n.º 5 (vigor 1900-01-01). A habilitação reclassified or cancelled cannot be asked for again
before six months have passed from the notification of the final decision. -/
def mayAskAgain (notified today : Date) : Prop := addMonths notified 6 < today

/-- Source: DL 69/2011 [anexo] art. 20 n.º 9 a) (vigor 1900-01-01). A reclassification procedure pending or later requested is suspended,
unless it asks exclusively for the cancellation of habilitações or a lower class, or InCI decides otherwise with reasons. -/
def reclassificationSuspended (exclusivelyCancellationOrReduction reasonedDecisionOtherwise : Bool) : Prop :=
  exclusivelyCancellationOrReduction = false ∧ reasonedDecisionOtherwise = false

/-- Source: DL 69/2011 [anexo] art. 20 n.º 9 b) and n.º 11 (vigor 1900-01-01). Months of suspension of the revalidation: nine from the
notification of the reassessment, and up to nine more when the company is insolvent and the board of InCI so decides with reasons,
after the company proved idoneidade and adequate technical capacity. -/
def suspensionMonths (insolvent boardDecidesWithReasons provedIdoneityAndTechnicalCapacity : Bool) (extensionRequested : Nat) : Nat :=
  if insolvent && boardDecidesWithReasons && provedIdoneityAndTechnicalCapacity then 9 + min extensionRequested 9 else 9

/-- The suspension of the revalidation by a reassessment never lasts more than 18 months and lasts 9 unless the extension
applies. -/
theorem suspensao_max_18_meses (a b c : Bool) (n : Nat) :
    suspensionMonths a b c n ≤ 18 ∧ (a = false → suspensionMonths a b c n = 9) := by
  cases a <;> cases b <;> cases c <;> simp [suspensionMonths] <;> omega

/-- Source: DL 69/2011 [anexo] art. 20 n.º 9 b) and n.º 12 (vigor 1900-01-01). While the suspension lasts (from the notification of
the reassessment), the alvará held on that date stays in force. -/
def alvaraInForceDuringSuspension (notified today : Date) (months : Nat) : Prop :=
  notified ≤ today ∧ today ≤ addMonths notified months

/-! ## Art. 22: procedure -/

/-- A request to InCI and what happens to it. Days are day numbers. -/
structure Request where
  submitted : Nat
  /-- omissions, deficiencies or missing documents that cannot be supplied ex officio, or no proof of payment of fines -/
  deficient : Bool
  /-- day on which InCI notified the applicant to correct -/
  notifiedToCorrect : Nat
  /-- the period InCI gave the applicant, in days counted under art. 55 -/
  periodGiven : Nat
  /-- day the corrections arrived, if they did -/
  correctionsReceived : Option Nat

/-- Source: DL 69/2011 [anexo] art. 22 n.º 2 and n.º 3, with art. 55 (vigor 1900-01-01). InCI
notifies the applicant to correct within 10 days of the submission, with at least 15 days to do
it. -/
def correctionNoticeOk (C : Cal) (q : Request) : Prop :=
  q.submitted ≤ q.notifiedToCorrect ∧ q.notifiedToCorrect ≤ cpaEnd C false q.submitted 10 ∧
    15 ≤ q.periodGiven

/-- Source: DL 69/2011 [anexo] art. 22 n.º 4, with art. 55 (vigor 1900-01-01). InCI has 20 days to
decide, counted from the receipt of the request or, when it was deficient, of the elements asked,
or, if they did not arrive, from the end of the period given. -/
def decisionStart (C : Cal) (q : Request) : Nat :=
  if q.deficient then
    match q.correctionsReceived with
    | some d => d
    | none => cpaEnd C false q.notifiedToCorrect q.periodGiven
  else q.submitted

/-- Source: DL 69/2011 [anexo] art. 22 n.º 4, with art. 55 (vigor 1900-01-01). Last day of the 20
days to decide. -/
def decisionDeadline (C : Cal) (q : Request) : Nat := cpaEnd C false (decisionStart C q) 20

/-- Source: DL 69/2011 [anexo] art. 22 n.º 5, with art. 55 (vigor 1900-01-01). The decision is
notified within five days. -/
def notificationInTime (C : Cal) (decided notified : Nat) : Prop :=
  decided ≤ notified ∧ notified ≤ cpaEnd C false decided 5

/-- Source: DL 69/2011 [anexo] art. 22 n.º 6, with art. 55 (vigor 1900-01-01). With no decision by
the end of the 20 days, the request is tacitly granted (the grant is effective only by n.º 8). -/
def tacitlyGranted (C : Cal) (q : Request) (decision : Option Nat) (today : Nat) : Prop :=
  decisionDeadline C q < today ∧ ¬ (∃ d, decision = some d ∧ d ≤ decisionDeadline C q)

/-- There is no tacit grant in the first 26 days after the start of the 20: they are working days
and cross at least three weekends. -/
theorem sem_deferimento_tacito_26_dias (C : Cal) (q : Request) (decision : Option Nat) (today : Nat)
    (h : today ≤ decisionStart C q + 26) : ¬ tacitlyGranted C q decision today := by
  have := Law.Prazos.cpa_weekend_floor C (decisionStart C q) 20 (by decide)
  intro ⟨h1, _⟩
  simp only [decisionDeadline] at h1
  omega

/-- Source: DL 69/2011 [anexo] art. 22 n.º 7, with art. 55 (vigor 1900-01-01). InCI issues the
payment guide within 10 days of the decision or of the tacit grant. -/
def guideInTime (C : Cal) (grantDay issued : Nat) : Prop :=
  grantDay ≤ issued ∧ issued ≤ cpaEnd C false grantDay 10

/-- Source: DL 69/2011 [anexo] art. 22 n.º 8 (vigor 1900-01-01). The grant is effective only if the fee was paid in the period and
the fines of n.º 3 were paid. -/
def grantEffective (feePaidInPeriod finesPaid : Bool) : Prop := feePaidInPeriod = true ∧ finesPaid = true

/-- Source: DL 69/2011 [anexo] art. 22 n.º 2 (vigor 1900-01-01). A deficient request not corrected within the period given is
refused, or granted in part when only part is in order (`partInOrder`). -/
def failureToCorrect (q : Request) (partInOrder : Bool) : Option Bool :=
  if q.deficient = true ∧ q.correctionsReceived = none then some partInOrder else none

/-- Source: DL 69/2011 [anexo] art. 22 n.º 10 (vigor 1900-01-01). A new request within a year of the extinction of a procedure
for non-payment bears the aggravated fee. -/
def aggravatedFeeApplies (extinction newRequest : Date) : Prop := newRequest < addYears extinction 1

/-- InCI chooses the period of n.º 2 and the minimum of 15 days is the only limit: the 20 days of n.º 4 can be made to start
as late as one likes. -/
theorem prazo_decisao_sem_teto (C : Cal) (N : Nat) : ∃ q : Request, N < decisionStart C q := by
  refine ⟨⟨0, true, 0, N + 15, none⟩, ?_⟩
  have := Law.Prazos.cpa_ge_cont C 0 (N + 15)
  simp only [decisionStart, if_true]
  omega

/-! ## Art. 26: consortia; art. 29: contracts; art. 32; art. 34 -/

/-- A member of a consortium or group. -/
structure Member where
  isConstruction : Bool
  meetsLegalProvisions : Bool
  /-- subcategory and class held: `(subcategory, class)` -/
  habilitacoes : List (Nat × Nat)
  /-- subcategory and value of the part he undertakes -/
  partSubcategory : Nat
  partValue : Int

/-- A habilitação `(s, c)` covers a work of subcategory `s'` and value `v` when it is of that subcategory and the limit of its class
reaches the value. -/
def covers (cl : Classes) (h : Nat × Nat) (subcategory : Nat) (v : Int) : Prop := h.1 = subcategory ∧ v ≤ cl.limit h.2

/-- Source: DL 69/2011 [anexo] art. 26 n.º 1 and n.º 2 (vigor 1900-01-01). A consortium or group is admissible when all the
construction companies meet the legal provisions on the activity; at least one holds a habilitação covering the whole value in
the most significant type of work, and every other construction company one covering the value of its part. -/
def consortiumAdmissible (cl : Classes) (members : List Member) (totalValue : Int) (mainSubcategory : Nat) : Prop :=
  (∀ m ∈ members, m.isConstruction = true → m.meetsLegalProvisions = true) ∧
  ∃ lead ∈ members, lead.isConstruction = true ∧ (∃ h ∈ lead.habilitacoes, covers cl h mainSubcategory totalValue) ∧
    ∀ m ∈ members, m ≠ lead → m.isConstruction = true →
      ∃ h ∈ m.habilitacoes, covers cl h m.partSubcategory m.partValue

/-- Form of association. -/
inductive Form
  | consorcio
  | agrupamento
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo] art. 26 n.º 3 c) (vigor 1900-01-01). The members of a group (not of a consortium) are liable
subsidiarily for the fines imposed on the group by a final decision, when the group did not pay them. -/
def memberLiableForFine (f : Form) (finalDecision groupPaid : Bool) : Prop :=
  f = Form.agrupamento ∧ finalDecision = true ∧ groupPaid = false

/-- Source: DL 69/2011 [anexo] art. 26 n.º 3 b) (vigor 1900-01-01). Each member is charged, for the sanctions of the diploma, with a
breach by the consortium or group of its contractual obligations or of the diploma. -/
def memberChargedWithBreach (groupBreach : Bool) : Prop := groupBreach = true

/-- Source: DL 69/2011 [anexo] art. 29 n.º 1 (vigor 1900-01-01). A contract of empreitada or subempreitada of private work of
value above 10 % of the limit of class 1 must be in writing. -/
def writtenRequired (cl : Classes) (privateWork : Bool) (value : Int) : Prop :=
  privateWork = true ∧ 10 * cl.limit 1 < 100 * value

/-- The minimum content of the written contract. -/
structure ContractContent where
  partiesIdentified : Bool
  alvarasIdentified : Bool
  objectIdentified : Bool
  value : Bool
  executionPeriod : Bool
  paymentTermsAndForm : Bool

/-- Source: DL 69/2011 [anexo] art. 29 n.º 1 (vigor 1900-01-01). The content has all of the six items a) to f). -/
def ContractContent.complete (c : ContractContent) : Prop :=
  c.partiesIdentified = true ∧ c.alvarasIdentified = true ∧ c.objectIdentified = true ∧ c.value = true ∧
  c.executionPeriod = true ∧ c.paymentTermsAndForm = true

/-- Kind of contract and role of a party. -/
inductive Contract
  | empreitada
  | subempreitada
  deriving DecidableEq, Repr

inductive Role
  | receivesTheWork
  | givesTheWork
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [anexo] art. 29 n.º 2 and n.º 3 (vigor 1900-01-01). The party who must ensure the form and content: the company
that receives the work in an empreitada, the one that gives the work in a subempreitada. -/
def Contract.obligedParty : Contract → Role
  | .empreitada => .receivesTheWork
  | .subempreitada => .givesTheWork

/-- Source: DL 69/2011 [anexo] art. 29 n.º 4 (vigor 1900-01-01). A contract that must be in writing and is not, or lacks the
content, is null. -/
def nullContract (cl : Classes) (privateWork : Bool) (value : Int) (inWriting : Bool) (c : ContractContent) : Prop :=
  writtenRequired cl privateWork value ∧ ¬ (inWriting = true ∧ c.complete)

/-- Source: DL 69/2011 [anexo] art. 29 n.º 4 (vigor 1900-01-01). The nullity cannot be invoked by the party obliged to ensure
the form and content. -/
def mayInvokeNullity (k : Contract) (party : Role) (isNull : Prop) : Prop := isNull ∧ party ≠ k.obligedParty

/-- Source: DL 69/2011 [anexo] art. 29 n.º 5 (vigor 1900-01-01). The contracts are kept for five years from the completion of the work. -/
def archiveUntil (completion : Date) : Date := addYears completion 5

/-- The value up to which a título de registo holder may work (art. 6 n.º 1, in a listed subcategory) is exactly the value up to
which no written contract is required (art. 29 n.º 1, private work): both cut-offs are 10 % of the limit of class 1. -/
theorem art6_art29_complementares (cl : Classes) (v : Int) :
    tituloRegistoWork cl true v ↔ ¬ writtenRequired cl true v := by
  simp only [tituloRegistoWork, writtenRequired, true_and]; omega

/-- Source: DL 69/2011 [anexo] art. 32 n.º 1 and n.º 3 (vigor 1900-01-01). Owners and licensing entities must tell InCI of an
occurrence that jeopardizes the good execution of the work through the company's or a subcontractor's fault, and of the breach of
any obligation the diploma sanctions. -/
def mustReportConduct (jeopardizesExecutionByCompany breachOfSanctionableObligation : Bool) : Prop :=
  jeopardizesExecutionByCompany = true ∨ breachOfSanctionableObligation = true

/-- Source: DL 69/2011 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Accidents with death or serious injury of workers or third parties,
or of particular gravity, are reported within 24 hours (counted from the occurrence). -/
def accidentReportInTime (deathOrSeriousInjury particularGravity : Bool) (hoursSince : Nat) : Prop :=
  (deathOrSeriousInjury = true ∨ particularGravity = true) → hoursSince ≤ 24

/-- What the auto de notícia records. -/
structure Auto where
  factsConstitutingInfraction : Bool
  dayHourPlaceCircumstances : Bool
  agentsWhoWitnessed : Bool
  whatIsKnownOfTheInfringers : Bool
  atLeastOneWitnessWhenPossible : Bool
  oneWitnessIsPossible : Bool

/-- Source: DL 69/2011 [anexo] art. 34 n.º 1 (vigor 1900-01-01). An auto is drawn up when an inspector verifies or confirms
personally and directly an infraction punishable with a coima. -/
def autoMustBeDrawn (inInspection verifiedPersonallyAndDirectly punishableWithCoima : Bool) : Prop :=
  inInspection = true ∧ verifiedPersonallyAndDirectly = true ∧ punishableWithCoima = true

/-- Source: DL 69/2011 [anexo] art. 34 n.º 2 (vigor 1900-01-01). The content of the auto: the facts, the day, hour, place and
circumstances, the agents who witnessed it, what could be found about the infringers and, when possible, at least one
witness. -/
def Auto.contentOk (a : Auto) : Prop :=
  a.factsConstitutingInfraction = true ∧ a.dayHourPlaceCircumstances = true ∧ a.agentsWhoWitnessed = true ∧
  a.whatIsKnownOfTheInfringers = true ∧ (a.oneWitnessIsPossible = true → a.atLeastOneWitnessWhenPossible = true)

/-! ## Decree art. 8 and 10: transitional rules -/

/-- The procedures of decree art. 8. -/
inductive Procedimento
  | classificacao | reclassificacao | revalidacao | reavaliacao
  deriving DecidableEq, Repr

/-- The rules that apply to a procedure pending on the entry into force. -/
inductive Normas
  | antigas          -- DL 12/2004 in its wording before this decree-law
  | naApresentacao   -- the rules in force when the request was made
  | novas            -- the rules as changed by this decree-law
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [decreto] art. 8 n.º 1 a) and n.º 3 a) (vigor 1900-01-01). The requirements for granting and keeping the
habilitações of a pending procedure are those of the old text of DL 12/2004. -/
def Procedimento.requisitos (_ : Procedimento) : Normas := .antigas

/-- Source: DL 69/2011 [decreto] art. 8 n.º 1 b) and n.º 3 b) (vigor 1900-01-01). The procedure of a pending request follows the rules
in force when it was made, except revalidation and reassessment, which follow the new rules. -/
def Procedimento.tramitacao : Procedimento → Normas
  | .classificacao | .reclassificacao => .naApresentacao
  | .revalidacao | .reavaliacao => .novas

/-- Source: DL 69/2011 [decreto] art. 8 n.º 3 b) (vigor 1900-01-01). For a pending reassessment, the maximum suspension of the
procedures of reclassification and revalidation (`maxMonths`, set by the old text, a parameter) counts from the notification of its
opening. -/
def pendingSuspensionEnd (notifiedOfReassessment : Date) (maxMonths : Nat) : Date := addMonths notifiedOfReassessment maxMonths

/-- Source: DL 69/2011 [decreto] art. 8 n.º 2 (vigor 1900-01-01). In the revalidations of 2011 and 2012, art. 18 n.º 4 of the
old text still benefits the companies that were under the probationary regime of the old law when this decree-law entered into
force. -/
def oldRelief18n4Applies (revalidationYear : Nat) (wasUnderProbationaryRegime : Bool) : Prop :=
  (revalidationYear = 2011 ∨ revalidationYear = 2012) ∧ wasUnderProbationaryRegime = true

/-- Source: DL 69/2011 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Until the information system exists, holding the guide with the
proof of its payment is enough to prove the services the company is authorized to provide. -/
def servicesProved (systemRunning hasGuide hasPaymentProof : Bool) : Prop :=
  systemRunning = false → (hasGuide = true ∧ hasPaymentProof = true)

/-- Source: DL 69/2011 [decreto] art. 8 n.º 5 (vigor 1900-01-01). A paper title valid on the entry into force is no longer effective
as proof of the habilitações. -/
def paperTitleEffectiveAsProof : Bool := false

/-- Source: DL 69/2011 [decreto] art. 8 n.º 6 (vigor 1900-01-01). A legal requirement to show or present a paper alvará or título is
met by consulting the habilitações on InCI's web page and obtaining proof that it was done. -/
def referenciaPapel (consultedOnInCIPage obtainedProof : Bool) : Prop :=
  consultedOnInCIPage = true ∧ obtainedProof = true

/-- The rule for counting the 10 days of art. 8 n.º 7 of the decree, which does not state one. -/
inductive Contagem
  /-- continuous days, Código Civil arts. 279 and 296 -/
  | civil
  /-- working days, CPA art. 87 (art. 72 of the Code of 1991) -/
  | administrativa
  deriving DecidableEq, Repr

/-- Source: DL 69/2011 [decreto] art. 8 n.º 7 (vigor 1900-01-01), with DL 47344/1966 [anexo] arts.
279 and 296 (`civil`) or DL 4/2015 [anexo] art. 87 (`administrativa`). Last of the 10 days to hand
in the paper title. -/
def fimEntregaTitulo (C : Cal) (regra : Contagem) (notified : Nat) : Nat :=
  match regra with
  | .civil => ccEnd C notified 10
  | .administrativa => cpaEnd C false notified 10

/-- Source: DL 69/2011 [decreto] art. 8 n.º 7 (vigor 1900-01-01), counted by DL 47344/1966 [anexo]
art. 279 or DL 4/2015 [anexo] art. 87 (`regra`). The paper title is handed in to InCI within 10 days
of the notification of the final decision that changes the habilitações or imposes the accessory
sanction of interdiction or suspension.

A title handed in before the notification complies: n.º 8 orders the seizure only «sem que o título
tenha sido entregue». -/
def paperTitleHandedInTime (C : Cal) (regra : Contagem) (notified handedIn : Nat) : Prop :=
  handedIn ≤ fimEntregaTitulo C regra notified

/-- Source: DL 69/2011 [decreto] art. 8 n.º 8 (vigor 1900-01-01), counted by DL 47344/1966 [anexo]
art. 279 or DL 4/2015 [anexo] art. 87 (`regra`). When the 10 days pass without the title being
handed in, InCI orders its seizure by the competent authorities. -/
def seizureOrdered (C : Cal) (regra : Contagem) (notified today : Nat) (handedIn : Bool) : Prop :=
  handedIn = false ∧ fimEntregaTitulo C regra notified < today

/-- Source: DL 69/2011 [decreto] art. 10 n.º 1 (vigor 1900-01-01). A regulatory act approved under the old DL 12/2004 or DL
211/2004 stays in force, adapted, when it is needed to apply them as changed and its provisions are compatible with the changed
rules. -/
def regulatoryActRemains (approvedUnderOldLaw neededToApply compatible : Bool) : Prop :=
  approvedUnderOldLaw = true ∧ neededToApply = true ∧ compatible = true

/-- Source: DL 69/2011 [decreto] art. 10 n.º 3 (vigor 1900-01-01). The regulatory diplomas and
portarias are to be approved in the 60 days after the entry into force of the decree-law.

«no prazo de 60 dias após a entrada em vigor» has two readings. Here the approval comes after the
entry into force, because the duty only exists from then on. In the other, the period only fixes the
end, and a diploma approved before also complies. -/
def regulationInTime (entryIntoForce approved : Nat) : Prop :=
  entryIntoForce ≤ approved ∧ approved ≤ entryIntoForce + 60

end Law.Acts.DL_69_2011.P001
