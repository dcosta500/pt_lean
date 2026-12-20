import Law.Common

/-!
# DL 31095/1940, Anexo: finanças das juntas gerais, comissão distrital de contas, concelhos rurais, conselho municipal, tesoureiro

## Articles formalized
84 (collection of taxes by the State, 2 % compensation, 80 % advances in the first quarter), 85 (revenues of the juntas
gerais), 88 (passive debts in the budget), 93 n.º 4 and § único (acts subject to visto), 94 (procedure and deadlines of
the exame e visto), 95 (appeal against a denied visto), 103 and 104 (quadros-tipo of rural concelhos of 3rd and 2nd
order), 107 (customs tax shared by the câmaras of the islands), 114 (conselho municipal), 116 (secretaria of Vila do
Corvo), 118 (municipal treasurer).

## Modelling choices and readings
* Money is `Cents` read as centavos of the escudo of 1940: 500.000$00 = 50 000 000 centavos, 500$00 = 50 000.
* Days are day numbers (`Date.toDays`). "Dias úteis" (art. 94 § 6) are Monday to Friday that are not in a caller-supplied
  holiday predicate; the count starts on the day after the entry of the act (the entry day itself is not counted).
  The search for the n-th working day is bounded by a fuel of 4000 days (an all-holiday calendar returns the bound).
* 84 § 3: "quando não estejam concluídas as tabelas de cobrança e encerradas as contas de Janeiro" is read as: at least
  one of the two is not done. "motivo justificado" is a Bool input. The advance is a faculty ("poderá"): the function
  gives the permitted maximum, 80 % of the duodécimo, rounded down in centavos.
* 85: the rest of the revenue in § 1 and § 2 only belongs to the juntas where the district bears the respective
  services; elsewhere the article gives them nothing (share 0). Shares are fractions (numerator, denominator).
* 88: the "relação anexa à conta de gerência" is a list of debt identifiers.
* 93 n.º 4: a) concerns minutes (minutas), b) the contracts themselves; c) every deliberation involving an abono paid by
  the district budget (appointments, even interim, and permanent gratifications without legal fixed limit are expressly
  included, so they are subject like any other abono). The § único exempts payment authorisations of salaries
  inherent by express legal provision and abonos paid by global verbas for workers' wages. n.os 1 to 3 and 5 (parecer,
  participation to the governor) are left out.
* 94: the second vogal is designated by a rota over the vogais other than the director, one per week (weeks start on
  Monday); the statute does not say how many there are, so the number is an input. A tie in the commission leaves
  the decision open (`none`): the article only says "por maioria". Missing the 4-day period has no stated consequence
  (no tacit visto), so nothing is encoded for it besides `visaInTime`.
* 95: the statute does not say what starts the 30 days; the starting day is an input (decision or its notification).
* 103/104: an extra post requires all three: average ordinary revenue of the last three years strictly above
  500.000$00 (compared as a sum above three times the threshold, no rounding), the secretaria's movement justifying it,
  and the governor's authorisation. The Corvo exception in art. 103 is read as: the quadro of the Corvo is art. 116's.
  The "excedentes" of § 3 of art. 103 are counted post by post (positive excess in each category).
* 107: shares between câmaras are proportional to agreed weights; the statute gives no formula, so weights are inputs
  (rounded down in centavos). The 10-year revision runs from 1940, the first one being due by 1950.
* 114: "maiores de trinta anos" is read as age strictly above 30; probity and "sã consciência" are Bool inputs;
  art. 18 of the Código Administrativo is not in the data, so the items that apply to a person are an input.
  "Quadrienalmente" is read as a four-year term from the designation date.
* 116: the 500$00 and 250$00 caps apply to new appointments; holders with lifetime provimento keep their pay.
  Tacit annual renewal is stopped only by a denúncia (the notice period is not stated).

## Findings
* art. 118: `treasurer_at_threshold_unassigned`: an error in the limits. The caput covers receipts
  «inferiores a 100.000$00» and the § único applies «Se as receitas excederem 100.000$00», so art.
  118 does not provide for receipts of exactly 100.000$00.
  The concelho is not left without a treasurer: in the concelhos rurais de 3.ª ordem art. 103 § 2.º
  puts the treasury «a cargo dos tesoureiros da Fazenda Pública», and art. 126 applies the Código
  Administrativo «Em tudo o que não esteja especialmente previsto», whose art. 140 § 1.º gives the
  post to the same officials where the receipts do not exceed 1000 contos.
  The text is the one of 1940. DLR 27/2005/A says that DL 36453, of 1947, amended and republished
  the Estatuto; that act is not in the DB, so its wording was not checked.

## Left out
Art. 93 n.os 1 to 3 and 5; art. 94 § 3 and § 8 (registration, return of copies), the content of art. 265 of the Código
Administrativo (art. 118), who exactly are the juntas' "cofres privativos", competence of the escrivão (art. 116).
-/

namespace Law.Acts.DL_31095_1940.P005

open Law

/-- Whoever is in charge of the municipal treasury. -/
inductive TreasuryHolder where
  | vereador
  | tesoureiroFazendaPublica
  deriving DecidableEq, Repr

/-! ### Article 84 -/

/-- Source: DL 31095/1940 [anexo] art. 84 n.º 1 (vigor 1900-01-01). Compensation rate of the State for collecting taxes for the juntas gerais (§ 1: 2 por cento), in milli-percent. -/
def collectionCompensationRate : Rate := 2000

/-- Source: DL 31095/1940 [anexo] art. 84 § 1.º (vigor 1900-01-01). Compensation kept by the State out of the amount collected (2 %, rounded down in centavos). -/
def collectionCompensation (collected : Cents) : Cents :=
  collected * collectionCompensationRate / 100000

/-- Source: DL 31095/1940 [anexo] art. 84 n.º 1 e § 1.º (vigor 1900-01-01). Amount handed over to the junta geral after deducting the compensation from each remittance. -/
def remittanceToJunta (collected : Cents) : Cents :=
  collected - collectionCompensation collected

/-- Source: DL 31095/1940 [anexo] art. 84 § 3.º (vigor 1900-01-01). The direcção de finanças may remit 80 % of the duodécimo in the first quarter (month 1 to 3) when the collection tables are not concluded or the January accounts are not closed, for a justified reason; `none` when the faculty does not arise. -/
def firstQuarterAdvance (month : Nat) (tablesConcluded januaryClosed justified : Bool)
    (duodecimo : Cents) : Option Cents :=
  if month ≥ 1 ∧ month ≤ 3 ∧ !(tablesConcluded && januaryClosed) ∧ justified = true then
    some (duodecimo * 80 / 100)
  else none

theorem remittance_plus_compensation (c : Cents) :
    remittanceToJunta c + collectionCompensation c = c := by
  unfold remittanceToJunta
  exact Int.sub_add_cancel _ _

theorem compensation_le_collected (c : Int) (h : 0 ≤ c) : collectionCompensation c ≤ c := by
  unfold collectionCompensation collectionCompensationRate
  show (c * 2000 / 100000 : Int) ≤ c
  omega

theorem advance_below_duodecimo (m : Nat) (a b j : Bool) (d : Int) (hd : 0 < d) (x : Int)
    (h : firstQuarterAdvance m a b j d = some x) : x < d := by
  unfold firstQuarterAdvance at h
  split at h
  · cases h; show (d * 80 / 100 : Int) < d
    omega
  · cases h

/-- No advance after the first quarter, whatever the reason. -/
theorem no_advance_after_march (m : Nat) (a b j : Bool) (d : Cents) (hm : 3 < m) :
    firstQuarterAdvance m a b j d = none := by
  unfold firstQuarterAdvance
  rw [if_neg]
  intro h
  exact absurd h.2.1 (by omega)

/-! ### Article 85 -/

/-- Kinds of revenue named in art. 85. -/
inductive Revenue where
  | cofresPrivativos | secretariasGovernosCivisPolicia | passaportesEmigracao | multasTrabalho
  | delegacaoInspecaoIndustriasAgricolas
  | schoolFees
  | industrialServices | registoTrabalhoNacional | caldeirasMotores
  deriving DecidableEq, Repr

/-- Whether the district bears the school (`liceal e técnico`) or the industrial/electric/transport services. -/
structure District where
  bearsSchools : Bool
  bearsIndustrialServices : Bool

/-- Source: DL 31095/1940 [anexo] art. 85 n.º 1, § 1.º e § 2.º (vigor 1900-01-01). Fraction (numerator, denominator) of each kind of revenue belonging to the junta geral: all, except two thirds of the registo de trabalho nacional and half of the licensing of boilers and motors; school revenue only where the junta pays for the schools, industrial revenue only where it bears those services. -/
def juntaShare (d : District) : Revenue → Nat × Nat
  | .cofresPrivativos | .secretariasGovernosCivisPolicia | .passaportesEmigracao | .multasTrabalho
  | .delegacaoInspecaoIndustriasAgricolas => (1, 1)
  | .schoolFees => if d.bearsSchools then (1, 1) else (0, 1)
  | .industrialServices => if d.bearsIndustrialServices then (1, 1) else (0, 1)
  | .registoTrabalhoNacional => if d.bearsIndustrialServices then (2, 3) else (0, 1)
  | .caldeirasMotores => if d.bearsIndustrialServices then (1, 2) else (0, 1)

/-- The junta never gets more than the whole revenue. -/
theorem junta_share_le_whole (d : District) (r : Revenue) :
    (juntaShare d r).1 ≤ (juntaShare d r).2 := by
  rcases d with ⟨a, b⟩
  cases a <;> cases b <;> cases r <;> decide

/-- Only the two named industrial revenues are split; the other industrial revenues go entirely to the junta. -/
theorem industrial_exceptions_are_partial :
    juntaShare ⟨true, true⟩ .registoTrabalhoNacional = (2, 3) ∧
    juntaShare ⟨true, true⟩ .caldeirasMotores = (1, 2) ∧
    juntaShare ⟨true, true⟩ .industrialServices = (1, 1) := by decide

/-! ### Article 88 -/

/-- Source: DL 31095/1940 [anexo] art. 88 (vigor 1900-01-01). A debt may be entered in the expenditure budget as "dívidas passivas" only if it appears in the relation annexed to the previous year's account. -/
def mayBeBudgetedAsPassiveDebt (previousYearRelation : List Nat) (debt : Nat) : Bool :=
  previousYearRelation.contains debt

/-! ### Article 93 -/

/-- Kind of contract. -/
inductive ContractKind where
  | lease | works | concession
  | supply (overOneMonth : Bool)
  | other
  deriving DecidableEq, Repr

/-- What an abono-deliberation of the district is about. -/
inductive AbonoKind where
  | appointment (interim : Bool)
  | permanentGratificationWithoutLegalLimit
  | paymentAuthorisationOfSalaryInherentByLaw
  | globalVerbaWages
  | otherAbono
  deriving DecidableEq, Repr

/-- Acts that may be subject to the visto of the commission. -/
inductive Act where
  | contractMinute (k : ContractKind)
  | contract (k : ContractKind)
  | abonoDeliberation (k : AbonoKind) (paidByDistrictBudget : Bool)

/-- Source: DL 31095/1940 [anexo] art. 93 n.º 4 a), b), c) e § único (vigor 1900-01-01). Whether the commission must examine and grant visto: minutes of lease, works and concession contracts and of supply contracts longer than a month; every contract; every deliberation involving an abono paid by the district budget (appointments and permanent gratifications included), except payment authorisations of salaries inherent by express legal provision and abonos by global verbas for workers' wages. -/
def subjectToVisto : Act → Bool
  | .contractMinute .lease | .contractMinute .works | .contractMinute .concession
  | .contractMinute (.supply true) => true
  | .contractMinute _ => false
  | .contract _ => true
  | .abonoDeliberation .paymentAuthorisationOfSalaryInherentByLaw _ => false
  | .abonoDeliberation .globalVerbaWages _ => false
  | .abonoDeliberation _ paid => paid

/-- Contracts "de qualquer natureza" are subject to visto, even those whose minute is not. -/
theorem every_contract_subject (k : ContractKind) : subjectToVisto (.contract k) = true := rfl

theorem short_supply_minute_not_subject_but_contract_is :
    subjectToVisto (.contractMinute (.supply false)) = false ∧
    subjectToVisto (.contract (.supply false)) = true := by decide

/-- Interim appointments paid by the district budget are subject to visto. -/
theorem interim_appointment_subject :
    subjectToVisto (.abonoDeliberation (.appointment true) true) = true := rfl

/-! ### Article 94 -/

/-- Source: DL 31095/1940 [anexo] art. 94 caput (vigor 1900-01-01). The panel of two vogais is valid when it includes the director de finanças and the other vogal is the one designated by the weekly rota. -/
def panelValid (includesDirectorFinancas otherIsOnRota : Bool) : Bool :=
  includesDirectorFinancas && otherIsOnRota

/-- Index of the week of a day number, weeks starting on Monday. -/
def weekIndex (day : Nat) : Nat := (day + 2) / 7

/-- Source: DL 31095/1940 [anexo] art. 94 caput (vigor 1900-01-01). Position (among the `others` vogais besides the director) of the vogal on duty on a given day, by rota of alternate weeks; `none` if there is no other vogal. -/
def vogalOnDuty (others : Nat) (day : Nat) : Option Nat :=
  if others = 0 then none else some (weekIndex day % others)

/-- Source: DL 31095/1940 [anexo] art. 94 § 1.º (vigor 1900-01-01). The secretaria sends the copy to the direcção de finanças within the eight days following the approval of the minutes. -/
def transmissionInTime (approvalDay sentDay : Nat) : Bool :=
  decide (sentDay ≤ approvalDay + 8)

/-- Source: DL 31095/1940 [anexo] art. 94 § 1.º e § 2.º (vigor 1900-01-01). The submission is complete: copy in duplicate, accompanied by the instructing file and the accounting information on the budget line, and sealed with the white seal when it is a deliberation. -/
def submissionComplete (isDeliberation inDuplicate sealed withFile withAccountingInfo : Bool) : Bool :=
  inDuplicate && withFile && withAccountingInfo && (!isDeliberation || sealed)

/-- Source: DL 31095/1940 [anexo] art. 94 § 4.º (vigor 1900-01-01). The three things the exame verifies: authorised by law, correctly classified, covered by the budget line. -/
def examSatisfied (authorisedByLaw correctlyClassified hasBudgetLine : Bool) : Bool :=
  authorisedByLaw && correctlyClassified && hasBudgetLine

/-- Outcome of a visto. -/
inductive Verdict where
  | grant | deny
  deriving DecidableEq, Repr

/-- Majority of a list of votes; a tie gives no decision. -/
def majority (votes : List Verdict) : Option Verdict :=
  let g := votes.count .grant
  let d := votes.count .deny
  if g > d then some .grant else if d > g then some .deny else none

/-- Source: DL 31095/1940 [anexo] art. 94 § 5.º (vigor 1900-01-01). If the two vogais agree the visto is given or denied as they say; otherwise the commission, convened immediately, decides by majority. -/
def visaDecision (first second : Verdict) (commissionVotes : List Verdict) : Option Verdict :=
  if first = second then some first else majority commissionVotes

/-- Source: DL 31095/1940 [anexo] art. 94 § 9.º (vigor 1900-01-01). A refusal of visto must be reasoned; a grant needs no reasons. -/
def verdictValid (v : Verdict) (reasoned : Bool) : Bool :=
  match v with
  | .grant => true
  | .deny => reasoned

/-- Working day: Monday to Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (day : Nat) : Bool :=
  decide ((day + 2) % 7 < 5) && !holiday (Date.ofDays day)

/-- Day reached after counting `n` working days from `day`, searching at most `fuel` days. -/
def advanceWorkingDays (holiday : Date → Bool) : Nat → Nat → Nat → Nat
  | 0, d, _ => d
  | _ + 1, d, 0 => d
  | f + 1, d, r + 1 =>
    advanceWorkingDays holiday f (d + 1) (if isWorkingDay holiday (d + 1) then r else r + 1)

/-- Source: DL 31095/1940 [anexo] art. 94 § 6.º (vigor 1900-01-01). Last day to grant or deny the visto: four working days counted from the day the act enters the direcção de finanças. -/
def visaDeadlineDay (holiday : Date → Bool) (start : Nat) : Nat :=
  advanceWorkingDays holiday 4000 start 4

/-- Source: DL 31095/1940 [anexo] art. 94 § 7.º (vigor 1900-01-01). When the commission asks for documents or clarifications the period is counted from the entry of the elements requested (the last such entry). -/
def reckoningStart (entryDay : Nat) (requestedElementsEntries : List Nat) : Nat :=
  requestedElementsEntries.foldl max entryDay

/-- Source: DL 31095/1940 [anexo] art. 94 § 6.º e § 7.º (vigor 1900-01-01). The visto is decided within the period, counted from the entry of the act or of the last requested elements. -/
def visaInTime (holiday : Date → Bool) (entryDay : Nat) (requestedElementsEntries : List Nat)
    (decisionDay : Nat) : Bool :=
  decide (decisionDay ≤ visaDeadlineDay holiday (reckoningStart entryDay requestedElementsEntries))

def noHoliday : Date → Bool := fun _ => false

/-- Days from entry to the deadline, with no holidays, for entries on Monday 2026-12-07 to Sunday 2026-12-13.
The deadline is 4 days later only when the entry is on a Monday or Sunday: "quatro dias úteis" can span a week-end. -/
theorem deadline_offset_by_weekday :
    (List.range 7).map (fun i =>
      visaDeadlineDay noHoliday (Date.toDays ⟨2026, 12, 7⟩ + i) - (Date.toDays ⟨2026, 12, 7⟩ + i))
      = [4, 6, 6, 6, 6, 5, 4] := by decide

/-- A holiday on what would be the last day pushes the deadline to the next working day. -/
theorem holiday_postpones_deadline :
    visaDeadlineDay noHoliday (Date.toDays ⟨2026, 12, 7⟩) = Date.toDays ⟨2026, 12, 11⟩ ∧
    visaDeadlineDay (fun t => t == ⟨2026, 12, 11⟩) (Date.toDays ⟨2026, 12, 7⟩)
      = Date.toDays ⟨2026, 12, 14⟩ := by decide

/-- A new request for documents can only postpone the deadline. -/
theorem request_restarts_period :
    visaInTime noHoliday (Date.toDays ⟨2026, 12, 7⟩) [] (Date.toDays ⟨2026, 12, 14⟩) = false ∧
    visaInTime noHoliday (Date.toDays ⟨2026, 12, 7⟩) [Date.toDays ⟨2026, 12, 10⟩]
      (Date.toDays ⟨2026, 12, 14⟩) = true := by decide

/-- If the two vogais agree, the commission's votes are irrelevant. -/
theorem agreement_ignores_commission (v : Verdict) (votes : List Verdict) :
    visaDecision v v votes = some v := by simp [visaDecision]

/-- A tied commission reaches no decision under the rule "por maioria". -/
theorem tied_commission_no_decision :
    visaDecision .grant .deny [.grant, .deny] = none := by decide

/-! ### Article 95 -/

/-- Source: DL 31095/1940 [anexo] art. 95 (vigor 1900-01-01). Appeal to the Tribunal de Contas: only against a denial of visto, by the comissão executiva, within thirty days from the starting day (not specified by the statute). -/
def appealAdmissible (isDenial byExecutiveCommission : Bool) (startDay filingDay : Nat) : Bool :=
  isDenial && byExecutiveCommission && decide (filingDay ≤ startDay + 30)

/-- Source: DL 31095/1940 [anexo] art. 95 (vigor 1900-01-01). The appeal has no suspensive effect: the denial stays in force while it is pending. -/
def appealSuspendsDenial : Bool := false

/-! ### Articles 103 and 104 -/

/-- Posts of a secretaria. -/
structure Staff where
  chefe : Nat
  aspirante : Nat
  escriturario2 : Nat
  escriturario3 : Nat
  escrivao : Nat
  deriving DecidableEq, Repr

/-- Order of a rural concelho. -/
inductive RuralOrder where
  | second | third
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo] art. 103 § 1.º e art. 104 § 1.º (vigor 1900-01-01). Threshold of the average ordinary revenue of the last three years: 500.000$00 (centavos). -/
def extraPostRevenueThreshold : Cents := 50000000

/-- Source: DL 31095/1940 [anexo] art. 103 § 1.º e art. 104 § 1.º (vigor 1900-01-01). The governor may authorise one more post when the average ordinary revenue of the last three years is above 500.000$00, the secretaria's movement justifies it, and he authorises. -/
def extraPostAuthorised (rev1 rev2 rev3 : Cents) (movementJustifies governorAuthorises : Bool) : Bool :=
  decide (rev1 + rev2 + rev3 > 3 * extraPostRevenueThreshold) && movementJustifies && governorAuthorises

/-- Source: DL 31095/1940 [anexo] art. 103 caput (vigor 1900-01-01). Quadro-tipo of the larger staff of the secretaria of a rural concelho of 3rd order: a chefe, an aspirante and an escriturário de 2.ª classe. -/
def rural3Base : Staff := ⟨1, 1, 1, 0, 0⟩

/-- Source: DL 31095/1940 [anexo] art. 104 caput (vigor 1900-01-01). Quadro-tipo of a rural concelho of 2nd order: a chefe, an aspirante and two escriturários de 3.ª classe. -/
def rural2Base : Staff := ⟨1, 1, 0, 2, 0⟩

/-- Source: DL 31095/1940 [anexo] art. 116 caput (vigor 1900-01-01). Staff of the secretaria of the Câmara of Vila do Corvo: one escrivão. -/
def corvoStaff : Staff := ⟨0, 0, 0, 0, 1⟩

/-- Source: DL 31095/1940 [anexo] art. 103 caput e § 1.º (vigor 1900-01-01). Quadro of a rural concelho of 3rd order (Corvo has its own, art. 116), with one more escriturário de 2.ª classe when an extra post is authorised. -/
def rural3Staff (isCorvo : Bool) (rev1 rev2 rev3 : Cents) (movementJustifies governorAuthorises : Bool) :
    Staff :=
  if isCorvo then corvoStaff
  else if extraPostAuthorised rev1 rev2 rev3 movementJustifies governorAuthorises then
    { rural3Base with escriturario2 := rural3Base.escriturario2 + 1 }
  else rural3Base

/-- Source: DL 31095/1940 [anexo] art. 104 caput e § 1.º (vigor 1900-01-01). Quadro of a rural concelho of 2nd order, with one more escriturário de 3.ª classe when an extra post is authorised. -/
def rural2Staff (rev1 rev2 rev3 : Cents) (movementJustifies governorAuthorises : Bool) : Staff :=
  if extraPostAuthorised rev1 rev2 rev3 movementJustifies governorAuthorises then
    { rural2Base with escriturario3 := rural2Base.escriturario3 + 1 }
  else rural2Base

/-- Source: DL 31095/1940 [anexo] art. 103 § 2.º e art. 104 § 2.º (vigor 1900-01-01). In rural concelhos of 2nd and 3rd order the treasury is run by the tesoureiro(s) da Fazenda Pública. -/
def ruralTreasurer (_ : RuralOrder) : TreasuryHolder := .tesoureiroFazendaPublica

/-- Source: DL 31095/1940 [anexo] art. 103 § 3.º (vigor 1900-01-01). Where existing staff exceeds the quadro, the excess (counted post by post) is made supernumerary escriturários de 2.ª classe, extinguished as the posts fall vacant. -/
def supernumeraryEscriturarios2 (existing quadro : Staff) : Nat :=
  (existing.chefe - quadro.chefe) + (existing.aspirante - quadro.aspirante) +
  (existing.escriturario2 - quadro.escriturario2) + (existing.escriturario3 - quadro.escriturario3) +
  (existing.escrivao - quadro.escrivao)

/-- Source: DL 31095/1940 [anexo] art. 103 § 3.º (vigor 1900-01-01). Supernumerary posts as they fall vacant: one is extinguished per vacancy, never below zero. -/
def supernumeraryAfterVacancies (supernumerary vacancies : Nat) : Nat := supernumerary - vacancies

/-- Exactly 500.000$00 average does not allow the extra post: the threshold is strict. -/
theorem extra_post_threshold_strict :
    extraPostAuthorised 50000000 50000000 50000000 true true = false ∧
    extraPostAuthorised 50000000 50000000 50000001 true true = true := by decide

/-- The extra post needs the three conditions together. -/
theorem extra_post_needs_all (r1 r2 r3 : Cents) :
    extraPostAuthorised r1 r2 r3 false true = false ∧ extraPostAuthorised r1 r2 r3 true false = false := by
  simp [extraPostAuthorised]

/-- At most one post is added to the 3rd-order quadro, whatever the revenue. -/
theorem rural3_at_most_one_extra (c : Bool) (r1 r2 r3 : Cents) (m g : Bool) :
    (rural3Staff c r1 r2 r3 m g).escriturario2 ≤ 2 := by
  unfold rural3Staff
  split
  · simp [corvoStaff]
  · split <;> simp [rural3Base]

/-- The extra post enlarges the quadro, so the surplus declared supernumerary cannot grow. -/
theorem extra_post_does_not_increase_surplus (e : Staff) :
    supernumeraryEscriturarios2 e { rural3Base with escriturario2 := rural3Base.escriturario2 + 1 }
      ≤ supernumeraryEscriturarios2 e rural3Base := by
  unfold supernumeraryEscriturarios2 rural3Base; simp; omega

/-- A concelho of 2nd order and one of 3rd order have the same revenue cliff for an extra post. -/
theorem same_threshold_both_orders (r1 r2 r3 : Cents) (m g : Bool) :
    (rural2Staff r1 r2 r3 m g ≠ rural2Base) ↔ (rural3Staff false r1 r2 r3 m g ≠ rural3Base) := by
  unfold rural2Staff rural3Staff
  by_cases h : extraPostAuthorised r1 r2 r3 m g = true <;> simp [h, rural2Base, rural3Base]

/-! ### Article 107 -/

/-- Source: DL 31095/1940 [anexo] art. 107 caput (vigor 1900-01-01). The câmaras of the same island must agree on the pauta and on the sharing of the tax; between câmaras of different islands of the district the agreement is optional. -/
def agreementMandatory (sameIsland : Bool) : Bool := sameIsland

/-- Source: DL 31095/1940 [anexo] art. 107 § 1.º (vigor 1900-01-01). Without agreement of the câmaras concerned, the governor of the district decides the unresolved points, after hearing the comissão executiva da junta geral. -/
def governorMayDecide (agreementReached heardExecutiveCommission : Bool) : Bool :=
  !agreementReached && heardExecutiveCommission

/-- Source: DL 31095/1940 [anexo] art. 107 § 2.º (vigor 1900-01-01). Deduction of 5 % kept by the State for collection costs, on the tax collected by the customs. -/
def customsDeduction (collected : Cents) : Cents := collected * 5000 / 100000

/-- Source: DL 31095/1940 [anexo] art. 107 § 2.º (vigor 1900-01-01). The amount shared monthly among the câmaras after the 5 % deduction. -/
def netToCamaras (collected : Cents) : Cents := collected - customsDeduction collected

/-- Source: DL 31095/1940 [anexo] art. 107 § 2.º (vigor 1900-01-01). Share of one câmara of the net amount in proportion to the agreed (or governor-fixed) weights; rounded down in centavos. -/
def camaraShare (net : Cents) (weights : List Nat) (w : Nat) : Cents :=
  if weights.foldl (· + ·) 0 = 0 then 0 else net * (w : Int) / ((weights.foldl (· + ·) 0 : Nat) : Int)

/-- Source: DL 31095/1940 [anexo] art. 107 § 3.º (vigor 1900-01-01). Year from which the ten-year revision of the agreements is counted. -/
def agreementsBaseYear : Nat := 1940

/-- Source: DL 31095/1940 [anexo] art. 107 § 3.º (vigor 1900-01-01). The agreements must be revised every ten years from the last revision (initially 1940): overdue when the current year is past that. -/
def revisionOverdue (lastRevisionYear currentYear : Nat) : Bool :=
  decide (lastRevisionYear + 10 < currentYear)

theorem deduction_plus_net (c : Int) : customsDeduction c + netToCamaras c = c := by
  unfold netToCamaras
  show _ + (c - _) = c
  omega

theorem first_revision_due_1950 :
    revisionOverdue agreementsBaseYear 1950 = false ∧ revisionOverdue agreementsBaseYear 1951 = true := by
  decide

/-! ### Article 114 -/

/-- Source: DL 31095/1940 [anexo] art. 114 caput (vigor 1900-01-01). The conselho municipal has from ten to fifteen members. -/
def councilSizeValid (n : Nat) : Bool := decide (10 ≤ n ∧ n ≤ 15)

/-- Person proposed to the conselho municipal. -/
structure Candidate where
  headOfFamily : Bool
  residentInConcelho : Bool
  age : Nat
  upright : Bool
  soundMind : Bool
  /-- Items of art. 18 of the Código Administrativo that apply to the person. -/
  art18Items : List Nat

/-- Source: DL 31095/1940 [anexo] art. 114 § único (vigor 1900-01-01). Excluded: whoever falls under items 1 and 8 to 18 of art. 18 of the Código Administrativo. -/
def excludedByArt18 (c : Candidate) : Bool :=
  c.art18Items.any (fun n => n = 1 || (8 ≤ n && n ≤ 18))

/-- Source: DL 31095/1940 [anexo] art. 114 caput e § único (vigor 1900-01-01). May be designated: head of family of the concelho, above thirty years, probo and of sound mind, not excluded by art. 18 of the Código Administrativo. -/
def eligibleForCouncil (c : Candidate) : Bool :=
  c.headOfFamily && c.residentInConcelho && decide (30 < c.age) && c.upright && c.soundMind &&
  !excludedByArt18 c

/-- Source: DL 31095/1940 [anexo] art. 114 caput (vigor 1900-01-01). Members are designated by the governor of the district every four years: the date from which a new designation is due. -/
def newDesignationDue (designation today : Date) : Bool :=
  decide ((⟨designation.y + 4, designation.m, designation.d⟩ : Date) ≤ today)

/-- Items 2 to 7 of art. 18 do not exclude. -/
theorem items_2_to_7_do_not_exclude :
    excludedByArt18 ⟨true, true, 40, true, true, [2, 3, 4, 5, 6, 7]⟩ = false ∧
    excludedByArt18 ⟨true, true, 40, true, true, [7, 8]⟩ = true := by decide

/-- A man of exactly thirty is not eligible. -/
theorem age_thirty_not_eligible :
    eligibleForCouncil ⟨true, true, 30, true, true, []⟩ = false ∧
    eligibleForCouncil ⟨true, true, 31, true, true, []⟩ = true := by decide

/-! ### Article 116 -/

/-- Source: DL 31095/1940 [anexo] art. 116 caput (vigor 1900-01-01). The escrivão's annual contract is tacitly renewed unless it is denounced. -/
def contractRenewed (denounced : Bool) : Bool := !denounced

/-- Source: DL 31095/1940 [anexo] art. 116 § 1.º (vigor 1900-01-01). The post of escrivão may be held together with any other paid public function. -/
def mayAccumulateWithPaidPublicFunction : Bool := true

/-- Source: DL 31095/1940 [anexo] art. 116 § 2.º (vigor 1900-01-01). Maximum monthly pay of the escrivão: 500$00 (centavos). -/
def escrivaoMaxPay : Cents := 50000

/-- Source: DL 31095/1940 [anexo] art. 116 § 2.º (vigor 1900-01-01). The câmara fixes the escrivão's pay freely, never above 500$00 a month. -/
def escrivaoPayAllowed (pay : Cents) : Bool := decide (pay ≤ escrivaoMaxPay)

/-- Source: DL 31095/1940 [anexo] art. 116 § 3.º (vigor 1900-01-01). An auxiliary may be hired, on the governor's authorisation in case of absolute necessity, with a monthly pay of at most 250$00 (25 000 centavos). -/
def auxiliaryAllowed (absoluteNecessity governorAuthorises : Bool) (pay : Cents) : Bool :=
  absoluteNecessity && governorAuthorises && decide (pay ≤ 25000)

/-- Source: DL 31095/1940 [anexo] art. 116 § 4.º (vigor 1900-01-01). Existing lifetime officials keep the pay they receive (without the cap); the posts are extinguished as they fall vacant. -/
def lifetimePayAllowed (currentPay pay : Cents) : Bool := decide (pay = currentPay)

/-- Source: DL 31095/1940 [anexo] art. 116 § 4.º (vigor 1900-01-01). Lifetime posts remaining after vacancies. -/
def lifetimePostsRemaining (posts vacated : Nat) : Nat := posts - vacated

/-- A lifetime official may keep a pay that a new escrivão could not receive. -/
theorem lifetime_pay_exempt_from_cap :
    lifetimePayAllowed 70000 70000 = true ∧ escrivaoPayAllowed 70000 = false := by decide

/-! ### Article 118 -/

/-- Source: DL 31095/1940 [anexo] art. 118 (vigor 1900-01-01). Threshold of the ordinary annual receipts of the câmara: 100.000$00 (centavos). -/
def treasurerThreshold : Cents := 10000000

/-- Source: DL 31095/1940 [anexo] art. 118 caput e § único (vigor 1900-01-01). Who holds the treasury: below 100.000$00 of ordinary annual receipts, a vereador designated by the president; above 100.000$00, the tesoureiro da Fazenda Pública; the article says nothing for exactly 100.000$00 (`none`). -/
def municipalTreasurer (ordinaryReceipts : Cents) : Option TreasuryHolder :=
  if ordinaryReceipts < treasurerThreshold then some .vereador
  else if ordinaryReceipts > treasurerThreshold then some .tesoureiroFazendaPublica
  else none

/-- Every receipts level except exactly the threshold has a treasurer. -/
theorem treasurer_assigned_except_threshold (r : Int) (h : r ≠ treasurerThreshold) :
    (municipalTreasurer r).isSome = true := by
  unfold municipalTreasurer
  by_cases h1 : r < treasurerThreshold
  · simp [h1]
  · by_cases h2 : r > treasurerThreshold
    · simp [h1, h2]
    · exact absurd (Int.le_antisymm (Int.not_lt.mp h2) (Int.not_lt.mp h1)) h

/-- FINDING (an error in the limits): «inferiores a 100.000$00» (caput) and «excederem 100.000$00»
(§ único) do not provide for receipts of exactly 100.000$00. `none` means only that art. 118 is
silent: arts. 103 § 2.º and 126 (Código Administrativo, art. 140 § 1.º) give the treasurer. -/
theorem treasurer_at_threshold_unassigned : municipalTreasurer treasurerThreshold = none := by
  decide

end Law.Acts.DL_31095_1940.P005
