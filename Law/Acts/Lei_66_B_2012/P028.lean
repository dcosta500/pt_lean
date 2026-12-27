import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 66-B/2012 (Orçamento do Estado para 2013), batch 028: arts. 67, 68, 71, 126, 127, 131 to 135, 137, 140, 141,
# 143, 155, 157 to 160, 167, 187, 188, 192, 198

## Articles formalized
* art. 67 (recruitment freeze in municipalities in financial imbalance): scope (n.ºs 1, 2), ministerial exception with
  the five cumulative requirements and the per-case cap (n.º 3), nullity (n.º 6), education carve-out (n.º 7).
* art. 68 (regional administrations): cumulative requirements of n.º 3 incl. the 2 % minimum staff reduction, and the
  ceiling of the transfer cut of n.º 7.
* art. 71 (military headcount data): quarterly deadline (day 15 of the following month) and the n.º 4 sanction.
* art. 126 (State guarantees 2013): 5 000 M€ net-flow ceiling plus the 1 000 M€ credit-insurance and 126 M€ FCM
  add-ons, EU operations excluded; 10 M€ for other public bodies.
* art. 127 (chapter 60 balances): eligibility of a spending and the 2014-02-15 closing date.
* arts. 131, 132, 133, 135, 137, 140 (borrowing): net debt ceiling 15 840 M€ (+ legal anticipation), IHRU 17,5 M€ counted
  inside it, + 7 500 M€ (art. 140) + 1 500 M€ (art. 137 n.º 4); gross issuance cap of art. 133 and the 50-year term;
  floating debt 30 000 M€.
* art. 134: currency exposure at most 15 % of direct debt.
* art. 141: transfers to the autonomous regions (table).
* art. 143 n.º 2: 35 % reduction target of gross PPP charges.
* art. 155: AT / social security data exchange deadlines.
* art. 157 n.º 2: 60 working days.  art. 158: 50 % to the Fundo para a Modernização da Justiça.
* art. 159: immediate transfer and the 30-day deadline.  art. 160: 5-year prescription, or the
  period of a special rule.
* art. 167 (legislative authorisation, guarantee for multimunicipal debts): scope (a, b, d), the
  80 % cap (f), caducity.
* art. 187 (IRS surcharge 3,5 %): base, deductions, refund, and the 3,5 % withholding.
* art. 188: n.º 5 option deadline, n.ºs 6 and 7 (90 % for disabled taxpayers, exclusion capped at 2 500 € per category).
* art. 192: IRC loss-deduction limit schedule 2013-2017 (n.º 2) and the scope date of n.º 1.
* art. 198: IVA transitional dates (n.ºs 2 to 7).

## Modelling choices and readings
* Money `Cents`, rates `Rate` (milli-percent); a rate applied to money is `Law.scaled` (10⁻⁵ cent), never rounded.
* Judgment facts ("imprescindível", "relevante interesse público", "devidamente fundamentadas") are `Bool` inputs.
* Values outside the batch (RMMG, its annual value, the IRS filing deadline, the 2012 legal debt limit) are parameters.
* Art. 67 n.º 2 speaks of "autarquias", n.º 1 of "municípios"; the bodies are modelled as one record.
* Art. 67 n.º 3: recruiting beyond the "número máximo" fixed in the authorisation is treated as outside the exception.
* Art. 133 a) cites only the limits of arts. 131 and 140; art. 137 n.º 4 says its 1 500 M€ "acresce ao limite fixado no
  artigo 140.º", so it is read as part of the art. 140 limit used in art. 133 a).
* Art. 133 n.º 1 a): `issuanceCap` takes the art. 131 limit of n.º 1, without the legal financing
  anticipation of n.º 2. The other reading ("limites ... estabelecidos nos termos dos artigos 131.º
  e 140.º" includes it) adds the anticipation to the cap.
* Art. 71 n.º 4: "o incumprimento ... determina a não tramitação" is read as lasting until the data
  are delivered, since the sanction serves to obtain them. The other reading keeps the files of that
  quarter's breach unprocessed after a late delivery.
* Art. 126 n.º 1 "sem prejuízo do disposto no artigo 138.º" is not modelled (art. 138 is outside this batch).
* Art. 187 n.º 2: the dependant deduction is taken first and cannot make the surcharge negative; only the
  withholdings of b) can give a refund (`sobretaxaBalance` negative = refund). "Valor anual da RMMG" is an input.
* Art. 160: "cinco anos a contar da data" of notification is read as: the right can be exercised up
  to and including the corresponding day five years later (`Law.Prazos.addMonths`, DL 47344/1966
  [anexo] art. 279 c)), passed from a Sunday or holiday to the next working day (arts. 279 e) and
  296, `passaFim`). The other reading: a prescription is a duration, and its end does not pass. A
  "norma especial" is read as fixing another period in years; a special rule in other units, or with
  no period, is not covered.
* Art. 155 n.º 2: "até ao fim do segundo mês seguinte" a change = last day of the month two months after the change.
* Art. 157 n.º 2: the decision of the câmara is taken in an administrative procedure, so the 60 days
  are working days (CPA of 1991, art. 72 n.º 1 b)). They are counted with `calendario`, without the
  four holidays that Lei 23/2012 art. 10 n.º 1 took out from 2013 to 2015.
* Regional and municipal holidays and tolerância de ponto are not in the calendar.
* Fixed dates and reporting periods (arts. 71 n.º 2, 127, 155, 159 n.º 2 and 198 n.º 3): an end on
  a Sunday or holiday passes to the next working day (DL 47344/1966 [anexo] art. 279 e)). A Saturday
  does not move: 15 February 2014 (art. 127) stays.
* Art. 192 n.º 2: outside 2013..2017 the article sets nothing (`none`).

## Notes (not findings)
* Art. 67 n.º 7 takes education recruitment out of n.º 6 (nullity) and not only out of n.º 3 b); so an education
  hire made with no authorisation at all is not void under this article (`education_hire_never_null`). The text
  says so plainly; it is a policy choice, recorded here.
* Art. 198 n.º 6 covers credits due "antes de 1 de janeiro de 2013", n.º 7 credits due "após a entrada em vigor",
  which art. 265 fixes at 2013-01-01. Read literally (strictly after), a credit due on 2013-01-01 falls in neither
  (`iva_credit_gap_strict`); read as "a partir de" there is no gap (`iva_credit_no_gap_inclusive`). Left as a note
  because the usual reading of "após a entrada em vigor" is the inclusive one.
* Several articles are spent 2013 measures (126, 127, 141 n.º 4, 143 n.º 2, 167 n.º 3, 188 n.ºs 5-7); they are
  formalized for year-on-year comparison rather than triaged.

## Findings
None.

## Left out
* Reporting duties without a date or condition (art. 126 n.º 6, art. 68 n.ºs 2, 4, 5, art. 71 n.ºs 1, 5, 6 contents),
  art. 143 n.º 1 (duty to renegotiate), art. 137 n.ºs 1 to 3 (list of authorised operations), art. 157 n.º 1 (content
  of the land-use redefinition), art. 188 n.ºs 1 to 4 and 8, art. 198 n.º 1 (interpretative nature).
-/

namespace Law.Acts.Lei_66_B_2012.P028

open Law
open Law.Prazos (addMonths calendario ccEnd cpaEnd passaFim)

/-- Euros to cents. -/
def eur (n : Int) : Int := n * 100

/-- Last day of the month `k` months after month `m` of year `y`. -/
def endOfMonthAfter (y m k : Nat) : Date :=
  let idx := (m - 1) + k
  let y' := y + idx / 12
  let m' := idx % 12 + 1
  ⟨y', m', Date.daysInMonth y' m'⟩

/-! ### Art. 67 -/

/-- A local authority, for art. 67. -/
structure LocalAuthority where
  /-- Declared in "desequilíbrio financeiro estrutural ou de rutura financeira" (Lei 2/2007 art. 41). -/
  desequilibrioOuRutura : Bool
  /-- Net debt in 2012. -/
  endividamentoLiquido2012 : Cents
  /-- Legal debt limit for 2012 (parameter). -/
  limiteLegal2012 : Cents

/-- Source: Lei 66-B/2012 [corpo] art. 67 n.º 1 (vigor 1900-01-01). The freeze hits authorities in imbalance or
rupture (n.º 1) and, as a stability measure, those whose 2012 net debt exceeded the legal limit even without a
declaration (n.º 2). -/
def freezeApplies (a : LocalAuthority) : Bool :=
  a.desequilibrioOuRutura || decide (a.limiteLegal2012 < a.endividamentoLiquido2012)

/-- Source: Lei 66-B/2012 [corpo] art. 67 n.º 1 (vigor 1900-01-01). A procedure is covered when it is meant for
candidates without a previously constituted indefinite-term public employment relation (any term, any covered
career: `carreiraAbrangida`). -/
def procedureCovered (paraCandidatosSemRJEPIndeterminada carreiraAbrangida : Bool) : Bool :=
  paraCandidatosSemRJEPIndeterminada && carreiraAbrangida

/-- The ministerial authorisation of art. 67 n.º 3 and its requirements. -/
structure Exception67 where
  autorizacaoMinisterial : Bool
  numeroMaximo : Nat
  /-- a) recruitment indispensable. -/
  imprescindivel : Bool
  /-- b) impossible to fill by Lei 12-A/2008 art. 6 n.ºs 1-5 or mobility. -/
  impossivelPorMobilidade : Bool
  /-- c) costs foreseen in the budgets. -/
  encargosOrcamentados : Bool
  /-- d) information duties (Lei 2/2007 art. 50, Lei 57/2011) met. -/
  deveresInformacao : Bool
  /-- e) PAEF minimum reductions met. -/
  reducaoPAEF : Bool

/-- Source: Lei 66-B/2012 [corpo] art. 67 n.º 3 (vigor 1900-01-01). The exception holds when the ministers authorised
it, all five cumulative requirements are met and the number recruited is within the cap fixed case by case.
Source: Lei 66-B/2012 [corpo] art. 67 n.º 7 (vigor 1900-01-01). For education recruitment from transferred
competences requirement b) does not apply. -/
def exceptionHolds (educacao : Bool) (e : Exception67) (recrutados : Nat) : Bool :=
  e.autorizacaoMinisterial && e.imprescindivel && (educacao || e.impossivelPorMobilidade) &&
    e.encargosOrcamentados && e.deveresInformacao && e.reducaoPAEF && decide (recrutados ≤ e.numeroMaximo)

/-- Opening the procedure is lawful under art. 67 n.ºs 1 to 3. -/
def openingLawful (a : LocalAuthority) (covered educacao : Bool) (e : Exception67) (n : Nat) : Bool :=
  !(freezeApplies a && covered) || exceptionHolds educacao e n

/-- Source: Lei 66-B/2012 [corpo] art. 67 n.º 6 (vigor 1900-01-01). Hires made in breach of n.ºs 1 to 3 are void,
except (n.º 7) education recruitment, which is outside n.º 6. -/
def hireNull (a : LocalAuthority) (covered educacao : Bool) (e : Exception67) (n : Nat) : Bool :=
  !educacao && !openingLawful a covered educacao e n

/-- Education hires are never void under art. 67, even without any authorisation. -/
theorem education_hire_never_null (a : LocalAuthority) (c : Bool) (e : Exception67) (n : Nat) :
    hireNull a c true e n = false := by simp [hireNull]

/-- Outside education, a covered hire by a frozen authority without ministerial authorisation is void. -/
theorem unauthorised_hire_null (a : LocalAuthority) (e : Exception67) (n : Nat)
    (hf : freezeApplies a = true) (hx : e.autorizacaoMinisterial = false) :
    hireNull a true false e n = true := by
  simp [hireNull, openingLawful, exceptionHolds, hf, hx]

/-- Recruiting one worker more than the cap leaves the exception. -/
theorem exception_cap_cliff (educ : Bool) (e : Exception67) :
    exceptionHolds educ e (e.numeroMaximo + 1) = false := by
  simp [exceptionHolds]

/-! ### Art. 68 -/

/-- Source: Lei 66-B/2012 [corpo] art. 68 n.º 3 e) (vigor 1900-01-01). Minimum staff reduction of 2 % against the
headcount at the end of the previous year. -/
def reducao2pc (efetivosFimAnoAnterior efetivosAtuais : Nat) : Bool :=
  decide (100 * efetivosAtuais ≤ 98 * efetivosFimAnoAnterior)

/-- Source: Lei 66-B/2012 [corpo] art. 68 n.º 3 (vigor 1900-01-01). The cumulative requirements a) to e) that must be
evidenced for the regional recruitment authorisation. -/
def regionalRecruitmentRequirements (interessePublico impossivelPorMobilidade encargosOrcamentados
    deveresInformacao : Bool) (efetivosFimAnoAnterior efetivosAtuais : Nat) : Bool :=
  interessePublico && impossivelPorMobilidade && encargosOrcamentados && deveresInformacao &&
    reducao2pc efetivosFimAnoAnterior efetivosAtuais

/-- Source: Lei 66-B/2012 [corpo] art. 68 n.º 7 (vigor 1900-01-01). A cut of the State transfers to a region is
allowed only on breach of the reduction target or plans, and at most the saving the staff cut would have produced. -/
def transferCutAllowed (incumprimento : Bool) (poupancaEquivalente corte : Cents) : Bool :=
  decide (corte = 0) || (incumprimento && decide (0 ≤ corte) && decide (corte ≤ poupancaEquivalente))

theorem reducao_boundary : reducao2pc 100 98 = true ∧ reducao2pc 100 99 = false := by decide

/-! ### Art. 71 -/

/-- Source: Lei 66-B/2012 [corpo] art. 71 n.º 2 (vigor 1900-01-01). Data for quarter `q` (1..4) of year `y` are due
by the 15th of the month after the quarter ends, or by the next working day. -/
def militaryDataDeadline (y q : Nat) : Date :=
  passaFim (if q ≥ 4 then ⟨y + 1, 1, 15⟩ else ⟨y, 3 * q + 1, 15⟩)

/-- Whether, on the day `hoje`, the branch has its personnel files that need a finance or defence
opinion processed: it does not once the deadline for quarter `q` has passed and until the data are
delivered (`entrega`).

Source: Lei 66-B/2012 [corpo] art. 71 n.º 4 (vigor 1900-01-01). -/
def personnelFilesProcessed (y q : Nat) (entrega : Option Date) (hoje : Date) : Bool :=
  decide (hoje ≤ militaryDataDeadline y q) || entrega.any (fun d => decide (d ≤ hoje))

/-- Data for the 1st quarter of 2013, due on 15 April: undelivered, the files stop from the 16th;
delivered on the 16th, a day late, they are processed again from that day. -/
example : personnelFilesProcessed 2013 1 none ⟨2013, 4, 15⟩ = true ∧
    personnelFilesProcessed 2013 1 none ⟨2013, 4, 20⟩ = false ∧
    personnelFilesProcessed 2013 1 (some ⟨2013, 4, 16⟩) ⟨2013, 4, 20⟩ = true := by
  decide +kernel

theorem q4_deadline_next_year : militaryDataDeadline 2013 4 = ⟨2014, 1, 15⟩ := by decide +kernel

/-- For the other quarters of 2013 the 15th is an open day too. -/
example : [1, 2, 3].map (militaryDataDeadline 2013) =
    [⟨2013, 4, 15⟩, ⟨2013, 7, 15⟩, ⟨2013, 10, 15⟩] := by
  decide +kernel

/-! ### Art. 126 -/

/-- Kind of State guarantee, for art. 126. -/
inductive GuaranteeKind
  | general
  | euDecision
  | creditInsurance
  | fcm
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 126 n.º 1 (vigor 1900-01-01). Net annual flows of State guarantees in 2013,
by kind, are within: 5 000 M€ general (n.º 1), EU operations outside it (n.º 2), credit insurance etc. up to 1 000 M€
on top (n.º 3), FCM up to 126 M€ on top (n.º 4). -/
def stateGuaranteesWithin (general creditInsurance fcm : Int) : Bool :=
  decide (general ≤ eur 5000000000) && decide (creditInsurance ≤ eur 1000000000) && decide (fcm ≤ eur 126000000)

/-- Source: Lei 66-B/2012 [corpo] art. 126 n.º 5 (vigor 1900-01-01). Guarantees by other public-law bodies in 2013:
net annual flows up to 10 M€. -/
def otherBodiesGuaranteesWithin (fluxo : Cents) : Bool := decide (fluxo ≤ eur 10000000)

/-- The State can grant at most 6 126 M€ of counted guarantees in 2013 (EU operations aside). -/
theorem state_guarantees_total (g c f : Int) (h : stateGuaranteesWithin g c f = true) :
    g + c + f ≤ eur 6126000000 := by
  simp only [stateGuaranteesWithin, eur, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [eur]; omega

/-! ### Art. 127 -/

/-- Source: Lei 66-B/2012 [corpo] art. 127 n.º 1 (vigor 1900-01-01). Balance of a chapter-60 item (of the listed
economic classes) may pay a spending if payment is due by 2014-02-15, the obligation arose by 2013-12-31 and the
amount was then known or estimable. -/
def chapter60BalanceUsable (rubricaListada : Bool) (pagamento constituicao : Date) (quantiaConhecidaOuEstimavel : Bool) :
    Bool :=
  rubricaListada && decide (pagamento ≤ ⟨2014, 2, 15⟩) && decide (constituicao ≤ ⟨2013, 12, 31⟩) &&
    quantiaConhecidaOuEstimavel

/-- Source: Lei 66-B/2012 [corpo] art. 127 n.º 2 (vigor 1900-01-01). The special account must be closed by 2014-02-15. -/
def specialAccountClosedOnTime (encerramento : Date) : Bool := decide (encerramento ≤ ⟨2014, 2, 15⟩)

/-! ### Arts. 131 to 135, 137, 140 -/

/-- Source: Lei 66-B/2012 [corpo] art. 131 n.º 1 (vigor 2013-07-25). Net direct debt increase ceiling. -/
def art131Limit : Cents := eur 15840000000

/-- Source: Lei 66-B/2012 [corpo] art. 140 (vigor 1900-01-01). Exceptional extra net debt, on top of art. 131. -/
def art140Limit : Cents := eur 7500000000

/-- Source: Lei 66-B/2012 [corpo] art. 137 n.º 4 (vigor 1900-01-01). Extra net debt for IGCP liquidity / derivative
operations, on top of the art. 140 limit. -/
def art137Limit : Cents := eur 1500000000

/-- Source: Lei 66-B/2012 [corpo] art. 132 n.º 1 (vigor 1900-01-01). IHRU borrowing ceiling (a). -/
def ihruLimit : Cents := eur 17500000

/-- Source: Lei 66-B/2012 [corpo] art. 131 n.º 2 (vigor 2013-07-25). The art. 131 net debt increase (which, by
art. 132 n.º 2, includes the IHRU loans) is within the ceiling plus the legally admitted financing anticipation.
Source: Lei 66-B/2012 [corpo] art. 132 n.º 2 (vigor 1900-01-01). IHRU loans count towards the art. 131 limit. -/
def art131Within (aumentoEstado ihru antecipacao : Cents) : Bool :=
  decide (ihru ≤ ihruLimit) && decide (aumentoEstado + ihru ≤ art131Limit + antecipacao)

/-- Total ceiling on the increase of net direct debt (arts. 131, 140, 137 n.º 4), anticipation aside. -/
def netDebtCeiling : Int := art131Limit + art140Limit + art137Limit

theorem netDebtCeiling_value : netDebtCeiling = eur 24840000000 := by decide

/-- Source: Lei 66-B/2012 [corpo] art. 133 n.º 1 (vigor 1900-01-01). Gross issuance cap: net-debt limits (a) +
amortizations in the year (b) + other debt-reducing operations (c).
Source: Lei 66-B/2012 [corpo] art. 133 n.º 2 (vigor 1900-01-01). Amortizations by the FRDP from privatisation
revenue are not counted in b). -/
def issuanceCap (amortizacoes amortizacoesFRDPPrivatizacoes outrasReducoes : Int) : Int :=
  netDebtCeiling + (amortizacoes - amortizacoesFRDPPrivatizacoes) + outrasReducoes

/-- Source: Lei 66-B/2012 [corpo] art. 133 n.º 3 (vigor 1900-01-01). Issues and operations under n.º 1: net proceeds
within the cap and term at most 50 years. -/
def issuanceLawful (produtoLiquido amortizacoes amortizacoesFRDP outras : Cents) (prazoAnos : Nat) : Bool :=
  decide (produtoLiquido ≤ issuanceCap amortizacoes amortizacoesFRDP outras) && decide (prazoAnos ≤ 50)

/-- Source: Lei 66-B/2012 [corpo] art. 134 n.º 1 (vigor 1900-01-01). Uncovered currency exposure (n.º 2) at most 15 %
of total direct debt, at every moment. -/
def fxExposureWithin (exposicaoNaoCoberta dividaDireta : Cents) : Bool :=
  decide (100 * exposicaoNaoCoberta ≤ 15 * dividaDireta)

/-- Source: Lei 66-B/2012 [corpo] art. 135 (vigor 1900-01-01). Outstanding floating debt at most 30 000 M€. -/
def floatingDebtWithin (emissoesVivas : Cents) : Bool := decide (emissoesVivas ≤ eur 30000000000)

/-- FRDP privatisation amortizations lower the issuance cap one for one. -/
theorem frdp_lowers_cap (a f o : Int) : issuanceCap a f o + f = issuanceCap a 0 o := by
  unfold issuanceCap; omega

/-! ### Art. 141 -/

/-- Autonomous region. -/
inductive Region
  | acores
  | madeira
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 141 n.º 1 (vigor 1900-01-01). Transfers under LO 1/2007 art. 37. -/
def transferArt37 : Region → Cents
  | .acores => eur 282976832
  | .madeira => eur 191698726

/-- Source: Lei 66-B/2012 [corpo] art. 141 n.º 2 (vigor 1900-01-01). Transfers under LO 1/2007 art. 38. -/
def transferArt38 : Region → Cents
  | .acores => eur 35372104
  | .madeira => 0

/-- Source: Lei 66-B/2012 [corpo] art. 141 n.º 3 (vigor 1900-01-01). Extra transfer to Madeira under LO 2/2010. -/
def transferLO2_2010 : Region → Cents
  | .acores => 0
  | .madeira => eur 50000000

/-- Total 2013 transfer to each region (by n.º 4 it includes all adjustments due up to end-2013). -/
def totalRegionalTransfer (r : Region) : Cents := transferArt37 r + transferArt38 r + transferLO2_2010 r

theorem regional_totals :
    totalRegionalTransfer .acores = eur 318348936 ∧ totalRegionalTransfer .madeira = eur 241698726 := by decide

/-! ### Art. 143 -/

/-- Source: Lei 66-B/2012 [corpo] art. 143 n.º 2 (vigor 2013-07-25). The 2013 gross road-PPP charges meet the
expected 35 % reduction against the originally contracted value. -/
def pppTargetMet (valorOriginal encargos2013 : Cents) : Bool := decide (100 * encargos2013 ≤ 65 * valorOriginal)

/-! ### Art. 155 -/

/-- Source: Lei 66-B/2012 [corpo] art. 155 n.º 1 (vigor 1900-01-01). Social security sends the previous year's benefits
to the AT by the end of February of year `y`, or by the next working day. -/
def ssToAtDeadline (y : Nat) : Date := passaFim ⟨y, 2, Date.daysInMonth y 2⟩

/-- Source: Lei 66-B/2012 [corpo] art. 155 n.º 2 (vigor 1900-01-01). The AT sends the income of annexes A, B, C, D, J
up to 60 days after the IRS filing deadline (a parameter) and, on any change, by the end of the second month after it. -/
def atToSsDeadline (prazoEntregaIRS : Date) : Date :=
  Date.ofDays (ccEnd calendario prazoEntregaIRS.toDays 60)

/-- See `atToSsDeadline`: deadline after a change made on `alteracao`. -/
def atToSsChangeDeadline (alteracao : Date) : Date :=
  passaFim (endOfMonthAfter alteracao.y alteracao.m 2)

theorem ss_deadline_leap :
    ssToAtDeadline 2016 = ⟨2016, 2, 29⟩ ∧ ssToAtDeadline 2013 = ⟨2013, 2, 28⟩ := by
  decide +kernel

theorem change_deadline_wraps : atToSsChangeDeadline ⟨2013, 11, 20⟩ = ⟨2014, 1, 31⟩ := by
  decide +kernel

/-- 30 June 2013 is a Sunday: a change of April is sent by 1 July. For a filing deadline of 30 April
2013 the 60th day is Saturday, 29 June, which does not move. -/
example : atToSsChangeDeadline ⟨2013, 4, 10⟩ = ⟨2013, 7, 1⟩ ∧
    atToSsDeadline ⟨2013, 4, 30⟩ = ⟨2013, 6, 29⟩ := by
  decide +kernel

/-! ### Arts. 157 to 160 -/

/-- Source: Lei 66-B/2012 [corpo] art. 157 n.º 2 (vigor 1900-01-01); DL 442/1991 [anexo] art. 72
n.º 1 b) (vigor 2015-04-07). The câmara decides within 60 working days of the verification of the
desafetação. -/
def landUseDeliberationDeadline (desafetacao : Date) : Date :=
  Date.ofDays (cpaEnd calendario false desafetacao.toDays 60)

/-- Verified on 1 March 2013, a Friday: Good Friday, 25 April and 1 May do not count. -/
example : landUseDeliberationDeadline ⟨2013, 3, 1⟩ = ⟨2013, 5, 29⟩ := by decide +kernel

/-- Source: Lei 66-B/2012 [corpo] art. 158 (vigor 1900-01-01). Share of the sale proceeds of forfeited goods that goes
to the Fundo para a Modernização da Justiça: 50 % (10⁻⁵ cent). -/
def fmjShare (produto : Cents) : Int := scaled produto 50000

/-- Source: Lei 66-B/2012 [corpo] art. 159 n.º 1 (vigor 1900-01-01). Deposits existing at CGD on 2004-01-01 and not yet
transferred must be transferred at once, with no court order. -/
def mustTransferNow (existiaEm2004_01_01 jaTransferido : Bool) : Bool := existiaEm2004_01_01 && !jaTransferido

/-- Source: Lei 66-B/2012 [corpo] art. 159 n.º 2 (vigor 1900-01-01). After an IGFEJ notification, CGD has 30 days to
transfer later-found deposits; an end on a Sunday or holiday passes to the next working day. -/
def cgdTransferDeadline (notificacao : Date) : Date :=
  Date.ofDays (ccEnd calendario notificacao.toDays 30)

/-- Notified on 1 March 2013, the 30th day is Easter Sunday, 31 March. -/
example : cgdTransferDeadline ⟨2013, 3, 1⟩ = ⟨2013, 4, 1⟩ := by decide +kernel

/-- Prescription period in years: five, unless a special rule sets another.

Source: Lei 66-B/2012 [corpo] art. 160 n.º 1 (vigor 1900-01-01). -/
def prescriptionYears (specialLawYears : Option Nat) : Nat := specialLawYears.getD 5

/-- Whether the right to recover a court deposit can still be exercised, the period running from the
notification of the right to ask for it; after it the sum is lost to IGFEJ (n.º 2). The end is
passed from a Sunday or holiday.

Source: Lei 66-B/2012 [corpo] art. 160 n.º 1, n.º 2 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def depositRecoverable (specialLawYears : Option Nat) (notificacao pedido : Date) : Bool :=
  decide (pedido ≤ passaFim (addMonths notificacao (12 * prescriptionYears specialLawYears)))

theorem deposit_prescribed_day_after :
    depositRecoverable none ⟨2013, 3, 1⟩ ⟨2018, 3, 1⟩ = true ∧
    depositRecoverable none ⟨2013, 3, 1⟩ ⟨2018, 3, 2⟩ = false := by decide +kernel

/-- Notified on 4 March 2013: the five years end on Sunday, 4 March 2018, and the right can still be
exercised on Monday. -/
example : [5, 6].map (fun d => depositRecoverable none ⟨2013, 3, 4⟩ ⟨2018, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- A special period of three years also ends: nothing is left to ask for in 2030. -/
example : depositRecoverable (some 3) ⟨2013, 3, 1⟩ ⟨2016, 3, 1⟩ = true ∧
    depositRecoverable (some 3) ⟨2013, 3, 1⟩ ⟨2016, 3, 2⟩ = false ∧
    depositRecoverable (some 3) ⟨2013, 3, 1⟩ ⟨2030, 1, 1⟩ = false := by
  decide +kernel

/-! ### Art. 167 -/

/-- The guarantee bears only on revenue from the water, sanitation and waste services under direct
management (a) (`receitasGestaoDireta`), and can be enforced only against a municipality legally
bound to the multimunicipal system (b), with overdue debts and prior DGAL validation (d).

Source: Lei 66-B/2012 [corpo] art. 167 n.º 2 a), b), d) (vigor 1900-01-01). -/
def guaranteeEnforceable (receitasGestaoDireta vinculadoAoSistema dividasVencidas
    validacaoDGAL : Bool) : Bool :=
  receitasGestaoDireta && vinculadoAoSistema && dividasVencidas && validacaoDGAL

/-- Source: Lei 66-B/2012 [corpo] art. 167 n.º 2 f) (vigor 1900-01-01). Maximum amount the guarantee may cover: 80 %
of the amounts deposited at its creation plus 80 % of those deposited later (10⁻⁵ cent); the rest is free. -/
def guaranteeCap (depositadoInicial depositadoPosterior : Cents) : Int :=
  scaled depositadoInicial 80000 + scaled depositadoPosterior 80000

/-- Source: Lei 66-B/2012 [corpo] art. 167 n.º 3 (vigor 1900-01-01). The authorisation lapses on 2013-12-31. -/
def authorisationInForce (d : Date) : Bool := decide (d ≤ ⟨2013, 12, 31⟩)

/-- At least 20 % of the water/waste revenue always remains freely usable by the municipality. -/
theorem guarantee_leaves_twenty_percent (a b : Int) :
    guaranteeCap a b + (a + b) * 20000 = (a + b) * 100000 := by
  unfold guaranteeCap scaled; omega

/-! ### Art. 187 -/

/-- Source: Lei 66-B/2012 [corpo] art. 187 n.º 1 (vigor 1900-01-01). Surcharge base: aggregated taxable income plus
income at the special rates of CIRS art. 72 n.ºs 3, 6, 11, 12, above the annual RMMG, per taxpayer,
residents only. `rmmgAnual` is the whole deduction for the income given: one annual RMMG per
taxpayer, so twice it for a couple taxed together. -/
def sobretaxaBase (residente : Bool) (englobado taxasEspeciais rmmgAnual : Cents) : Cents :=
  if residente then max 0 (englobado + taxasEspeciais - rmmgAnual) else 0

/-- Source: Lei 66-B/2012 [corpo] art. 187 n.º 2 a) (vigor 1900-01-01). Gross surcharge (3,5 %) less 2,5 % of RMMG per
dependant / afilhado civil who is not an IRS taxpayer, floored at zero (10⁻⁵ cent). -/
def sobretaxaDevida (residente : Bool) (englobado taxasEspeciais rmmgAnual rmmg : Cents) (dependentes : Nat) : Int :=
  max 0 (scaled (sobretaxaBase residente englobado taxasEspeciais rmmgAnual) 3500 - scaled rmmg 2500 * dependentes)

/-- Source: Lei 66-B/2012 [corpo] art. 187 n.º 2 b) (vigor 1900-01-01). Final balance after the withholdings of
n.ºs 5 to 9 (`retido` in 10⁻⁵ cent); a negative value is a refund. -/
def sobretaxaBalance (residente : Bool) (englobado taxasEspeciais rmmgAnual rmmg : Cents) (dependentes : Nat)
    (retido : Int) : Int :=
  sobretaxaDevida residente englobado taxasEspeciais rmmgAnual rmmg dependentes - retido

/-- Source: Lei 66-B/2012 [corpo] art. 187 n.º 5 (vigor 1900-01-01). Withholding on employment income / pensions:
3,5 % of the part that, after the CIRS art. 99 withholding and mandatory social / health contributions, exceeds the
RMMG (10⁻⁵ cent). -/
def sobretaxaRetencao (rendimento retencaoArt99 contribuicoes rmmg : Cents) : Int :=
  scaled (max 0 (rendimento - retencaoArt99 - contribuicoes - rmmg)) 3500

/-- No surcharge is due on income up to the annual RMMG. -/
theorem no_sobretaxa_below_rmmg (r : Bool) (e t a m : Int) (n : Nat) (hm : 0 ≤ m) (h : e + t ≤ a) :
    sobretaxaDevida r e t a m n = 0 := by
  have hb : sobretaxaBase r e t a = 0 := by
    unfold sobretaxaBase; split
    · exact Int.max_eq_left (by omega)
    · rfl
  have hx : 0 ≤ scaled m 2500 * (n : Int) :=
    Int.mul_nonneg (by unfold scaled; omega) (Int.natCast_nonneg n)
  unfold sobretaxaDevida
  rw [hb]
  have h0 : scaled 0 3500 = 0 := rfl
  rw [h0]
  exact Int.max_eq_left (by omega)

/-! ### Art. 188 -/

/-- Source: Lei 66-B/2012 [corpo] art. 188 n.º 5 (vigor 1900-01-01). Simplified-regime cat. B taxpayers may opt for
organised accounting until 2013-01-30. -/
def optionOnTime (opcao : Date) : Bool := decide (opcao ≤ ⟨2013, 1, 30⟩)

/-- Source: Lei 66-B/2012 [corpo] art. 188 n.º 6 (vigor 1900-01-01). Gross income of categories A, B, H of a disabled
taxpayer counts only at 90 % in 2013.
Source: Lei 66-B/2012 [corpo] art. 188 n.º 7 (vigor 1900-01-01). The excluded part may not exceed 2 500 € per
category. Returns the income counted, in cents (10 % of a cent amount is exact in 10ths of a cent, so the result is in
10⁻¹ cent). -/
def disabledIncomeCounted (ano : Nat) (deficiente : Bool) (bruto : Cents) : Int :=
  if ano = 2013 ∧ deficiente then 10 * bruto - min bruto (10 * eur 2500) else 10 * bruto

/-- Above 25 000 € of gross income per category the exclusion is the flat 2 500 €. -/
theorem disabled_cap_binds (g : Int) (h : eur 25000 ≤ g) :
    disabledIncomeCounted 2013 true g = 10 * (g - eur 2500) := by
  simp only [eur] at h
  simp only [disabledIncomeCounted, eur, and_self, if_true]; omega

/-- Up to 25 000 € the full 10 % exclusion applies. -/
theorem disabled_ten_percent (g : Int) (h : g ≤ eur 25000) :
    disabledIncomeCounted 2013 true g = 9 * g := by
  simp only [eur] at h
  simp only [disabledIncomeCounted, eur, and_self, if_true]; omega

/-! ### Art. 192 -/

/-- Source: Lei 66-B/2012 [corpo] art. 192 n.º 1 (vigor 1900-01-01). The new CIRC arts. 87.º-A and 105.º-A apply to
taxable profits of periods starting on or after 2013-01-01. -/
def newCircRulesApply (inicioPeriodo : Date) : Bool := decide (⟨2013, 1, 1⟩ ≤ inicioPeriodo)

/-- Source: Lei 66-B/2012 [corpo] art. 192 n.º 2 (vigor 1900-01-01). Limit of CIRC art. 67 n.º 1 b) for periods started
in 2013..2017 (milli-percent). -/
def circArt67Limit : Nat → Option Rate
  | 2013 => some 70000
  | 2014 => some 60000
  | 2015 => some 50000
  | 2016 => some 40000
  | 2017 => some 30000
  | _ => none

/-- The limit falls by 10 points every year. -/
theorem circArt67_steps :
    ∀ y ∈ [2013, 2014, 2015, 2016], (circArt67Limit y).bind (fun a => (circArt67Limit (y + 1)).map (a - ·)) =
      some 10000 := by decide

/-! ### Art. 198 -/

/-- Source: Lei 66-B/2012 [corpo] art. 198 n.º 2 (vigor 1900-01-01). Changes to CIVA art. 11, 12 n.º 1 c), and the
repeal of art. 9 33) and annexes A and B, are in force from 2013-04-01. -/
def civaChangesInForce (d : Date) : Bool := decide (⟨2013, 4, 1⟩ ≤ d)

/-- Source: Lei 66-B/2012 [corpo] art. 198 n.º 5 (vigor 1900-01-01). Changes to DL 147/2003 are in force from
2013-05-01. -/
def dl147ChangesInForce (d : Date) : Bool := decide (⟨2013, 5, 1⟩ ≤ d)

/-- Source: Lei 66-B/2012 [corpo] art. 198 n.º 3 (vigor 1900-01-01). A taxpayer exempt under CIVA art. 9 33) on
2012-12-31 with 2012 turnover above 10 000 € or not meeting the art. 53 conditions must file the change declaration
in the 1st quarter of 2013. -/
def mustFileChange (isentoAlinea33 : Bool) (volume2012 : Cents) (reuneArt53 : Bool) : Bool :=
  isentoAlinea33 && (decide (eur 10000 < volume2012) || !reuneArt53)

/-- Filing date within the 1st quarter of 2013, or on the working day to which its end passes. -/
def filedInQ1 (d : Date) : Bool :=
  decide (⟨2013, 1, 1⟩ ≤ d) && decide (d ≤ passaFim ⟨2013, 3, 31⟩)

/-- 31 March 2013 is Easter Sunday: a declaration filed on 1 April is still in time. -/
example : filedInQ1 ⟨2013, 4, 1⟩ = true ∧ filedInQ1 ⟨2013, 4, 2⟩ = false := by decide +kernel

/-- Source: Lei 66-B/2012 [corpo] art. 198 n.º 4 (vigor 1900-01-01). Those taxpayers are in the general VAT regime from
2013-04-01. -/
def inGeneralRegime (isentoAlinea33 : Bool) (volume2012 : Cents) (reuneArt53 : Bool) (d : Date) : Bool :=
  mustFileChange isentoAlinea33 volume2012 reuneArt53 && decide (⟨2013, 4, 1⟩ ≤ d)

/-- Source: Lei 66-B/2012 [corpo] art. 265 (vigor 1900-01-01). The entry into force of the law. -/
def entradaEmVigor : Date := ⟨2013, 1, 1⟩

/-- Source: Lei 66-B/2012 [corpo] art. 198 n.º 6 (vigor 1900-01-01). CIVA art. 78 n.ºs 7-12, 16, 17 apply only to
credits due before 2013-01-01. -/
def oldBadDebtRules (vencimento : Date) : Bool := decide (vencimento < ⟨2013, 1, 1⟩)

/-- Source: Lei 66-B/2012 [corpo] art. 198 n.º 7 (vigor 1900-01-01). CIVA arts. 78.º-A to 78.º-D apply to credits due
after the entry into force; `strict` = literal "após" (strictly after), otherwise from that day. -/
def newBadDebtRules : Bool → Date → Bool
  | true, vencimento => decide (entradaEmVigor < vencimento)
  | false, vencimento => decide (entradaEmVigor ≤ vencimento)

/-- Strict reading: a credit due on 2013-01-01 is under neither regime. -/
theorem iva_credit_gap_strict :
    oldBadDebtRules ⟨2013, 1, 1⟩ = false ∧ newBadDebtRules true ⟨2013, 1, 1⟩ = false := by decide

/-- Inclusive reading: every credit is under exactly one regime. -/
theorem iva_credit_no_gap_inclusive (d : Date) :
    (oldBadDebtRules d = true ∨ newBadDebtRules false d = true) ∧
      ¬(oldBadDebtRules d = true ∧ newBadDebtRules false d = true) := by
  have e1 : oldBadDebtRules d = decide (d.key < 20130101) := rfl
  have e2 : newBadDebtRules false d = decide (20130101 ≤ d.key) := rfl
  rw [e1, e2]
  by_cases h : d.key < 20130101 <;> simp [h] <;> omega

/-- Those not obliged to file are never moved by n.º 4. -/
theorem small_exempt_stays (v : Int) (h : v ≤ eur 10000) (d : Date) : inGeneralRegime true v true d = false := by
  have : decide (eur 10000 < v) = false := by simp only [eur] at h ⊢; simp; omega
  simp [inGeneralRegime, mustFileChange, this]

end Law.Acts.Lei_66_B_2012.P028
