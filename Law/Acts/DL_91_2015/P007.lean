import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 91/2015 (merger of EP, S. A. into REFER, E. P. E., creating IP, S. A.): creditor opposition, transitional
# mandates, restructuring period, and the IP statutes (anexo I) on organs, quorums and mandates

## Articles formalized
* [decreto] 3 (creditors' judicial opposition to the merger: eligibility, 15-day prior request, 30-day window,
  no suspensive effect, preference of the judged credit).
* [decreto] 20 n.º 4 (current board members carry over, mandate ending 2017-12-31).
* [decreto] 21 (restructuring status until 2017-12-31; early retirement of transitional staff).
* [anexo] 9 n.º 1 c) and 13 n.º 1 k) (split of competence over assets at 10 % of share capital).
* [anexo] 10 (mesa: three members, three-year renewable term, holdover).
* [anexo] 11 (annual meeting, who may request one, 21-day notice by registered letter or e-mail with read receipt).
* [anexo] 16 and 22 (meeting frequency, quorum of a majority of members in office, casting vote only in the
  executive board, no postal or proxy votes).
* [anexo] 25 (three-year mandates counted with the election year and ending 31 December; at most four successive
  mandates; holdover; replacements complete the running mandate).

## Modelling choices and readings
* Publication date 2015-05-29 is taken from the DB header of the act ("Série I de 2015-05-29"). Day periods are
  counted with `Date.toDays`, and the last day is trigger + n.
* Art. 3 n.º 2: the end of the period to sue passes from a Sunday, a holiday or the judicial
  holidays (Código Civil, arts. 279 e) and 296). The 30th day, 28 June 2015, was a Sunday, so the
  last day was the 29th. The other reading: the application may be filed during the judicial
  holidays, so they are not equated to Sundays.
* Art. 3 n.º 1 "há pelo menos 15 dias": the request must precede the filing by at least 15 days. Together with the
  end of the 30 days of n.º 2, any admissible request was made by publication + 16 days
  (`pedido_ate_dia_16`).
* "Prejuízo" (n.º 2), "garantia adequada" (n.º 1), the conditions of the Estatuto de Aposentação (21 n.º 2) are
  `Bool` inputs. The merger date (art. 3 n.º 4) is a parameter.
* Arts. 16 and 22 state only the quorum; the voting rule is read as a simple majority of votes cast, which the casting
  vote in 16 n.º 2 presupposes. Under 22 a tie therefore fails (`cgs_empate_falha`).
* Art. 25 n.º 1 "três anos, incluindo o ano da respetiva eleição": the mandate ends 31 December of election year + 2.
  Art. 20 n.º 4 (end 2017-12-31) agrees with that count for the publication year 2015 (`art20_coerente_art25`).
* Art. 25 n.º 2 "sem prejuízo das regras especiais": an optional special limit replaces 4.
* 9 n.º 1 c) "superior a 10 %" and 13 n.º 1 k) "até 10 %" partition all values: exactly one organ is competent
  (`competencia_particao`); the 10 % point itself belongs to the executive board.

## Notes (not findings)
* Art. 10 n.º 1 gives the mesa a "período de três anos"; art. 25 n.º 1 fixes how such terms are counted, so they agree.
* Art. 20 n.º 4 and art. 21 n.º 1 are spent since 2017-12-31; they are encoded because the date rule is exact.

## Findings
None.

## Left out
Art. 20 n.ºs 1-3 (delegation of rail competences, definition of infrastructure, tax regime by reference), the
remaining competence lists of anexo 9 and 13 (organisational), and 9 n.º 2 (reference to DL 133/2013).
-/

namespace Law.Acts.DL_91_2015.P007
open Law
open Law.Prazos (ateFimEmJuizo ccEndJuizo calendario passaFimEmJuizo)

/-! ## Art. 3: creditors' opposition -/

/-- Source: DL 91/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Publication date of the decree-law, the reference date of art. 3. -/
def publicacao : Date := ⟨2015, 5, 29⟩

/-- A creditor's opposition to the merger. -/
structure Oposicao where
  dataCredito : Date        -- date the credit arose
  dataPedido : Date         -- date of the request for payment or adequate guarantee
  pedidoAtendido : Bool     -- whether the company satisfied the request
  dataPropositura : Date    -- date the judicial opposition is filed
  fundamentoPrejuizo : Bool -- grounded on prejudice to the realisation of the creditor's rights
  deriving Repr

/-- Source: DL 91/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Standing: credit earlier than publication, and a request for payment or guarantee made at least 15 days before, unanswered. -/
def legitimidade (o : Oposicao) : Bool :=
  decide (o.dataCredito < publicacao) && !o.pedidoAtendido &&
  decide (o.dataPedido.toDays + 15 ≤ o.dataPropositura.toDays)

/-- Source: DL 91/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Admissible opposition: standing, prejudice as the only ground, filed within 30 days of publication. -/
def oposicaoAdmissivel (o : Oposicao) : Bool :=
  legitimidade o && o.fundamentoPrejuizo &&
  ateFimEmJuizo (publicacao.addDays 30) o.dataPropositura

/-- Source: DL 91/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). The opposition never suspends the merger; if the creditor wins, IP, S. A. answers as the final judgment states. -/
structure EfeitosOposicao where
  suspendeFusao : Bool
  ipResponsavel : Bool

/-- Source: DL 91/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Effects given the outcome of the final judgment. -/
def efeitos (procedente : Bool) : EfeitosOposicao :=
  { suspendeFusao := false, ipResponsavel := procedente }

/-- A credit competing with the one awarded on opposition. -/
structure Credito where
  natureza : Nat
  constituicao : Date
  deriving Repr

/-- Source: DL 91/2015 [decreto] art. 3 n.º 4 (vigor 1900-01-01). A credit whose payment by IP was ordered on opposition is preferred over credits of the same nature constituted after the merger. -/
def preferido (julgado : Credito) (outro : Credito) (dataFusao : Date) : Bool :=
  julgado.natureza == outro.natureza && decide (dataFusao < outro.constituicao)

/-- The 30th day is a Sunday, and the last day for filing is Monday. -/
example : publicacao.addDays 30 = ⟨2015, 6, 28⟩ ∧
    passaFimEmJuizo (publicacao.addDays 30) = ⟨2015, 6, 29⟩ := by decide +kernel

example : [⟨2015, 6, 29⟩, ⟨2015, 6, 30⟩].map (fun d =>
    oposicaoAdmissivel ⟨⟨2015, 1, 5⟩, ⟨2015, 6, 1⟩, false, d, true⟩) = [true, false] := by
  decide +kernel

/-- Any admissible opposition rests on a request made at most 16 days after publication. -/
theorem pedido_ate_dia_16 (o : Oposicao) (h : oposicaoAdmissivel o = true) :
    o.dataPedido.toDays ≤ publicacao.toDays + 16 := by
  have hf : ccEndJuizo calendario (publicacao.addDays 30).toDays 0 = publicacao.toDays + 31 := by
    decide +kernel
  simp [oposicaoAdmissivel, legitimidade, ateFimEmJuizo, hf] at h
  omega

/-- A request made on day 17 after publication can never ground an admissible opposition. -/
theorem pedido_tardio_inutil (o : Oposicao) (h : publicacao.toDays + 16 < o.dataPedido.toDays) :
    oposicaoAdmissivel o = false := by
  cases hh : oposicaoAdmissivel o
  · rfl
  · have := pedido_ate_dia_16 o hh
    omega

/-- Even a winning opposition does not suspend the merger. -/
theorem nunca_suspende (p : Bool) : (efeitos p).suspendeFusao = false := rfl

/-- Credits constituted on or before the merger date are not outranked under n.º 4. -/
theorem anteriores_nao_preteridos (j c : Credito) (f : Date) (h : ¬ f < c.constituicao) :
    preferido j c f = false := by
  simp [preferido, h]

/-! ## Arts. 20 n.º 4, 21 and anexo 25: mandates and transitional periods -/

/-- Source: DL 91/2015 [anexo] art. 25 n.º 1 (vigor 1900-01-01). A mandate lasts three years counting the election year and ends on 31 December of the third. -/
def fimMandato (anoEleicao : Nat) : Date := ⟨anoEleicao + 2, 12, 31⟩

/-- Source: DL 91/2015 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Carried-over board members: three-year mandate ending 31 December 2017. -/
def fimMandatoTransitorio : Date := ⟨2017, 12, 31⟩

/-- The transitional end date is the art. 25 end for an election in the publication year. -/
theorem art20_coerente_art25 : fimMandatoTransitorio = fimMandato publicacao.y := by decide

/-- Source: DL 91/2015 [anexo] art. 25 n.º 2 (vigor 1900-01-01). At most four successive mandates, unless a special rule of law or profession sets another limit. -/
def podeSerReeleito (mandatosSucessivosJaExercidos : Nat) (limiteEspecial : Option Nat := none) : Bool :=
  decide (mandatosSucessivosJaExercidos + 1 ≤ limiteEspecial.getD 4)

/-- Source: DL 91/2015 [anexo] art. 25 n.º 3 (vigor 1900-01-01). Members stay in office after the end of their mandate until new organs are elected. -/
def emFuncoes (inicio fim : Date) (eleicaoSucessores : Option Date) (d : Date) : Bool :=
  decide (inicio ≤ d) &&
  (decide (d ≤ fim) || match eleicaoSucessores with
    | none => true
    | some e => decide (d < e))

/-- Source: DL 91/2015 [anexo] art. 25 n.º 4 (vigor 1900-01-01). A member elected to fill a vacancy completes the running mandate: same end date. -/
def fimMandatoSubstituto (anoEleicaoOrgao : Nat) (_anoSubstituicao : Nat) : Date :=
  fimMandato anoEleicaoOrgao

/-- With no special rule, at most four successive mandates in total. -/
theorem maximo_quatro (k : Nat) : podeSerReeleito k = true ↔ k ≤ 3 := by
  simp [podeSerReeleito] <;> omega

/-- Without the election of successors, a member is in office on every day after the start. -/
theorem sem_vacatura (i f d : Date) (h : i ≤ d) : emFuncoes i f none d = true := by
  simp [emFuncoes, h]

/-- Source: DL 91/2015 [decreto] art. 21 n.º 1 (vigor 1900-01-01). IP, S. A. is in restructuring (DL 220/2006 art. 10 n.º 2 d)) until 31 December 2017. -/
def emReestruturacao (d : Date) : Bool := decide (d ≤ ⟨2017, 12, 31⟩)

/-- The restructuring period and the carried-over mandates end on the same day. -/
theorem reestruturacao_e_mandato (d : Date) :
    emReestruturacao d = decide (d ≤ fimMandatoTransitorio) := rfl

/-- Source: DL 91/2015 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Early retirement for transitional staff: agreement ending the public employment relation with IP and age and service conditions of the Estatuto de Aposentação. -/
def acessoAposentacaoAntecipada (quadroTransitorio acordoCessacao condicoesEA : Bool) : Bool :=
  quadroTransitorio && acordoCessacao && condicoesEA

/-- Source: DL 91/2015 [decreto] art. 21 n.º 2 (vigor 1900-01-01). The worker must keep working until the retirement request is granted. -/
def deveManterFuncoes (elegivel : Bool) (deferimento : Option Date) (d : Date) : Bool :=
  elegivel && match deferimento with
    | none => true
    | some e => decide (d < e)

/-! ## Anexo 9 n.º 1 c) and 13 n.º 1 k): competence over assets -/

inductive Orgao | assembleiaGeral | conselhoAdministracaoExecutivo
  deriving DecidableEq, Repr

/-- Source: DL 91/2015 [anexo] art. 9 n.º 1 c) (vigor 1900-01-01). The general meeting decides on acquiring, disposing of or encumbering assets worth more than 10 % of share capital. -/
def competenteAG (valor capital : Int) : Bool := decide (10 * valor > capital)

/-- Source: DL 91/2015 [anexo] art. 13 n.º 1 k) (vigor 1900-01-01). The executive board decides on such operations up to 10 % of share capital. -/
def competenteCAE (valor capital : Int) : Bool := decide (10 * valor ≤ capital)

/-- Exactly one organ is competent for every value: no gap, no overlap. -/
theorem competencia_particao (v c : Int) : competenteAG v c = !competenteCAE v c := by
  simp only [competenteAG, competenteCAE]
  by_cases h : 10 * v ≤ c
  · simp [h] <;> omega
  · simp [h] <;> omega

/-! ## Anexo 10 and 11: general meeting -/

/-- Source: DL 91/2015 [anexo] art. 10 n.º 1 (vigor 1900-01-01). The mesa has a president, a vice-president and a secretary, elected for a renewable three-year term. -/
def membrosMesa : Nat := 3

/-- Source: DL 91/2015 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Term of the mesa in years (counted as in art. 25 n.º 1). -/
def mandatoMesaAnos : Nat := 3

/-- Source: DL 91/2015 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Mesa members stay in office until their replacements are elected (same holdover rule as art. 25 n.º 3). -/
def mesaEmFuncoes (inicio fim : Date) (eleicaoSubstitutos : Option Date) (d : Date) : Bool :=
  emFuncoes inicio fim eleicaoSubstitutos d

inductive Requerente | conselhoAdministracaoExecutivo | conselhoGeralSupervisao | acionistas | outro
  deriving DecidableEq, Repr

inductive MeioConvocacao | cartaRegistada | emailComReciboLeitura | outro
  deriving DecidableEq, Repr

/-- Source: DL 91/2015 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Besides the annual meeting, the general meeting is convened at the request of the executive board, the supervisory board or the shareholders. -/
def requerenteLegitimo : Requerente → Bool
  | .outro => false
  | _ => true

/-- Source: DL 91/2015 [anexo] art. 11 n.º 1 (vigor 1900-01-01). At least one meeting per calendar year. -/
def reunioesAnuaisSuficientes (reunioesNoAno : Nat) : Bool := decide (1 ≤ reunioesNoAno)

/-- Source: DL 91/2015 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Valid notice: at least 21 days before, by registered letter or e-mail with read receipt, stating the agenda. -/
def convocatoriaValida (dataConvocatoria dataReuniao : Date) (meio : MeioConvocacao)
    (indicaAssuntos : Bool) : Bool :=
  decide (dataConvocatoria.toDays + 21 ≤ dataReuniao.toDays) &&
  (meio == .cartaRegistada || meio == .emailComReciboLeitura) && indicaAssuntos

/-! ## Anexo 16 and 22: board deliberations -/

/-- Votes at a meeting; only members present vote (no postal or proxy votes). -/
structure Reuniao where
  emExercicio : Nat
  presentes : Nat
  aFavor : Nat
  contra : Nat
  presidenteAFavor : Bool
  deriving Repr

/-- Source: DL 91/2015 [anexo] art. 16 n.º 3 (vigor 1900-01-01). No vote by correspondence or proxy: votes cast cannot exceed members present. -/
def votosValidos (r : Reuniao) : Bool := decide (r.aFavor + r.contra ≤ r.presentes)

/-- Source: DL 91/2015 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Quorum: a majority of the members in office present. -/
def quorum (r : Reuniao) : Bool := decide (2 * r.presentes > r.emExercicio)

/-- Source: DL 91/2015 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Executive board: quorum, majority of votes cast, president (or vice-president substituting) has the casting vote. -/
def aprovadaCAE (r : Reuniao) : Bool :=
  votosValidos r && quorum r &&
  (decide (r.aFavor > r.contra) || (decide (r.aFavor = r.contra) && r.presidenteAFavor))

/-- Source: DL 91/2015 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Supervisory board: quorum and majority of votes cast, no casting vote; n.º 3 forbids postal and proxy votes. -/
def aprovadaCGS (r : Reuniao) : Bool :=
  votosValidos r && quorum r && decide (r.aFavor > r.contra)

/-- Source: DL 91/2015 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Executive board: ordinary meetings once a week (interval in days). -/
def reuniaoOrdinariaCAEdias : Nat := 7

/-- Source: DL 91/2015 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Supervisory board: ordinary meetings quarterly. -/
def reunioesOrdinariasCGSporAno : Nat := 4

/-- With an even board, exactly half present is no quorum. -/
theorem metade_sem_quorum (n : Nat) (r : Reuniao) (h1 : r.emExercicio = 2 * n) (h2 : r.presentes = n) :
    quorum r = false := by
  simp [quorum, h1, h2]

/-- Under art. 22 a tie always fails; under art. 16 it is decided by the president. -/
theorem cgs_empate_falha (r : Reuniao) (h : r.aFavor = r.contra) : aprovadaCGS r = false := by
  simp [aprovadaCGS, h]

theorem cae_empate_presidente (r : Reuniao) (h : r.aFavor = r.contra) :
    aprovadaCAE r = (votosValidos r && quorum r && r.presidenteAFavor) := by
  simp [aprovadaCAE, h]

/-- Whatever passes the supervisory board's rule would also pass the executive board's. -/
theorem cgs_implica_cae (r : Reuniao) (h : aprovadaCGS r = true) : aprovadaCAE r = true := by
  simp_all [aprovadaCGS, aprovadaCAE]

end Law.Acts.DL_91_2015.P007
