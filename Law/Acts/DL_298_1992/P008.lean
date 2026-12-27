import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Processo.Administrativo
import Law.Prazos.Auxiliares

/-!
# RGICSF (DL 298/1992 [corpo]): resolution powers and moratoria, groups, tax regime, Fundo de Resolução

## Articles formalized
* art. 145-AB (vigor 2022-12-10): resolution powers, their time limits, the suspension window, excluded
  creditors, early-termination rights (n.ºs 7-9), the pre-resolution moratorium (n.ºs 18-29), third countries.
* art. 145-AI (vigor 2022-12-10): resolution of a group subsidiary, 24-hour periods, group programme.
* art. 145-AU (vigor 1900-01-01, i.e. the DB has no date): tax regime of the transfers.
* art. 147 (same): stay of enforcement and interruption of limitation periods.
* art. 152-A (the DB says vigor 2012-12-10, although the text cites a 2019 regulation): investment firms.
* art. 153-E (vigor 2014-11-23): comissão diretiva of the Fundo de Resolução.

## Modelling choices and readings
* An instant is a number of minutes, and day `n` (`Date.toDays` numbering) holds the minutes `1440 n … 1440 n + 1439`.
  "Dia útil" is a parameter `util : Nat → Bool`, so holidays are covered; examples use Monday to Friday.
* Periods: art. 12-A n.º 1 (vigor 2022-12-10) says «Salvo norma especial em contrário, os prazos
  estabelecidos no presente diploma são contínuos, sem prejuízo do disposto no número seguinte».
  The 90 days of 145-AU, the three days of 152-A n.º 8 and the 24 hours of 145-AI are therefore
  counted through weekends and holidays; the «dia útil seguinte» of 145-AB is the special rule. Art.
  12-A n.ºs 2 and 3 interrupt only the periods «de 30 dias ou de um mês» for the exercise of powers
  of the Banco de Portugal; there are none here.
* The start and the end of periods in days follow Código Civil art. 279 b) and e) (the day of the
  event is not counted; an end on a non-working day moves to the next working day), applied through
  art. 296. Years use `addYears` (art. 279 c)). Whether Saturdays are working days is left to
  `util`.
* "Um ano, prorrogável até ao máximo de dois anos" (145-AB n.º 1 a), f)): two years is read as the total.
* Assessments ("necessário", "muito improvável", "tornam provável", adequacy of protection) are `Bool` inputs.
* 145-AB n.º 8 does not say from when the transferee-based rights can be exercised, while n.º 9 says "após o termo
  do período de suspensão". Both readings are kept (`n8DuranteSuspensao`); `n8_leituras_iff` gives the exact cases.
* 145-AB n.º 9 covers only claims to which bail-in was not applied. Contracts not transferred, bailed in and not
  communicated are outside n.ºs 7-9 (`semRegra_iff`). This is not reported as a finding: the suspension of
  alíneas d)/e) has ended by then, and art. 145-AV n.ºs 1 and 3 governs the right.
* 145-AI n.ºs 3 and 4: the opinion is about «as medidas notificadas», so one given before the
  notification does not count, and the situation is that of silence.
* 145-AI n.º 11: «quando tomada por outras autoridades» is in the singular and goes with «a decisão
  individual». Joint decisions are always final for the Banco de Portugal.
* 145-AI: "24 horas" has three counts (`LeituraHoras`), because Código Civil art. 279 b) excludes the hour of the event
  and 279 d) treats 24 hours as one day. In n.º 6, "as medidas que lhe foram notificadas" is read as covering also
  the revocation of authorization, which n.º 5 submits to the same assessment.
* 145-AU n.º 8 applies the regime to later operations of the bridge institution: the 90 days of n.º 4 are then
  counted from the Banco de Portugal decision on that operation ("com as necessárias adaptações").
* 145-AU n.ºs 4-5: the despacho is read as a condition of the loss deduction too, since it fixes its annual limits.
* 147 n.º 1: the new limitation period starts either on adoption (Código Civil art. 326 n.º 1) or when the measure
  ends ("enquanto ela durar"): `LeituraInterrupcao`. The one-year cap is read as limiting only the stay.
  The end of a limitation or lapse period passes from a Sunday or holiday to the next working
  day (`passaFim`), by the first part of Código Civil art. 279 e), applied through art. 296: «O
  prazo que termine em domingo ou dia feriado transfere-se para o primeiro dia útil». The period
  is still running on that day, and a measure adopted on it interrupts it (three years from
  2023-03-01 end on a Sunday). The other reading: a limitation period («prescrição») is a
  duration, complete once the time has passed, and its end does not pass; the argument is weaker
  for a lapse period («caducidade»), which only an act done «dentro do prazo» prevents (art. 331
  n.º 1).
* 152-A n.º 8: literally, the Banco de Portugal waits for the three days even if the CMVM answers earlier.
  A declaration that the CMVM made before the communication counts as made in the three days:
  whoever declares earlier is not one who does not declare. To the letter («no prazo de três dias
  após a receção dessa comunicação»), only one made in them would count.
  If the CMVM makes the declaration, it is read as "essa declaração", i.e. the one of art. 145-E n.º 2 a);
  `declaracao_leitura_literal` shows why a reading that demands a declaration by the Banco itself cannot be right.
* 153-E n.º 2: votes are for or against. The quorum of two is in the CPA (DL 4/2015, art. 29 n.º 4), not here.

## Findings
* `prejuizos_remissao_sem_prazo` (with `reporte_diverge_iff`), outdated reference: art. 145-AU
  n.º 2 lets the acquiring institution deduct the transferred losses «até ao fim do período
  referido no n.º 1 do mesmo artigo», that is, art. 52 n.º 1 of the CIRC (Lei 2/2014 [anexo],
  vigor 2023-01-01), which no longer has any period: the losses are deducted from the profits «de
  um ou mais dos períodos de tributação posteriores». When Lei 23-A/2015 added art. 145-AU the
  text was «de um ou mais dos 12 períodos de tributação posteriores» (Lei 2/2014 art. 2);
  Lei 24-D/2022 art. 227 took the number out and left the reference. Only the reference to a
  period that is gone is claimed, not that the deduction is left without a regime: it follows the
  «termos e condições» of art. 52, and either there is no time limit, as in art. 52 now
  (Lei 24-D/2022 art. 228 n.º 1 extends this to older losses «cujo período de dedução ainda se
  encontre em curso», with the exception of n.º 2), or the period of the older text still holds.
  With a limit of `n` periods, the two differ for every period after the n-th.

## Left out
* 145-AB: n.ºs 3, 5, 21, 24 (what must be weighed), 13 (no prior notification duties), 14 (similar
  powers), 15 (orders to administrators in third countries); the amount of the daily access of
  n.ºs 4 and 22 is fixed by the Banco.
* 145-AI n.ºs 8 and 13; 145-AU n.º 1 beyond its scope (the regime is in CIRC arts. 74 and 75-A); 152-A n.ºs 2, 3, 9-11;
  153-E n.ºs 6, 8 and 10 beyond who votes.
-/

namespace Law.Acts.DL_298_1992.P008
open Law Law.Date
open Law.Civil.GeralObrigacoes (addYears)
open Law.Prazos (passaFim)

/-! ## 0. Time -/

/-- Minutes; day `n` starts at `1440 * n`. -/
abbrev Instante := Nat

def dia (t : Instante) : Nat := t / 1440

/-- No working day among the days `a, …, b - 1`. -/
def nenhumUtil (util : Nat → Bool) (a b : Nat) : Bool :=
  (List.range b).all fun d => !(decide (a ≤ d) && util d)

theorem nenhumUtil_iff (util : Nat → Bool) (a b : Nat) :
    nenhumUtil util a b = true ↔ ∀ d, a ≤ d → d < b → util d = false := by
  simp only [nenhumUtil, List.all_eq_true, List.mem_range, Bool.not_eq_true', Bool.and_eq_false_iff,
    decide_eq_false_iff_not]
  constructor
  · intro h d h1 h2
    rcases h d h2 with h | h
    · exact absurd h1 h
    · exact h
  · intro h d h2
    by_cases h1 : a ≤ d
    · exact Or.inr (h d h1 h2)
    · exact Or.inl h1

/-- Day `x` is within a period of `n` days counted from an event on day `e`: the event day is not counted and an end
on a non-working day moves to the next working day (Código Civil, DL 47344/1966 [anexo], 279 b) and e)). -/
def dentroDoPrazo (util : Nat → Bool) (e n x : Nat) : Bool :=
  decide (e ≤ x) && nenhumUtil util (e + n) x

/-- Monday to Friday, used in examples only. -/
def segASex (d : Nat) : Bool := decide (Law.Processo.Administrativo.util d)

/-! ## 1. Art. 145-AB: powers and their duration -/

/-- The powers of art. 145-AB n.º 1, by alínea. -/
inductive Poder
  /-- a) temporary waiver of prudential rules -/
  | dispensaPrudencial
  /-- b) suspension of payment and delivery obligations -/
  | suspenderPagamentos
  /-- c) restriction on enforcement of security -/
  | restringirGarantias
  /-- d) suspension of early-termination rights in contracts with the institution -/
  | suspenderVencimento
  /-- e) the same in contracts with a subsidiary -/
  | suspenderVencimentoFilial
  /-- f) temporary closure of premises -/
  | encerrarBalcoes
  /-- g) information and inspections -/
  | informacoes
  /-- h) exercise of the rights of shareholders and management -/
  | administrar
  /-- i) order the issue of shares or other securities -/
  | emitirAcoes
  /-- j) change maturity, or amount or date of interest -/
  | modificarCreditos
  /-- k) close out financial and derivative contracts -/
  | liquidarDerivados
  /-- l) transfer free of liability or encumbrance -/
  | transferirSemOnus
  /-- m) extinguish rights to subscribe or acquire shares -/
  | extinguirSubscricao
  /-- n) suspension or exclusion from listing or trading -/
  | suspenderCotacao
  /-- o) disapply or change contract terms, or assign the transferee's contractual position -/
  | modificarContratos
  /-- p) assistance of other resolution authorities in obtaining information -/
  | assistenciaInformacao
  /-- q) their assistance so that a transfer takes effect -/
  | assistenciaTransferencia
  /-- r) assistance of the transferee -/
  | assistenciaTransmissario
  deriving DecidableEq, Repr

/-- Time limit that n.º 1 itself puts on a power. -/
inductive Limite
  /-- at most `base` years, extendable up to `maximo` years in total -/
  | anos (base maximo : Nat)
  /-- from the publication to the end of the next working day -/
  | fimDoDiaUtilSeguinte
  | semLimite
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 1 a)-f) (vigor 2022-12-10). Time limit of each power. -/
def Poder.limite : Poder → Limite
  | .dispensaPrudencial | .encerrarBalcoes => .anos 1 2
  | .suspenderPagamentos | .restringirGarantias | .suspenderVencimento | .suspenderVencimentoFilial =>
    .fimDoDiaUtilSeguinte
  | _ => .semLimite

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 1 a), f) (vigor 2022-12-10). A prudential waiver or a closure of premises
from `inicio` to `fim` respects the limit: one year, or two in total if extended. -/
def duracaoAnualValida (inicio fim : Date) (prorrogada : Bool) : Bool :=
  decide (inicio ≤ fim) && decide (fim ≤ addYears inicio (if prorrogada then 2 else 1))

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 1 j) (vigor 2022-12-10). A debt instrument or claim included in the bail-in
and issued by the institution: its maturity can always be changed (`juros = false`); the amount or date of its interest
can be changed unless the claim is secured (art. 145-U n.º 6). -/
def podeModificarCredito (incluidoBailIn garantiaReal juros : Bool) : Bool :=
  incluidoBailIn && !(juros && garantiaReal)

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 1 b)-e), n.º 23 b) (vigor 2022-12-10). Instant `t` is between the publication
`pub` and the end of the working day following the day of publication. For n.º 18 this is the maximum, the Banco de
Portugal having to fix the shortest possible period. -/
def naJanela (util : Nat → Bool) (pub t : Instante) : Bool :=
  decide (pub ≤ t) && nenhumUtil util (dia pub + 1) (dia t)

/-- If `f` is the first working day after the day of publication, the window is exactly `pub … end of f`. -/
theorem naJanela_iff (util : Nat → Bool) (pub t f : Nat) (hf : dia pub < f) (hu : util f = true)
    (hp : ∀ d, dia pub < d → d < f → util d = false) :
    naJanela util pub t = true ↔ pub ≤ t ∧ t < 1440 * (f + 1) := by
  simp only [naJanela, Bool.and_eq_true, decide_eq_true_eq, nenhumUtil_iff]
  constructor
  · rintro ⟨h1, h2⟩
    refine ⟨h1, ?_⟩
    by_cases h : f < dia t
    · have := h2 f hf h; rw [hu] at this; cases this
    · unfold dia at h; omega
  · rintro ⟨h1, h2⟩
    refine ⟨h1, fun d h3 h4 => hp d h3 ?_⟩
    unfold dia at h4; omega

/-- The window always lasts more than 24 hours and at most 48 when the next day is a working day; each non-working
day in between (`k`) adds 24 hours. -/
theorem janela_duracao (pub k : Nat) :
    1440 * (k + 1) < 1440 * (dia pub + 1 + k + 1) - pub ∧
      1440 * (dia pub + 1 + k + 1) - pub ≤ 1440 * (k + 2) := by
  unfold dia; omega

/-- Published on Friday 11 December 2026 at 00:00, a suspension can run until the end of Monday, four days in all. -/
theorem janela_sexta_feira :
    naJanela segASex (1440 * toDays ⟨2026, 12, 11⟩) (1440 * toDays ⟨2026, 12, 14⟩ + 1439) = true ∧
      naJanela segASex (1440 * toDays ⟨2026, 12, 11⟩) (1440 * toDays ⟨2026, 12, 15⟩) = false := by
  have key : ∀ t, naJanela segASex (1440 * toDays ⟨2026, 12, 11⟩) t = true ↔
      1440 * toDays ⟨2026, 12, 11⟩ ≤ t ∧ t < 1440 * (toDays ⟨2026, 12, 14⟩ + 1) := by
    intro t
    apply naJanela_iff
    · decide
    · decide
    · intro d h1 h2
      have e1 : dia (1440 * toDays ⟨2026, 12, 11⟩) = toDays ⟨2026, 12, 11⟩ := by decide
      rw [e1] at h1
      have e2 : toDays ⟨2026, 12, 14⟩ = toDays ⟨2026, 12, 11⟩ + 3 := by decide
      have h : d = toDays ⟨2026, 12, 11⟩ + 1 ∨ d = toDays ⟨2026, 12, 11⟩ + 2 := by omega
      rcases h with h | h <;> subst h <;> decide
  refine ⟨(key _).2 (by decide), ?_⟩
  rw [Bool.eq_false_iff]
  intro h
  have := (key _).1 h
  revert this
  decide

/-! ### Excluded creditors -/

/-- The creditor or counterparty, with the facts on which the three exclusion lists depend. -/
inductive Contraparte
  /-- payment or securities settlement system, or its operator; designated or recognised under DL 221/2000 or the CVM -/
  | sistema (designado : Bool)
  /-- central counterparty: established in a Member State; authorised in the Union; recognised by ESMA under
  art. 25 of Regulation 648/2012 (a recognition for third-country CCPs) -/
  | contraparteCentral (estabelecidaUE autorizadaUE reconhecidaESMA : Bool)
  | bancoCentral
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 2 b), n.º 6 (vigor 2022-12-10). Systems, CCPs and central banks to which the
powers of n.º 1 b) (n.º 2) and c), d), e) (n.º 6) do not apply. -/
def Contraparte.excluidaN1 : Contraparte → Bool
  | .sistema designado => designado
  | .contraparteCentral est aut rec => aut || (!est && rec)
  | .bancoCentral => true
  | .outra => false

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 19 (vigor 2022-12-10). Those to whom the obligations suspended under n.º 18
cannot be owed. -/
def Contraparte.excluidaN18 : Contraparte → Bool
  | .sistema designado => designado
  | .contraparteCentral est _ rec => est || rec
  | .bancoCentral => true
  | .outra => false

/-- The wording of the two lists differs for CCPs only ("autorizadas na União" against "estabelecidas num
Estado-Membro"): a CCP established in the Union without authorisation escapes n.º 18 but not n.º 1 b). -/
theorem exclusoes_diferem_iff (est aut rec : Bool) (h : aut = true → est = true) :
    (Contraparte.contraparteCentral est aut rec).excluidaN18 ≠
      (Contraparte.contraparteCentral est aut rec).excluidaN1 ↔ est = true ∧ aut = false := by
  revert h; cases est <;> cases aut <;> cases rec <;> decide

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 1 b), n.º 2 b), n.º 3, n.ºs 18 to 21 (vigor
2022-12-10). Payment and delivery obligations of a contract with the institution are suspended at
`t`.

The Banco de Portugal included them (`incluida`), the creditor of the institution is not excluded,
and `t` is in the window. The obligations of the counterparty under the same contract are suspended
for the same period, so one function serves both parties. `n18` = the suspension is the one of n.º
18; `fimFixado` = the (shorter) end fixed under n.º 23 a), if any. -/
def pagamentoSuspenso (util : Nat → Bool) (n18 : Bool) (fimFixado : Option Instante) (incluida : Bool)
    (c : Contraparte) (pub t : Instante) : Bool :=
  incluida && !(if n18 then c.excluidaN18 else c.excluidaN1) && naJanela util pub t &&
    (match n18, fimFixado with
      | true, some f => decide (t ≤ f)
      | _, _ => true)

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 1 c), n.º 6, n.º 28 a) (vigor 2022-12-10). Secured creditors of the institution
cannot enforce their security at `t`, if the Banco de Portugal so restricted. Under n.º 28 a) the restriction
ends with the suspension of n.º 18: `fimN18` = the end of that suspension, if fixed earlier than the maximum. -/
def garantiaRestringida (util : Nat → Bool) (restricaoDecidida : Bool) (fimN18 : Option Instante)
    (c : Contraparte) (pub t : Instante) : Bool :=
  restricaoDecidida && !c.excluidaN1 && naJanela util pub t &&
    (match fimN18 with | some f => decide (t ≤ f) | none => true)

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 4, n.º 22 (vigor 2022-12-10). Duty to give depositors access to the daily amount
fixed by the Banco de Portugal: when the suspension of payments covers guaranteed deposits. -/
def acessoDiarioDevido (suspensaoPagamentos incluiDepositosGarantidos : Bool) : Bool :=
  suspensaoPagamentos && incluiDepositosGarantidos

/-! ### Early-termination rights -/

/-- Facts of art. 145-AB n.º 1 e) i)-iii) on a contract with a subsidiary. -/
structure ContratoFilial where
  /-- i) obligations guaranteed, performed or otherwise ensured by the institution -/
  asseguradoPelaInstituicao : Bool
  /-- ii) the right is based on the institution's financial situation -/
  fundadoNaSituacaoFinanceira : Bool
  leiEstrangeira : Bool
  /-- ii) the right is based on the institution's entry into liquidation (relevant for foreign-law contracts) -/
  fundadoNaLiquidacao : Bool
  /-- iii) rights, obligations or shares of the institution were transferred -/
  houveTransferencia : Bool
  /-- iii) all the subsidiary's rights and obligations under the contract went, or may go, to the transferee -/
  posicaoFilialTransmissivel : Bool
  /-- iii) the Banco de Portugal otherwise gives adequate protection -/
  protecaoAdequada : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 1 e) i)-iii) (vigor 2022-12-10). Cumulative conditions to suspend
termination rights in a subsidiary's contract; iii) only matters when there was a transfer. -/
def ContratoFilial.suspensivel (c : ContratoFilial) : Bool :=
  c.asseguradoPelaInstituicao &&
    (c.fundadoNaSituacaoFinanceira || (c.leiEstrangeira && c.fundadoNaLiquidacao)) &&
    (!c.houveTransferencia || c.posicaoFilialTransmissivel || c.protecaoAdequada)

/-- What the counterparty relies on to terminate, accelerate, oppose renewal or change conditions. -/
inductive Fundamento
  /-- the exercise of resolution powers by the Banco de Portugal -/
  | exercicioDePoderes
  /-- an act or omission of the institution before the transfer -/
  | atoAnteriorDaInstituicao
  /-- an act or omission of the transferee -/
  | atoDoTransmissario
  /-- another ground of the contract -/
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 11, n.º 12 (vigor 2022-12-10). The exercise of resolution powers is never a ground
for the contractual rights; acts of the institution before the transfer and acts of the transferee remain grounds. -/
def Fundamento.admissivel : Fundamento → Bool
  | .exercicioDePoderes => false
  | _ => true

/-- Position of a counterparty that holds an early-termination right. -/
structure Direito where
  /-- the power of d), e) or n.º 28 b) was exercised for this contract (for e), `ContratoFilial.suspensivel`) -/
  suspensaoDecidida : Bool
  /-- payment, delivery and collateral obligations continue to be performed -/
  obrigacoesCumpridas : Bool
  contraparte : Contraparte
  /-- n.º 7: the Banco de Portugal communicated that the contract is not transferred or not bailed in -/
  comunicacaoN7 : Bool
  /-- the rights and obligations of the contract were transferred to another entity -/
  transferido : Bool
  /-- the measure of art. 145-U n.º 1 was applied to the claims arising from the contract -/
  bailIn : Bool
  fundamento : Fundamento
  deriving DecidableEq, Repr

inductive Situacao
  /-- the contract allows the exercise and arts. 145-AB n.ºs 1, 7-9 do not prevent it -/
  | exercivel
  /-- suspended until the end of the window -/
  | suspenso
  /-- the ground is not admitted -/
  | vedado
  /-- after the window, outside the cases of n.ºs 7, 8 and 9 -/
  | semRegraExpressa
  deriving DecidableEq, Repr

/-- The suspension regime of alíneas d)/e) covers the right at all. -/
def Direito.abrangido (d : Direito) : Bool :=
  d.suspensaoDecidida && d.obrigacoesCumpridas && !d.contraparte.excluidaN1

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 1 d)-e), n.ºs 6-9, n.º 11, n.º 28 b) (vigor 2022-12-10). State of the right, inside
(`janela = true`) or after the suspension window. `n8DuranteSuspensao` selects the reading of n.º 8 under which rights
based on an act of the transferee can be exercised already during the window. -/
def Direito.situacao (n8DuranteSuspensao : Bool) (d : Direito) (janela : Bool) : Situacao :=
  if !d.fundamento.admissivel then .vedado
  else if !d.abrangido then .exercivel
  else if d.comunicacaoN7 then .exercivel
  else if d.transferido then
    if janela && !n8DuranteSuspensao then .suspenso
    else if d.fundamento = .atoDoTransmissario then .exercivel else .vedado
  else if janela then .suspenso
  else if d.bailIn then .semRegraExpressa
  else .exercivel

/-- The readings of n.º 8 differ on whether a right can be exercised only inside the window, for a covered contract that
was transferred without the communication of n.º 7, when the right is based on an act of the transferee. -/
theorem n8_leituras_iff (d : Direito) (j : Bool) :
    (d.situacao true j = .exercivel ∧ d.situacao false j ≠ .exercivel) ↔
      j = true ∧ d.abrangido = true ∧ d.comunicacaoN7 = false ∧ d.transferido = true ∧
        d.fundamento = .atoDoTransmissario := by
  unfold Direito.situacao
  generalize d.abrangido = a
  obtain ⟨_, _, _, c, t, b, f⟩ := d
  cases f <;> cases a <;> cases c <;> cases t <;> cases b <;> cases j <;> simp [Fundamento.admissivel]

/-- n.ºs 7-9 are silent exactly for contracts not transferred, bailed in and not communicated, after the window. -/
theorem semRegra_iff (l : Bool) (d : Direito) (j : Bool) :
    d.situacao l j = .semRegraExpressa ↔
      j = false ∧ d.abrangido = true ∧ d.comunicacaoN7 = false ∧ d.transferido = false ∧ d.bailIn = true ∧
        d.fundamento.admissivel = true := by
  unfold Direito.situacao
  generalize d.abrangido = a
  obtain ⟨_, _, _, c, t, b, f⟩ := d
  cases f <;> cases a <;> cases c <;> cases t <;> cases b <;> cases j <;> cases l <;> simp [Fundamento.admissivel]

/-- If the institution stops performing payment, delivery or collateral obligations, the stay does not protect it. -/
theorem incumprimento_liberta (l : Bool) (d : Direito) (j : Bool) (h : d.obrigacoesCumpridas = false)
    (hf : d.fundamento.admissivel = true) : d.situacao l j = .exercivel := by
  simp [Direito.situacao, Direito.abrangido, h, hf]

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 10 (vigor 2022-12-10). Voting rights of the shares of the institution cannot be
exercised during the resolution period. -/
def votoExercivel (emPeriodoDeResolucao : Bool) : Bool := !emPeriodoDeResolucao

/-! ### Moratorium before resolution (n.ºs 18-29) -/

/-- Conditions of art. 145-AB n.º 18. -/
structure PressupostosN18 where
  /-- the ECB is the supervisor of the institution -/
  bceSupervisor : Bool
  bceConsultado : Bool
  /-- a) declared by the Banco de Portugal as failing or likely to fail (145-E n.º 2 a)) -/
  declaradaInsolvencia : Bool
  /-- b) some measure that avoids insolvency can be taken in a short time (145-E n.º 2 b)) -/
  medidaAlternativaImediata : Bool
  /-- c) needed to avoid further financial deterioration -/
  evitaDeterioracao : Bool
  /-- d) i) needed to assess the requirements of 145-E n.º 2 c) and d) -/
  avaliarRequisitos : Bool
  /-- d) ii) needed to choose the resolution measures or make them effective -/
  determinarMedidas : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 18 (vigor 2022-12-10). The Banco de Portugal may suspend payment and delivery
obligations: a) to d) are cumulative, d) i) and ii) alternative, after consulting the ECB if it is the supervisor. -/
def PressupostosN18.podeSuspender (p : PressupostosN18) : Bool :=
  (!p.bceSupervisor || p.bceConsultado) && p.declaradaInsolvencia && !p.medidaAlternativaImediata &&
    p.evitaDeterioracao && (p.avaliarRequisitos || p.determinarMedidas)

/-- Acts that accompany the suspension of n.º 18. -/
structure DeveresN18 where
  /-- immediate notice to the institution and to the authorities of 145-AT n.º 2 b) to g) -/
  notificarAutoridades : Bool
  /-- prior communication to the CMVM -/
  comunicarCMVM : Bool
  /-- publication of the decision, terms and period by the means of 145-AT n.º 5 -/
  publicar : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AB n.ºs 25-27 (vigor 2022-12-10). Duties of the Banco de Portugal when it uses n.º 18.
`instrumentosEmMercado`: it affects instruments issued by the institution and admitted to a regulated market, MTF or OTF;
`participanteCCPouCSD`: the institution participates in a CCP or central securities depository (reading of
"participante de", whose subject the text leaves unclear). -/
def deveresN18 (antesDaResolucao instrumentosEmMercado participanteCCPouCSD : Bool) : DeveresN18 :=
  { notificarAutoridades := antesDaResolucao
    comunicarCMVM := instrumentosEmMercado || participanteCCPouCSD
    publicar := true }

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 29 (vigor 2022-12-10). Powers of n.º 1 that remain available in a resolution;
`moratoriaPrevia` = n.º 18 was used before for the same institution. -/
def Poder.disponivel (moratoriaPrevia : Bool) : Poder → Bool
  | .suspenderPagamentos | .restringirGarantias | .suspenderVencimento => !moratoriaPrevia
  | _ => true

/-- After a moratorium, the only stay left for the resolution is that of contracts with subsidiaries (alínea e)):
a second suspension of payments, security or contracts with the institution is excluded. -/
theorem so_resta_filial (p : Poder) :
    (p.limite = .fimDoDiaUtilSeguinte ∧ p.disponivel true = true) ↔ p = .suspenderVencimentoFilial := by
  cases p <;> decide

/-! ### Third countries -/

/-- A financial contract of a credit institution, for art. 145-AB n.ºs 30-31. -/
structure ContratoFinanceiro where
  leiDePaisTerceiro : Bool
  novasObrigacoes : Bool
  alteraSubstancialmente : Bool
  /-- gives early-termination rights or enforcement of security that would fall under n.º 1 b)-d), n.º 18 and art. 145-AV
  if the contract were governed by the law of a Member State -/
  direitosAbrangidos : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AB n.ºs 30-31 (vigor 2022-12-10). The contract must contain the clause by which the
counterparty recognises the powers of n.º 1 b)-d) and n.º 18, their effects and art. 145-AV. -/
def ContratoFinanceiro.exigeClausula (c : ContratoFinanceiro) : Bool :=
  c.leiDePaisTerceiro && (c.novasObrigacoes || c.alteraSubstancialmente) && c.direitosAbrangidos

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 32 (vigor 2022-12-10). The powers reach a contract whether or not it has the clause
of n.º 30: they depend only on the powers being otherwise applicable. -/
def poderesAplicaveisAoContrato (poderAplicavel _temClausula : Bool) : Bool := poderAplicavel

/-- Type of a subsidiary established in a third country, for n.º 33. -/
inductive TipoFilial
  | instituicaoCredito | instituicaoFinanceira
  /-- an investment firm, or what would be one if established in Portugal -/
  | empresaInvestimento
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AB n.º 33 (vigor 2022-12-10). The Banco de Portugal may require the Union parent to ensure
that this subsidiary's financial contracts say that the powers used on the parent are no ground to terminate,
suspend, modify, net, novate or enforce security. -/
def podeExigirClausulaNaFilial (empresaMaeNaUniao filialEmPaisTerceiro : Bool) (t : TipoFilial) : Bool :=
  empresaMaeNaUniao && filialEmPaisTerceiro && decide (t ≠ .outra)

inductive EfeitoPaisTerceiro
  /-- the measure is applied -/
  | aplica
  /-- n.º 16: the Banco de Portugal does not apply it to those assets -/
  | naoProcede
  /-- n.º 17: the decision already taken is ineffective for them -/
  | ineficaz
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AB n.ºs 16-17 (vigor 2022-12-10). Rights, obligations or shares located in, or governed by
the law of, a third country, when it is very unlikely that the measure or the powers of art. 145-I take effect there. -/
def efeitoPaisTerceiro (muitoImprovavel decisaoJaTomada : Bool) : EfeitoPaisTerceiro :=
  if !muitoImprovavel then .aplica else if decisaoJaTomada then .ineficaz else .naoProcede

/-! ## 2. Art. 145-AI: subsidiaries of a group -/

/-- What the Banco de Portugal notifies to the group-level authority, the consolidating supervisor and the members of
the resolution college. -/
inductive NotificacaoFilial
  /-- n.º 1: the requirements of 145-E n.º 2 are met, and the measures considered appropriate -/
  | resolucao
  /-- n.º 2: there are grounds to revoke the authorisation, and the effects of the decision -/
  | revogacao
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AI n.ºs 1-2 (vigor 2022-12-10). Notification due for a credit institution with its
head office in Portugal that is a subsidiary of a group. -/
def notificacaoFilial (requisitos145E fundamentosRevogacao : Bool) : Option NotificacaoFilial :=
  if requisitos145E then some .resolucao
  else if fundamentosRevogacao then some .revogacao
  else none

/-- How to count "24 horas": minute to minute; without the hour of the event (Código Civil 279 b)); as one day
(279 d)), i.e. until 24:00 of the next day. -/
inductive LeituraHoras
  | minutoAMinuto | horaExcluida | umDia
  deriving DecidableEq, Repr

/-- Last instant of 24 hours counted from `t`. -/
def fim24h : LeituraHoras → Instante → Instante
  | .minutoAMinuto, t => t + 1440
  | .horaExcluida, t => (t / 60 + 25) * 60
  | .umDia, t => 1440 * (dia t + 2)

/-- The three counts are ordered, and the choice can move the end by up to 24 hours: for a notification at 00:00 the
"24 horas" of n.ºs 4 and 6 become 48. -/
theorem fim24h_leituras (t : Nat) :
    fim24h .minutoAMinuto t ≤ fim24h .horaExcluida t ∧ fim24h .horaExcluida t ≤ fim24h .umDia t ∧
      fim24h .umDia t ≤ fim24h .minutoAMinuto t + 1440 ∧
      (fim24h .umDia t = fim24h .minutoAMinuto t + 1440 ↔ t % 1440 = 0) := by
  simp only [fim24h, dia, Instante]; omega

/-- Opinion of the group-level resolution authority after consulting the college. -/
structure Parecer where
  instante : Instante
  /-- the measures or the revocation make it likely that the requirements of 145-E n.º 2 are met for an institution of the
  group in another Member State -/
  tornaProvavel : Bool
  deriving DecidableEq, Repr

/-- Last instant for the opinion: 24 hours, or the longer period agreed (its last instant, if any). -/
def fimParecer (l : LeituraHoras) (notificacao : Instante) (acordado : Option Instante) : Instante :=
  max (fim24h l notificacao) (acordado.getD 0)

/-- Source: DL 298/1992 [corpo] art. 145-AI n.ºs 3-4 (vigor 2022-12-10). At `t` the Banco de
Portugal can apply the notified measures or revoke the authorisation.

It can do so from a timely opinion that they do not make contagion likely, or, if no opinion was
given in the 24 hours (or longer agreed period) from the notification, once that period has passed.
An opinion from before the notification is not about «as medidas notificadas» and does not count. -/
def podeAvancar (l : LeituraHoras) (notificacao : Instante) (acordado : Option Instante)
    (parecer : Option Parecer) (t : Instante) : Bool :=
  let fim := fimParecer l notificacao acordado
  match parecer with
  | some p =>
    if notificacao ≤ p.instante ∧ p.instante ≤ fim then decide (p.instante ≤ t) && !p.tornaProvavel
    else decide (fim < t)
  | none => decide (fim < t)

/-- An adverse opinion only stops the Banco de Portugal if it arrives in time: after the period, its content is
irrelevant and the situation is that of silence. -/
theorem parecer_tardio (l : LeituraHoras) (n : Instante) (a : Option Instante) (p : Parecer) (t : Instante)
    (h : fimParecer l n a < p.instante) : podeAvancar l n a (some p) t = podeAvancar l n a none t := by
  have : ¬ p.instante ≤ fimParecer l n a := Nat.not_le.2 h
  simp [podeAvancar, this]

/-- An opinion from before the notification, for or against, is the same as silence. -/
theorem parecer_anterior (l : LeituraHoras) (n : Instante) (a : Option Instante) (p : Parecer)
    (t : Instante) (h : p.instante < n) :
    podeAvancar l n a (some p) t = podeAvancar l n a none t := by
  have : ¬ n ≤ p.instante := Nat.not_le.2 h
  simp [podeAvancar, this]

/-- A timely adverse opinion blocks under n.ºs 3-4 at every instant. (The way forward is then the group programme of
n.ºs 6-7, or the reasoned dissent of n.º 9.) -/
theorem parecer_adverso_bloqueia (l : LeituraHoras) (n : Instante) (a : Option Instante) (p : Parecer)
    (t : Instante) (hn : n ≤ p.instante) (h : p.instante ≤ fimParecer l n a)
    (hp : p.tornaProvavel = true) : podeAvancar l n a (some p) t = false := by
  simp [podeAvancar, hn, h, hp]

inductive AtuacaoNivelGrupo
  /-- n.º 6 a): draw up a proposal of group resolution programme and submit it to the college -/
  | proporPrograma
  /-- n.º 6 b): notify that fact to the authority responsible for the institution -/
  | notificarAutoridade
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AI n.ºs 5-6 (vigor 2022-12-10). What the Banco de Portugal, as group-level authority that
received a notification, does after consulting the college and assessing the impact. -/
def atuacaoNivelGrupo (tornamProvavel : Bool) : AtuacaoNivelGrupo :=
  if tornamProvavel then .proporPrograma else .notificarAutoridade

/-- Source: DL 298/1992 [corpo] art. 145-AI n.º 6 a) (vigor 2022-12-10). The proposal is submitted in time: at most 24 hours after
receipt of the notification, extendable (to `prorrogado`) with the consent of the authority that notified. -/
def propostaTempestiva (l : LeituraHoras) (rececao : Instante) (prorrogado : Option Instante)
    (apresentacao : Instante) : Bool :=
  decide (rececao ≤ apresentacao) && decide (apresentacao ≤ fimParecer l rececao prorrogado)

/-- Content of a group resolution programme, art. 145-AI n.º 7. -/
structure ProgramaGrupo where
  /-- a) follows the resolution plans of art. 138-AF -/
  seguePlanos : Bool
  /-- a) the authorities assessed that other measures reach the aims of resolution more effectively -/
  outrasMedidasMaisEficazes : Bool
  /-- b) outlines the measures for the parent or certain entities -/
  medidas : Bool
  /-- c) says how they are coordinated -/
  coordenacao : Bool
  /-- d) financing plan -/
  planoFinanciamento : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AI n.º 7 (vigor 2022-12-10). Required content: departing from the plans is allowed only if
other measures are assessed as more effective. -/
def ProgramaGrupo.regular (p : ProgramaGrupo) : Bool :=
  (p.seguePlanos || p.outrasMedidasMaisEficazes) && p.medidas && p.coordenacao && p.planoFinanciamento

/-- A resolution authority of the college: its Member State and whether it disagrees with the programme. -/
structure Autoridade where
  estado : Nat
  discorda : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AI n.ºs 7, 9-10 (vigor 2022-12-10). States whose entities can be covered by a joint
decision on the programme: those of the authorities that do not disagree. A dissenter (disagreement, or other measures
needed for financial stability) notifies its reasons and the measures it will apply (n.º 9). -/
def estadosAbrangidos (as : List Autoridade) : List Nat :=
  (as.filter fun a => !a.discorda).map (·.estado)

/-- One dissent does not stop the programme for the others, and it keeps only the dissenter's State out. -/
theorem dissenso_nao_bloqueia (a b : Autoridade) (as : List Autoridade) (ha : a ∈ as)
    (h : a.discorda = false) : a.estado ∈ estadosAbrangidos (b :: as) := by
  simp only [estadosAbrangidos, List.mem_map, List.mem_filter]
  exact ⟨a, ⟨List.mem_cons_of_mem _ ha, by simp [h]⟩, rfl⟩

/-- Decisions of art. 145-AI n.º 11. -/
inductive DecisaoPrograma
  /-- n.ºs 7 and 10 -/
  | conjunta
  /-- n.º 9 -/
  | individual
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AI n.º 11 (vigor 2022-12-10). Decisions the Banco de
Portugal recognises as final: the joint ones, and an individual one «quando tomada por outras
autoridades de resolução» of the college. -/
def reconhecidaDefinitiva (d : DecisaoPrograma) (tomadaPorOutrasAutoridades : Bool) : Bool :=
  match d with
  | .conjunta => true
  | .individual => tomadaPorOutrasAutoridades

/-- Source: DL 298/1992 [corpo] art. 145-AI n.º 12 (vigor 2022-12-10). Duty to inform the college fully and regularly: no group
programme is applied and the Banco de Portugal applies measures to a subsidiary. -/
def deveInformarColegio (programaAplicado medidasAFilial : Bool) : Bool :=
  !programaAplicado && medidasAFilial

/-! ## 3. Art. 145-AU: tax regime -/

inductive Operacao
  /-- 145-M: sale of the business -/
  | alienacao
  /-- 145-O: transfer to a bridge institution -/
  | instituicaoTransicao
  /-- 145-S: transfer to an asset management vehicle -/
  | segregacao
  /-- 145-U: bail-in -/
  | recapitalizacaoInterna
  /-- 145-R n.º 1 a)-c), or another transfer of activity by the bridge institution to credit institutions under 145-R n.º 3 -/
  | saidaDaTransicao
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AU n.ºs 1-2, 8 (vigor 1900-01-01). Operations with the CIRC regime of contributions of assets
and the transfer of tax losses. -/
def Operacao.regimeEntradaAtivos : Operacao → Bool
  | .alienacao | .instituicaoTransicao | .saidaDaTransicao => true
  | .segregacao | .recapitalizacaoInterna => false

/-- Source: DL 298/1992 [corpo] art. 145-AU n.º 3, n.º 8 (vigor 1900-01-01). Operations whose transfers of assets have the
exemptions: those of n.º 1, art. 145-S, and the later ones of n.º 8. -/
def Operacao.temIsencoes : Operacao → Bool
  | .segregacao => true
  | o => o.regimeEntradaAtivos

/-- Segregation of assets gets the exemptions but neither the neutral CIRC regime nor the losses, and it is the only
operation in that position. -/
theorem so_isencoes_iff (o : Operacao) :
    (o.temIsencoes = true ∧ o.regimeEntradaAtivos = false) ↔ o = .segregacao := by
  cases o <;> decide

inductive Encargo
  | imt
  /-- stamp duty on the transfer of real estate -/
  | seloImoveis
  /-- stamp duty on the formation, or increase of capital or assets, of the receiving institution -/
  | seloCapital
  /-- stamp duty on anything else -/
  | seloOutro
  /-- emoluments and other legal charges for acts needed to carry out the measures -/
  | emolumentos
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AU n.º 3 a)-c), n.º 4 (vigor 1900-01-01). The charge is exempt: covered operation, listed
charge, and benefit granted by despacho of the member of the Government for finance. -/
def isento (o : Operacao) (e : Encargo) (despacho : Bool) : Bool :=
  o.temIsencoes && decide (e ≠ .seloOutro) && despacho

/-- The request for the benefits. Days are day numbers. -/
structure Requerimento where
  decisaoBdP : Nat
  apresentacao : Nat
  descricaoAtos : Bool
  parecerBdP : Bool
  /-- the operation is subject to notification under Lei 19/2012 -/
  sujeitaAConcorrencia : Bool
  decisaoConcorrencia : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-AU n.º 4, n.º 6 (vigor 1900-01-01). The request of the receiving institution is admissible:
presented to the tax authority in the 90 days from the date of the Banco de Portugal decision, with the description of
the acts, the opinion of the Banco de Portugal and, where due, the decision of the Autoridade da Concorrência. -/
def Requerimento.admissivel (util : Nat → Bool) (r : Requerimento) : Bool :=
  dentroDoPrazo util r.decisaoBdP 90 r.apresentacao && r.descricaoAtos && r.parecerBdP &&
    (!r.sujeitaAConcorrencia || r.decisaoConcorrencia)

/-- If the merger decision must accompany the request when presented and comes after the 90th day (a working day), no
request is admissible: the article itself has no extension for that case. Allowing the document to be joined later,
under general procedural rules, avoids the result. -/
theorem concorrencia_tardia (util : Nat → Bool) (r : Requerimento) (D : Nat)
    (hu : util (r.decisaoBdP + 90) = true) (hD : r.decisaoBdP + 90 < D)
    (hc : r.sujeitaAConcorrencia = true) (hd : r.decisaoConcorrencia = decide (D ≤ r.apresentacao)) :
    r.admissivel util = false := by
  rw [Bool.eq_false_iff]
  intro h
  simp only [Requerimento.admissivel, dentroDoPrazo, Bool.and_eq_true, nenhumUtil_iff, hc, hd,
    Bool.not_true, Bool.false_or, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨_, h1⟩, _⟩, _⟩, h2⟩ := h
  have := h1 (r.decisaoBdP + 90) (Nat.le_refl _) (by omega)
  rw [hu] at this; cases this

/-- Source: DL 298/1992 [corpo] art. 145-AU n.º 7 (vigor 1900-01-01). Refund of taxes and charges proven to have been borne on an act
that preceded the despacho: request in the 90 days from the notification of the despacho. -/
def reembolso (util : Nat → Bool) (ato despacho notificacao pedido : Nat) (comprovado : Bool) : Bool :=
  decide (ato < despacho) && comprovado && dentroDoPrazo util notificacao 90 pedido

/-- Tax period `q` can absorb losses of period `p`, if the CIRC gives a carry-forward of `some n` periods or, as now,
sets none (`none`). -/
def dentroDoReporte : Option Nat → Nat → Nat → Prop
  | none, p, q => p < q
  | some n, p, q => p < q ∧ q ≤ p + n

/-- Period set by CIRC (Lei 2/2014 [anexo]) 52 n.º 1 in force since 2023-01-01, the text to which 145-AU n.º 2 refers:
"são deduzidos aos lucros tributáveis, havendo-os, de um ou mais dos períodos de tributação posteriores". -/
def reporteEmVigor : Option Nat := none

/-- Deduction by the receiving institution in one tax period. -/
structure DeducaoPrejuizos where
  operacao : Operacao
  /-- period to which the losses refer, and period of the deduction -/
  periodoPrejuizo : Nat
  periodoDeducao : Nat
  /-- losses of the institution under resolution not yet used, by it or after the transfer -/
  porUtilizar : Cents
  lucroTributavel : Cents
  /-- other losses deducted by the receiving institution in the same period -/
  outrasDeducoes : Cents
  /-- n.º 5: annual limit in the despacho, if any -/
  limiteDespacho : Option Cents
  despacho : Bool
  /-- CIRC 52 n.º 3: taxable profit assessed by indirect methods -/
  metodosIndiretos : Bool
  /-- the other conditions of CIRC 52 (n.ºs 5, 7-9) hold -/
  outrasCondicoes52 : Bool

/-- Source: DL 298/1992 [corpo] art. 145-AU n.ºs 2, 5 (vigor 1900-01-01). `d` cents of transferred losses can be deducted: within the
carry-forward period counted from the period of the losses, and on the terms of CIRC art. 52 (total deductions up to
65 % of the taxable profit of the period), and within the annual limit of the despacho. -/
def DeducaoPrejuizos.admissivel (reporte : Option Nat) (x : DeducaoPrejuizos) (d : Cents) : Prop :=
  x.operacao.regimeEntradaAtivos = true ∧ x.despacho = true ∧ x.metodosIndiretos = false ∧
    x.outrasCondicoes52 = true ∧
    dentroDoReporte reporte x.periodoPrejuizo x.periodoDeducao ∧ 0 ≤ d ∧ d ≤ x.porUtilizar ∧
    scaled (d + x.outrasDeducoes) 100000 ≤ scaled (max x.lucroTributavel 0) 65000 ∧
    ∀ lim, x.limiteDespacho = some lim → d ≤ lim

/-- A limit of `n` periods and no limit differ exactly from period `p + n + 1` on. -/
theorem reporte_diverge_iff (n p q : Nat) :
    (dentroDoReporte none p q ∧ ¬ dentroDoReporte (some n) p q) ↔ p + n < q := by
  simp only [dentroDoReporte]; omega

/-- With the present art. 52 n.º 1 of the CIRC, "até ao fim do período referido no n.º 1 do mesmo artigo" excludes nothing:
a deduction admissible in one period stays admissible, on the same figures, in every later one, whereas any limit
of `n` periods would end it. -/
theorem prejuizos_remissao_sem_prazo (x : DeducaoPrejuizos) (d : Cents)
    (h : x.admissivel reporteEmVigor d) :
    (∀ k, ({ x with periodoDeducao := x.periodoDeducao + k }).admissivel reporteEmVigor d) ∧
      ∀ n, ¬ ({ x with periodoDeducao := x.periodoDeducao + n }).admissivel (some n) d := by
  obtain ⟨h1, h2, h3, h4, h5, h6⟩ := h
  have h5' : x.periodoPrejuizo < x.periodoDeducao := h5
  constructor
  · intro k
    refine ⟨h1, h2, h3, h4, ?_, h6⟩
    show x.periodoPrejuizo < x.periodoDeducao + k
    omega
  · rintro n ⟨_, _, _, _, h7, _⟩
    have : x.periodoDeducao + n ≤ x.periodoPrejuizo + n := h7.2
    omega

/-! ## 4. Art. 147: stay of enforcement, limitation periods -/

/-- An enforcement proceeding. -/
structure Execucao where
  contraInstituicao : Bool
  /-- it reaches assets of the institution -/
  abrangeBens : Bool
  fiscal : Bool
  /-- it seeks payment of claims with preference or privilege -/
  creditoPrivilegiado : Bool
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 147 n.º 1 (vigor 1900-01-01). The proceeding is suspended on date `t`: a resolution measure adopted on
`adocao` still lasts (`fimMedida` = its end, if it has ended) and no more than one year has passed. Tax enforcement and
privileged claims are not excepted ("incluindo as fiscais", "sem exceção"), so those two fields have no effect. -/
def Execucao.suspensa (e : Execucao) (adocao : Date) (fimMedida : Option Date) (t : Date) : Bool :=
  (e.contraInstituicao || e.abrangeBens) && decide (adocao ≤ t) &&
    (match fimMedida with | some f => decide (t ≤ f) | none => true) && decide (t ≤ addYears adocao 1)

/-- After one year enforcement resumes even if the measure continues, while the prudential waiver and the closure of
premises of art. 145-AB n.º 1 a) and f) can last for two. -/
theorem execucao_retoma (e : Execucao) (a : Date) (f : Option Date) (t : Date) (h : addYears a 1 < t) :
    e.suspensa a f t = false := by
  have h' : ¬ t ≤ addYears a 1 := Nat.not_le.2 h
  simp [Execucao.suspensa, h']

/-- When the interrupted period starts again. In the second reading, a period that begins while the
measure lasts runs only from its end. -/
inductive LeituraInterrupcao
  /-- on adoption of the measure (Código Civil 326 n.º 1) -/
  | desdeAdocao
  /-- when the measure ends ("enquanto ela durar") -/
  | desdeFimDaMedida
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 147 n.º 1 (vigor 1900-01-01). End of a limitation or lapse
period of `anos` years, counted from `inicio`, that the institution could invoke.

If still running when the measure is adopted it is interrupted, so the time elapsed is lost and the
whole period runs again; if already complete it is not affected. An end, before or after the
interruption, is passed from a Sunday or holiday. -/
def fimPrescricao (l : LeituraInterrupcao) (inicio : Date) (anos : Nat)
    (adocao fimMedida : Date) : Date :=
  let fim := addYears inicio anos
  passaFim (match l with
    | .desdeAdocao =>
      if inicio ≤ adocao ∧ adocao ≤ passaFim fim then addYears adocao anos else fim
    | .desdeFimDaMedida =>
      if inicio ≤ fimMedida ∧ adocao ≤ passaFim fim then addYears fimMedida anos else fim)

/-- Periods already complete when the measure is adopted are not revived, on either reading. -/
theorem prescricao_consumada (l : LeituraInterrupcao) (i : Date) (n : Nat) (a f : Date)
    (h : passaFim (addYears i n) < a) : fimPrescricao l i n a f = passaFim (addYears i n) := by
  have h' : ¬ a ≤ passaFim (addYears i n) := Nat.not_le.2 h
  cases l <;> simp [fimPrescricao, h']

/-- Three years from 1 March 2023 end on Sunday, 1 March 2026: a measure adopted on Monday, the
2nd, still interrupts them, and one adopted on the 3rd does not. -/
example : fimPrescricao .desdeAdocao ⟨2023, 3, 1⟩ 3 ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ = ⟨2029, 3, 2⟩ ∧
    fimPrescricao .desdeAdocao ⟨2023, 3, 1⟩ 3 ⟨2026, 3, 3⟩ ⟨2026, 3, 3⟩ = ⟨2026, 3, 2⟩ := by
  decide +kernel

/-- Source: DL 298/1992 [corpo] art. 147 n.º 2 (vigor 1900-01-01). Other court proceedings are not stayed by law: the Banco de
Portugal may ask for a suspension, for an adequate time, if the institution is a party and it is needed for the
effective application of the measure. -/
def podePedirSuspensaoProcesso (instituicaoParte necessarioParaMedida : Bool) : Bool :=
  instituicaoParte && necessarioParaMedida

/-! ## 5. Art. 152-A: investment firms -/

inductive Supervisor
  | cmvm | bancoDePortugal
  deriving DecidableEq, Repr

inductive Materia
  /-- título VIII, capítulo II: corrective intervention -/
  | intervencaoCorretiva
  /-- título VII-B: resolution planning -/
  | planeamentoResolucao
  /-- título VIII, capítulo III: resolution -/
  | resolucao
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 152-A n.º 1, n.º 4 (vigor 2012-12-10). Competent authority for the investment firms of art. 152
n.º 1. -/
def autoridadeEmpresaInvestimento : Materia → Supervisor
  | .intervencaoCorretiva => .cmvm
  | .planeamentoResolucao | .resolucao => .bancoDePortugal

/-- Source: DL 298/1992 [corpo] art. 152-A n.º 5 (vigor 2012-12-10). The substitutions of n.º 5 apply to firms outside art. 1 n.ºs 2 and 5 of
Regulation (EU) 2019/2033. -/
def substituicoesAplicaveis (abrangidaN2 abrangidaN5 : Bool) : Bool := !abrangidaN2 && !abrangidaN5

/-- Source: DL 298/1992 [corpo] art. 152-A n.º 5 a) (vigor 2012-12-10). The total own-funds requirement of art. 92 n.º 1 c) of Regulation
575/2013 reads as the requirement `d` of art. 11 n.º 1 of Regulation 2019/2033. -/
def requisitoFundosProprios (d : Cents) : Cents := d

/-- Source: DL 298/1992 [corpo] art. 152-A n.º 5 b) (vigor 2012-12-10). Ten times the total risk exposure amount, which reads as
`12,5 × d` (kept as an integer). -/
def exposicaoTotal_x10 (d : Cents) : Int := 125 * d

/-- Source: DL 298/1992 [corpo] art. 152-A n.º 5 c) (vigor 2012-12-10). The additional own-funds requirement reads as the one fixed under
the Regime das Empresas de Investimento. -/
def requisitoAdicional (regimeEmpresasInvestimento : Cents) : Cents := regimeEmpresasInvestimento

/-- Alíneas a) and b) fit together for one capital ratio only: a requirement of `r` of the exposure gives back `d`
exactly when `r` is 8 %. -/
theorem substituicoes_coerentes_iff (d r : Int) (hd : 0 < d) :
    scaled (exposicaoTotal_x10 d) r = 10 * scaled (requisitoFundosProprios d) 100000 ↔ r = 8000 := by
  unfold scaled exposicaoTotal_x10 requisitoFundosProprios
  have e1 : (125 : Int) * d * r = 125 * (d * r) := Int.mul_assoc _ _ _
  constructor
  · intro h
    have h2 : d * r = d * 8000 := by omega
    exact Int.eq_of_mul_eq_mul_left (by omega) h2
  · rintro rfl; omega

/-- A provision of the RGICSF under which the Banco de Portugal acts: article, number and alínea ("" if none). -/
structure Norma where
  artigo : String
  numero : Nat
  alinea : String := ""
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 152-A n.º 6 a) (vigor 2012-12-10). Competences that need prior
consultation of the CMVM. An entry without alínea covers the whole number. -/
def normasConsultaPrevia : List Norma :=
  [⟨"138-AE", 1, ""⟩, ⟨"138-AF", 1, "b"⟩, ⟨"138-AJ", 1, ""⟩, ⟨"138-AJ", 2, ""⟩, ⟨"138-AK", 1, ""⟩,
   ⟨"138-AK", 5, ""⟩, ⟨"138-AK", 6, ""⟩, ⟨"138-AL", 1, ""⟩, ⟨"138-AL", 3, ""⟩, ⟨"138-AL", 10, ""⟩,
   ⟨"138-AM", 4, ""⟩, ⟨"138-AM", 6, ""⟩, ⟨"138-AS", 1, ""⟩, ⟨"138-AV", 5, "b"⟩, ⟨"138-AV", 8, ""⟩,
   ⟨"138-AW", 3, ""⟩, ⟨"138-AZ", 6, ""⟩, ⟨"138-BA", 1, ""⟩, ⟨"138-BC", 2, ""⟩, ⟨"138-BD", 5, "b"⟩,
   ⟨"138-BE", 1, "d"⟩, ⟨"138-BE", 2, "d"⟩, ⟨"145-W", 9, ""⟩, ⟨"145-W", 10, ""⟩, ⟨"145-AB", 18, ""⟩]

/-- `lista` covers `alvo`: the same article and number, and the alínea when the list has one. -/
def Norma.abrange (lista alvo : Norma) : Bool :=
  lista.artigo == alvo.artigo && lista.numero == alvo.numero &&
    (lista.alinea == "" || lista.alinea == alvo.alinea)

inductive Consulta
  /-- the Banco de Portugal must consult the CMVM first -/
  | obrigatoria
  /-- it may do so -/
  | facultativa
  /-- each consults the other -/
  | mutua
  | semPrevisao
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 152-A n.ºs 6-7, 12 (vigor 2012-12-10). Consultation between the Banco de Portugal and the CMVM when a
competence is exercised for an investment firm; art. 145-AJ n.º 1 only if there is a resolution college. -/
def consultaCMVM (n : Norma) (colegioResolucao : Bool) : Consulta :=
  if normasConsultaPrevia.any (·.abrange n) then .obrigatoria
  else if n.artigo = "145-AJ" ∧ n.numero = 1 ∧ colegioResolucao then .obrigatoria
  else if n.artigo = "138-AI" ∧ n.numero = 1 then .facultativa
  else if n.artigo = "138-BQ" then .mutua
  else .semPrevisao

/-- An alínea of a number listed as a whole needs the consultation; where the list names one alínea,
the others do not. -/
theorem consulta_por_alinea :
    consultaCMVM ⟨"138-AS", 1, "b"⟩ false = .obrigatoria ∧
      consultaCMVM ⟨"145-AB", 18, "a"⟩ false = .obrigatoria ∧
      consultaCMVM ⟨"138-AV", 5, "b"⟩ false = .obrigatoria ∧
      consultaCMVM ⟨"138-AV", 5, "a"⟩ false = .semPrevisao := by
  decide

/-- Source: DL 298/1992 [corpo] art. 152-A n.º 8 (vigor 2012-12-10). On day `t` the Banco de
Portugal can declare an investment firm failing or likely to fail (145-E n.º 2 a)).

The CMVM received the communication of its intention on day `rececao`, the three days are over and
the CMVM did not make the declaration by their end (`cmvm` = day of its declaration, if any; one
from before the communication counts). -/
def bancoPodeDeclarar (util : Nat → Bool) (rececao : Nat) (cmvm : Option Nat) (t : Nat) : Bool :=
  decide (rececao ≤ t) && !dentroDoPrazo util rececao 3 t &&
    (match cmvm with | some c => !nenhumUtil util (rececao + 3) c | none => true)

/-- The Banco de Portugal can never declare before the fourth day after the day of receipt. -/
theorem banco_espera (util : Nat → Bool) (r : Nat) (c : Option Nat) (t : Nat)
    (h : bancoPodeDeclarar util r c t = true) : r + 4 ≤ t := by
  simp only [bancoPodeDeclarar, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h
  obtain ⟨⟨h1, h2⟩, _⟩ := h
  apply Classical.byContradiction
  intro h3
  have : dentroDoPrazo util r 3 t = true := by
    simp only [dentroDoPrazo, Bool.and_eq_true, decide_eq_true_eq, nenhumUtil_iff]
    exact ⟨h1, fun d h4 h5 => by omega⟩
  rw [this] at h2; cases h2

/-- If the CMVM declares by the end of the three days, the Banco de Portugal can never do so. Hence
a reading of art. 145-E n.º 2 a) that asked for a declaration by the Banco itself would make
resolution impossible precisely when the supervisor of the firm finds it failing; the declaration of
the CMVM must count. -/
theorem declaracao_leitura_literal (util : Nat → Bool) (r c : Nat)
    (h : nenhumUtil util (r + 3) c = true) :
    ∀ t, bancoPodeDeclarar util r (some c) t = false := by
  intro t; simp [bancoPodeDeclarar, h]

/-! ## 6. Art. 153-E: Fundo de Resolução -/

/-- Who appoints each member of the comissão diretiva. -/
inductive Designacao
  | bancoDePortugal | financas
  /-- agreement of both -/
  | acordo
  deriving DecidableEq, Repr

/-- A member: `presidente` is the member of the board of the Banco de Portugal. -/
inductive Membro
  | presidente | vogalFinancas | vogalAcordo
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 153-E n.º 1 (vigor 2014-11-23). Composition of the comissão diretiva and who appoints each of its
three members. The chair is a member of the board of directors of the Banco de Portugal. -/
def Membro.designadoPor : Membro → Designacao
  | .presidente => .bancoDePortugal
  | .vogalFinancas => .financas
  | .vogalAcordo => .acordo

/-- Votes at a meeting: `none` = absent, `some true` = in favour. Guests (n.º 6) and the advisory council (n.º 7) do not
vote. -/
abbrev Reuniao := Membro → Option Bool

/-- Number of members whose vote is `v`. -/
def votos (r : Reuniao) (v : Option Bool) : Nat :=
  (if r .presidente = v then 1 else 0) + (if r .vogalFinancas = v then 1 else 0) +
    (if r .vogalAcordo = v then 1 else 0)

/-- Source: DL 298/1992 [corpo] art. 153-E n.º 2 (vigor 2014-11-23). A proposal is approved: majority of the votes of the members
present, the chair having the casting vote in a tie. -/
def aprovada (r : Reuniao) : Bool :=
  decide (votos r (some false) < votos r (some true)) ||
    (decide (votos r (some true) = votos r (some false)) && decide (r .presidente = some true))

/-- With the chair and one other member present (the quorum of CPA 29 n.º 4), the chair alone decides. -/
theorem presidente_decide_a_dois (r : Reuniao) (v w : Bool) (hp : r .presidente = some v)
    (h : (r .vogalFinancas = some w ∧ r .vogalAcordo = none) ∨
      (r .vogalFinancas = none ∧ r .vogalAcordo = some w)) : aprovada r = v := by
  rcases h with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> simp only [aprovada, votos, hp, h1, h2] <;>
    cases v <;> cases w <;> decide

/-- With all three present the casting vote is never used: the chair loses when the other two agree against. -/
theorem tres_presentes_sem_empate (r : Reuniao) (p a b : Bool) (hp : r .presidente = some p)
    (ha : r .vogalFinancas = some a) (hb : r .vogalAcordo = some b) :
    votos r (some true) ≠ votos r (some false) ∧ (a = b → aprovada r = a) := by
  simp only [aprovada, votos, hp, ha, hb]; cases p <;> cases a <;> cases b <;> decide

/-- Source: DL 298/1992 [corpo] art. 153-E n.º 3 (vigor 2014-11-23). The Fundo is bound by the signature of two members of the comissão
diretiva, whichever they are. -/
def fundoObrigado (assina : Membro → Bool) : Bool :=
  decide (2 ≤ (assina .presidente).toNat + (assina .vogalFinancas).toNat + (assina .vogalAcordo).toNat)

/-- Source: DL 298/1992 [corpo] art. 153-E n.º 4 (vigor 2014-11-23). End of the `k`-th consecutive term: three years each, at most
four terms in all ("renováveis até ao máximo de quatro mandatos"), hence at most three renewals. -/
def fimMandato (inicio : Date) (k : Nat) : Option Date :=
  if 1 ≤ k ∧ k ≤ 4 then some (addYears inicio (3 * k)) else none

/-- Source: DL 298/1992 [corpo] art. 153-E n.º 4 (vigor 2014-11-23). A member may hold other functions, public or private, only if
authorised in the act of appointment. -/
def podeAcumular (autorizadoNaNomeacao : Bool) : Bool := autorizadoNaNomeacao

/-- Source: DL 298/1992 [corpo] art. 153-E n.ºs 5, 9 (vigor 2014-11-23). Pay for the functions in the comissão diretiva and in the conselho
consultivo: none. -/
def remuneracao : Cents := 0

end Law.Acts.DL_298_1992.P008
