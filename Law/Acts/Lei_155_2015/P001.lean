import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 155/2015, batch 001: transitional rules of the law and the Estatuto da Ordem dos Notários (anexo I)

## Articles formalized
* decreto art. 6 (disposições transitórias): n.ºs 1 to 7.
* decreto art. 9 (entrada em vigor e produção de efeitos): n.ºs 1 to 3.
* anexo art. 9 (direito de voto): n.ºs 1 to 4 (n.º 5, the destination of fines, is not encoded).
* anexo art. 10 (limits on mandates): n.ºs 1 to 5.
* anexo art. 11 (eligibility, incompatibilities): n.ºs 1 to 8.
* anexo art. 12 (candidacies, election date, gender balance): n.ºs 2 to 8 (n.º 1 is a reference to a regulation).
* anexo art. 13 (intercalary and early elections): n.ºs 1 to 3.
* anexo art. 17 (supervisory council members): n.ºs 2 to 4.
* anexo art. 20 (taking office), art. 26 (loss of office), art. 29 (general assembly meetings),
  art. 32 (direção meetings), art. 33 (conselho supervisor: composition and a few competences),
  art. 34, art. 36 (meetings), art. 41 n.º 1 f) g) (regional plans), art. 42 (regional meetings),
  art. 50 (compulsory contributions), art. 51, art. 53 (balancing payment), art. 54 n.ºs 2 and 3,
  art. 63 (inventory contributions), art. 64 (communications).

## Modelling choices and readings
* Dates are `Law.Date`. A period of N days for an act of the internal organisation of the Ordem
  (decreto art. 6 n.os 2 and 3; annex arts. 9 n.º 4, 12 n.º 5, 20, 29 n.º 4 and 42 n.º 2), for a
  payment or a report of an associate (arts. 63 n.º 2 and 64 n.º 1 c)) or in «dias seguidos» (art.
  53 n.º 3) is `noPrazo`: the act is on or after the trigger and not after the N-th calendar day,
  which passes from a Sunday or holiday to the next working day (Código Civil, art. 279 e); art.
  95 b) of the annex for the internal organisation). The one year of decreto art. 6 n.º 4 passes
  too.
* The opinion of art. 33 n.º 4 l) and the payment of art. 53 n.º 1, on request, are acts of the
  public powers, under the Código do Procedimento Administrativo (art. 95 a) of the annex):
  `noPrazoUtil`, working days (art. 87). The other reading for all the periods of both bullets:
  the other way of counting.
* The «quinze dias» of art. 42 n.º 2 are kept as 15 days; other reading (Código Civil, art. 279 d)):
  two weeks. The quarterly meetings of arts. 34 and 36 are a rhythm and do not pass.
* Periods of months or years use `addMonths`: same day `n` months later, or the last day of the
  month if it does not exist (the statute is silent).
* Decreto art. 9 n.º 1: "30 dias após a sua publicação" is read as publication date plus 30 days.
* Decreto art. 6 n.º 2 does not say from when its 180 days run; like n.º 3 it is read from the entry into force.
* Decreto art. 6 n.º 1: stages "que se iniciem após" the entry into force (strictly after) but disciplinary
  processes "instaurados, a partir dessa data" (on or after). The two limbs differ on the day of entry into force
  (`n1_dia_da_entrada_em_vigor`).
* Annex art. 9 n.º 3 and 4: a justification filed after the 15 days is not considered (the fine is due); the text
  does not say what happens to a late but genuine justification. The direction's assessment of the justification is the
  input `justificacaoProcedente`.
* Annex art. 10: the history is a list of the durations (months) of consecutive mandates in the same functions. The
  literal reading is that n.º 4 only relaxes n.º 3 (the waiting period); the wider reading also relaxes n.º 2. Both
  are defined and compared.
* Annex art. 11 n.º 2 against art. 33 n.º 2 b) and art. 17: see Findings. `elegivelLiteral` is the literal reading,
  `elegivelRestrita` reads n.º 2 as applying only to associates.
* Annex art. 11 n.º 3 speaks of "tempo de inscrição" and n.º 2 of "anos de exercício da profissão"; both are read as
  the same period, counted in complete years up to the deadline for candidacies.
* Annex art. 11 n.º 8: "incompatível entre si" is read as incompatibility of two different functions among executive,
  disciplinary, supervisory and supervision.
* Annex art. 12 n.º 8: if the less represented sex is below 20 % of the electoral universe the whole 40 % rule is
  lifted ("salvo se"). The share of each sex is counted over the whole list (efetivos and suplentes).
* Annex art. 26 n.º 2 b): "a mais de três reuniões seguidas ou cinco reuniões interpoladas" is read as more than
  three consecutive or more than five non-consecutive; the alternative (five or more) is `causaBCincoOuMais`.
* Annex art. 26 n.º 4: three quarters "dos votos dos respetivos membros", counted on all members of the organ.
* Annex art. 29 n.º 4: "devem ser convocadas nos 30 dias subsequentes" is read as the convocation being issued within
  30 days of receipt of the request, not the meeting being held.
* Annex art. 32 n.º 5: "maioria simples" is read as more votes for than against (abstentions do not count).
* Annex art. 42 n.º 2: the 15 days run from the meeting.
* Annex art. 50: contributions are in units of 10^-5 cent (`Law.scaled`, rate 1 % = 1000). The exception of n.º 1
  ("honorários cobrados" in inventory processes, from a base of fees "faturados") is read as subtracting the
  inventory fees from the invoiced total (input `honorariosInventario`). The statute does not say how the two
  words relate for a fee invoiced in one month and collected later; see art. 63.
* Annex art. 50 n.º 4: the penalty is 1 % of the amount owed for each day of delay, simple (not compounded), the
  direction deciding whether to apply it (`aplicada`); the first day of delay is the day after the due date.
* Annex art. 53 n.º 2: the value is the annual figure minus the gross fees, never negative (a negative difference
  means the office is not in deficit); art. 52, which defines the requirements, is outside this batch.
* Annex arts. 29 n.º 1, 41 n.º 1 g), 50 n.º 1 and 51: the dates are for an act, and pass from a
  Sunday or holiday to the next working day (Código Civil, art. 279 e), `passaFim`).

## Findings
* Art. 11 n.º 2 against arts. 17 n.º 2 and 33 n.º 2 b): depends on the reading. For the posts of
  «membro do conselho supervisor», among others, «só podem ser eleitos associados da Ordem com, pelo
  menos, cinco anos de exercício da profissão», and n.º 5 lifts only n.º 1 for non-members; but
  art. 17 n.º 2 has the election guarantee «membros inscritos e membros não inscritos», and art. 33
  n.º 2 b) gives two seats to non-inscribed members.
  - «associados da Ordem» restricts who is eligible for every seat: no non-member is eligible
    (`literal_naoMembro_inelegivel_supervisor`), so those seats cannot be filled by election;
  - n.º 2 only sets the years of practice for the seats of the associates, which arts. 17 n.º 2 and
    33 n.º 2 support (`restrita_naoMembro_elegivel_supervisor`). No defect.

## Left out
Art. 28 (composition and internal tasks of the mesa), the list of competences of art. 33 n.º 4 other than e), i), l),
m) and of art. 41 other than n.º 1 f), g), art. 9 n.º 5, art. 13 n.º 4, art. 17 n.º 1, art. 26 n.º 1, art. 32 n.º 7
and art. 36 n.º 3 (competence or procedure without a decidable condition), art. 50 n.º 3 and 5, art. 54 n.º 1 and 4.
-/

namespace Law.Acts.Lei_155_2015.P001

open Law
open Law.Prazos (passaFim calendario cpaEnd)

/-! ## Helpers -/

/-- Same day `n` months later, or the last day of that month if the day does not exist. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + n
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `fim` is on or after `inicio` and not after the `dias`-th day, passed from a Sunday or holiday
to the next working day. -/
def noPrazo (inicio fim : Date) (dias : Nat) : Bool :=
  decide (inicio.toDays ≤ fim.toDays) && decide (fim ≤ passaFim (inicio.addDays dias))

/-- `fim` is on or after `inicio` and not after the `dias`-th working day. -/
def noPrazoUtil (inicio fim : Date) (dias : Nat) : Bool :=
  decide (inicio.toDays ≤ fim.toDays) &&
    decide (fim.toDays ≤ cpaEnd calendario false inicio.toDays dias)

/-- `reuniao` is at least `dias` days after `convocacao` (minimum notice). -/
def comAntecedencia (convocacao reuniao : Date) (dias : Nat) : Bool :=
  decide (convocacao.toDays + dias ≤ reuniao.toDays)

/-- Complete years from `inicio` to `limite` (0 if `limite` is earlier). -/
def anosCompletos (inicio limite : Date) : Nat :=
  if limite.m < inicio.m || (limite.m == inicio.m && limite.d < inicio.d) then limite.y - inicio.y - 1
  else limite.y - inicio.y

/-- Strictly more than half. -/
def maioriaAbsoluta (favor membros : Nat) : Bool := decide (membros < 2 * favor)

/-! ## Decreto art. 9 -/

/-- Source: Lei 155/2015 [decreto] art. 9 n.º 1 (vigor 1900-01-01). The law enters into force 30 days after its
publication. -/
def entradaEmVigor (publicacao : Date) : Date := publicacao.addDays 30

/-- Source: Lei 155/2015 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The statute's norms not needed for the elections
take effect 180 days after the entry into force, or on the date the new organs take office if that is earlier. -/
def efeitosDasNormasNaoEleitorais (publicacao : Date) (posse : Option Date) : Date :=
  let limite := (entradaEmVigor publicacao).addDays 180
  match posse with
  | none => limite
  | some p => if p < limite then p else limite

/-- Source: Lei 155/2015 [decreto] art. 9 n.º 3 (vigor 1900-01-01). The norms on the contribution to the Caixa
Notarial de Apoio ao Inventário and its collection take effect the day after publication. -/
def efeitosContribuicaoCaixa (publicacao : Date) : Date := publicacao.addDays 1

/-- The Diário da República publication date of Lei 155/2015. -/
def publicacao155 : Date := ⟨2015, 9, 15⟩

theorem entrada_em_vigor_155 : entradaEmVigor publicacao155 = ⟨2015, 10, 15⟩ := by decide +kernel

theorem contribuicao_caixa_antes_da_entrada_em_vigor :
    efeitosContribuicaoCaixa publicacao155 < entradaEmVigor publicacao155 := by decide +kernel

theorem efeitos_nunca_depois_dos_180_dias (pub : Date) (posse : Option Date) :
    efeitosDasNormasNaoEleitorais pub posse ≤ (entradaEmVigor pub).addDays 180 := by
  unfold efeitosDasNormasNaoEleitorais
  cases posse with
  | none => exact Nat.le_refl _
  | some p =>
    simp only
    split
    · rename_i h; exact Nat.le_of_lt h
    · exact Nat.le_refl _

theorem efeitos_nao_depois_da_posse (pub p : Date) :
    efeitosDasNormasNaoEleitorais pub (some p) ≤ p := by
  unfold efeitosDasNormasNaoEleitorais
  simp only
  split
  · exact Nat.le_refl _
  · rename_i h; exact Nat.le_of_not_lt h

/-! ## Decreto art. 6 -/

/-- Source: Lei 155/2015 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The amendments apply to stages that begin after
the entry into force (strictly after). -/
def novoRegimeAplicaAoEstagio (inicioEstagio entrada : Date) : Bool := decide (entrada < inicioEstagio)

/-- Source: Lei 155/2015 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The amendments apply to disciplinary processes
instituted from the entry into force on (inclusive). -/
def novoRegimeAplicaAoProcessoDisciplinar (instauracao entrada : Date) : Bool := decide (entrada ≤ instauracao)

/-- On the day of entry into force a disciplinary process is under the new regime, a stage beginning that day is
not. -/
theorem n1_dia_da_entrada_em_vigor (entrada : Date) :
    novoRegimeAplicaAoProcessoDisciplinar entrada entrada = true ∧ novoRegimeAplicaAoEstagio entrada entrada = false := by
  constructor
  · unfold novoRegimeAplicaAoProcessoDisciplinar; simp only [decide_eq_true_eq]; exact Nat.le_refl _
  · unfold novoRegimeAplicaAoEstagio; simp only [decide_eq_false_iff_not]; exact Nat.lt_irrefl _

/-- Source: Lei 155/2015 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The direction of the Ordem must make the
adaptations for the election and installation of the new organs within 180 days (read from the entry into force). -/
def adaptacoesAtempadas (entrada feitas : Date) : Bool := noPrazo entrada feitas 180

/-- 180 days from 18 May 2015 end on Saturday, 14 November: it does not move. From 19 May they end
on Sunday the 15th. -/
example : adaptacoesAtempadas ⟨2015, 5, 18⟩ ⟨2015, 11, 16⟩ = false ∧
    adaptacoesAtempadas ⟨2015, 5, 19⟩ ⟨2015, 11, 16⟩ = true := by
  decide +kernel

/-- Source: Lei 155/2015 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The elections for the new organs are held within
180 days after the entry into force. -/
def eleicoesTransitoriasAtempadas (entrada eleicao : Date) : Bool := noPrazo entrada eleicao 180

theorem prazo_eleicoes_transitorias_155 :
    (entradaEmVigor publicacao155).addDays 180 = ⟨2016, 4, 12⟩ := by decide +kernel

/-- Source: Lei 155/2015 [decreto] art. 6 n.º 4 (vigor 1900-01-01). The general assembly approves the missing
regulations and adapts the existing ones within one year of taking office. -/
def regulamentosAtempados (posse aprovacao : Date) : Bool :=
  decide (posse ≤ aprovacao) && decide (aprovacao ≤ passaFim (addMonths posse 12))

/-- 15 November 2026 is a Sunday. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (regulamentosAtempados ⟨2025, 11, 15⟩) =
    [true, false] := by
  decide +kernel

/-- The bodies between which pending disciplinary processes are moved. -/
inductive OrgaoProcessos where
  | conselhoFiscalizadorDisciplinarEDeontologico
  | conselhoSupervisor
  deriving DecidableEq, Repr

/-- Source: Lei 155/2015 [decreto] art. 6 n.º 5 (vigor 1900-01-01). Once the elections have been held, the pending
disciplinary processes of the conselho fiscalizador, disciplinar e deontológico are with the conselho supervisor. -/
def orgaoDosProcessosPendentes (eleicoesRealizadas : Bool) : OrgaoProcessos :=
  if eleicoesRealizadas then .conselhoSupervisor else .conselhoFiscalizadorDisciplinarEDeontologico

/-- Source: Lei 155/2015 [decreto] art. 6 n.º 6 (vigor 1900-01-01). The old notarial map stays in force until the
decree-law of art. 6 n.º 2 of the Estatuto do Notariado is published. -/
def mapaNotarialAntigoEmVigor (decretoLeiPublicado : Bool) : Bool := !decretoLeiPublicado

/-- Source: Lei 155/2015 [decreto] art. 6 n.º 7 (vigor 1900-01-01). The limits on renewal of mandates (anexo art. 10)
do not apply to mandates resulting from elections before the entry into force of the Statute. -/
def limiteRenovacaoAplicaAoMandato (eleicao entradaEstatuto : Date) : Bool := decide (entradaEstatuto ≤ eleicao)

/-! ## Annex art. 9 -/

/-- Source: Lei 155/2015 [anexo] art. 9 n.º 1 (vigor 2024-03-01). Only associates with inscription in force and in
full exercise of their rights may vote. -/
def temDireitoDeVoto (inscricaoEmVigor plenoExercicio : Bool) : Bool := inscricaoEmVigor && plenoExercicio

/-- The justification must be given to the direction within 15 days of the election. -/
def justificacaoNoPrazo (eleicao apresentacao : Date) : Bool := noPrazo eleicao apresentacao 15

/-- 30 November 2025 is a Sunday and 1 December a holiday. -/
example : [⟨2025, 12, 2⟩, ⟨2025, 12, 3⟩].map (justificacaoNoPrazo ⟨2025, 11, 15⟩) =
    [true, false] := by
  decide +kernel

/-- Source: Lei 155/2015 [anexo] art. 9 n.º 3, n.º 4 (vigor 2024-03-01). The associate who does not vote pays a fine of
twice the monthly fee (cents), unless the absence was justified in time and the direction accepted it. -/
def multaPorNaoVotar (quotizacaoMensal : Cents) (votou justificacaoApresentadaNoPrazo justificacaoProcedente : Bool) :
    Cents :=
  if votou || (justificacaoApresentadaNoPrazo && justificacaoProcedente) then 0 else 2 * quotizacaoMensal

theorem multa_zero_se_votou (q : Cents) (a b : Bool) : multaPorNaoVotar q true a b = 0 := by
  simp [multaPorNaoVotar]

theorem multa_dobro_da_quota (q : Cents) :
    multaPorNaoVotar q false false false = 2 * q ∧ multaPorNaoVotar q false true false = 2 * q := by
  simp [multaPorNaoVotar]

/-! ## Annex art. 10 -/

/-- Source: Lei 155/2015 [anexo] art. 10 n.º 1 (vigor 2024-03-01). Mandates last four years: the end of a mandate that
begins at `inicio`. -/
def fimDoMandato (inicio : Date) : Date := addMonths inicio 48

/-- Source: Lei 155/2015 [anexo] art. 10 n.º 2 (vigor 2024-03-01). Re-election for a third consecutive mandate in the
same functions is not admitted: a person with two consecutive mandates behind them cannot be elected again at once
(literal reading: durations do not matter here). -/
def terceiroConsecutivoAdmitido (historico : List Nat) : Bool := decide (historico.length < 2)

/-- Source: Lei 155/2015 [anexo] art. 10 n.º 2, n.º 4 (vigor 2024-03-01). Wider reading: a mandate of less than a year
is not counted at all, also for n.º 2. -/
def terceiroConsecutivoAdmitidoLeituraLarga (historico : List Nat) : Bool :=
  decide ((historico.filter (fun d => 12 ≤ d)).length < 2)

/-- Source: Lei 155/2015 [anexo] art. 10 n.º 3, n.º 4 (vigor 2024-03-01). A person who was re-elected may be elected
again to the same organ only after a full mandate has passed since leaving it (`mandatosCompletosDesdeACessacao`),
unless the last mandate lasted less than a year (`duracaoUltimoMandato`, months). -/
def elegivelAoMesmoOrgaoAposReeleicao (reeleito : Bool) (duracaoUltimoMandato mandatosCompletosDesdeACessacao : Nat) :
    Bool :=
  !reeleito || decide (duracaoUltimoMandato < 12) || decide (1 ≤ mandatosCompletosDesdeACessacao)

/-- Source: Lei 155/2015 [anexo] art. 10 n.º 5 (vigor 2024-03-01). Having belonged to the direction in earlier
mandates is no bar to a candidacy for bastonário. -/
def pertencerAntesADirecaoImpedeBastonario (_pertenceuADirecao : Bool) : Bool := false

/-- The two readings of n.º 4 differ for two mandates, the second under a year. -/
theorem leituras_art10_diferem :
    terceiroConsecutivoAdmitido [48, 6] = false ∧ terceiroConsecutivoAdmitidoLeituraLarga [48, 6] = true := by decide

theorem leitura_larga_mais_permissiva (h : List Nat) :
    terceiroConsecutivoAdmitido h = true → terceiroConsecutivoAdmitidoLeituraLarga h = true := by
  unfold terceiroConsecutivoAdmitido terceiroConsecutivoAdmitidoLeituraLarga
  simp only [decide_eq_true_eq]
  intro hl
  have := List.length_filter_le (fun d => decide (12 ≤ d)) h
  omega

/-! ## Annex art. 11 -/

/-- The organs of the Ordem that appear in the batch. -/
inductive Orgao where
  | bastonario
  | mesaAssembleiaGeral
  | direcao
  | conselhoSupervisor
  | conselhoDisciplinar
  | conselhoFiscalizador
  | direcaoRegional
  deriving DecidableEq, Repr

/-- A person standing for an organ. -/
structure Candidato where
  membroDaOrdem : Bool
  inscricaoEmVigor : Bool
  plenoExercicio : Bool
  inicioDaInscricao : Date
  inscritoNaCircunscricao : Bool
  naoMembroPrevistoNoEstatuto : Bool
  eRevisorOficialDeContas : Bool
  rocInscritoNaSuaAssociacao : Bool

/-- Source: Lei 155/2015 [anexo] art. 11 n.º 5 (vigor 2024-03-01). Persons to whom n.º 1 does not apply: non-members
where the Statute provides for them, and the revisor oficial de contas of the conselho fiscalizador who is registered
in his own professional association. -/
def isentoDoN1 (c : Candidato) (o : Orgao) : Bool :=
  (!c.membroDaOrdem && c.naoMembroPrevistoNoEstatuto) ||
    (decide (o = .conselhoFiscalizador) && c.eRevisorOficialDeContas && c.rocInscritoNaSuaAssociacao)

/-- Source: Lei 155/2015 [anexo] art. 11 n.º 1, n.º 5 (vigor 2024-03-01). Inscription in force and full exercise of
rights, unless exempt. -/
def cumpreN1 (c : Candidato) (o : Orgao) : Bool :=
  isentoDoN1 c o || (c.inscricaoEmVigor && c.plenoExercicio)

/-- Posts that require five years of practice. -/
def exigeCincoAnos : Orgao → Bool
  | .bastonario | .conselhoSupervisor | .conselhoDisciplinar => true
  | _ => false

/-- Source: Lei 155/2015 [anexo] art. 11 n.º 2, n.º 3 (vigor 2024-03-01). Literal reading: for bastonário and the
supervisory and disciplinary councils only associates with at least five complete years, counted at the deadline for
candidacies (`limite`), may be elected. -/
def cumpreN2Literal (c : Candidato) (limite : Date) (o : Orgao) : Bool :=
  !exigeCincoAnos o || (c.membroDaOrdem && decide (5 ≤ anosCompletos c.inicioDaInscricao limite))

/-- Source: Lei 155/2015 [anexo] art. 11 n.º 2, n.º 3 (vigor 2024-03-01). Restricted reading: the five years are
required only of candidates who are associates. -/
def cumpreN2Restrita (c : Candidato) (limite : Date) (o : Orgao) : Bool :=
  !exigeCincoAnos o || !c.membroDaOrdem || decide (5 ≤ anosCompletos c.inicioDaInscricao limite)

/-- Source: Lei 155/2015 [anexo] art. 11 n.º 4 (vigor 2024-03-01). For regional directions the inscription in force
must belong to the respective territorial area. -/
def cumpreN4 (c : Candidato) (o : Orgao) : Bool :=
  decide (o ≠ .direcaoRegional) || isentoDoN1 c o || c.inscritoNaCircunscricao

/-- Source: Lei 155/2015 [anexo] art. 11 n.º 1 a 5 (vigor 2024-03-01). Eligibility on the literal reading of n.º 2. -/
def elegivelLiteral (c : Candidato) (limite : Date) (o : Orgao) : Bool :=
  cumpreN1 c o && cumpreN2Literal c limite o && cumpreN4 c o

/-- Source: Lei 155/2015 [anexo] art. 11 n.º 1 a 5 (vigor 2024-03-01). Eligibility on the restricted reading of n.º 2. -/
def elegivelRestrita (c : Candidato) (limite : Date) (o : Orgao) : Bool :=
  cumpreN1 c o && cumpreN2Restrita c limite o && cumpreN4 c o

/-- The kinds of function whose holders are incompatible with one another. -/
inductive Funcao where
  | executiva | disciplinar | fiscalizacao | supervisao
  deriving DecidableEq, Repr

/-- Source: Lei 155/2015 [anexo] art. 11 n.º 8 (vigor 2024-03-01). Executive, disciplinary, oversight and supervisory
functions are incompatible with one another: two different kinds cannot be held together. -/
def incompativeisEntreSi (f g : Funcao) : Bool := decide (f ≠ g)

/-- Source: Lei 155/2015 [anexo] art. 11 n.º 6, n.º 7 (vigor 2024-03-01). Office in the Ordem is incompatible with
being an officer of a sector trade union, of an association representing interests that the supervisory council finds
liable to conflict (`conselhoConsideraConflito`), or with a senior management function in a public or private higher
education institution. -/
def incompativelComCargoNaOrdem (orgaoSindical orgaoAssociacaoInteresses conselhoConsideraConflito
    dirigenteEnsinoSuperior : Bool) : Bool :=
  orgaoSindical || (orgaoAssociacaoInteresses && conselhoConsideraConflito) || dirigenteEnsinoSuperior

/-- Finding that depends on the reading: if art. 11 n.º 2 covers every seat, no non-member is
eligible for the supervisory council, whatever the other facts. No defect if it only covers the
seats of the associates (`restrita_naoMembro_elegivel_supervisor`). -/
theorem literal_naoMembro_inelegivel_supervisor (c : Candidato) (limite : Date) (h : c.membroDaOrdem = false) :
    elegivelLiteral c limite .conselhoSupervisor = false := by
  simp [elegivelLiteral, cumpreN2Literal, exigeCincoAnos, h]

/-- On the restricted reading a non-member who is exempt under n.º 5 and in a place the Statute provides is eligible
for the supervisory council. -/
theorem restrita_naoMembro_elegivel_supervisor (c : Candidato) (limite : Date) (h : c.membroDaOrdem = false)
    (hp : c.naoMembroPrevistoNoEstatuto = true) :
    elegivelRestrita c limite .conselhoSupervisor = true := by
  simp [elegivelRestrita, cumpreN1, isentoDoN1, cumpreN2Restrita, cumpreN4, exigeCincoAnos, h, hp]

theorem restrita_igual_literal_para_associados (c : Candidato) (limite : Date) (o : Orgao) (h : c.membroDaOrdem = true) :
    elegivelRestrita c limite o = elegivelLiteral c limite o := by
  simp [elegivelRestrita, elegivelLiteral, cumpreN2Restrita, cumpreN2Literal, h]

theorem incompatibilidade_n8_simetrica (f g : Funcao) : incompativeisEntreSi f g = incompativeisEntreSi g f := by
  simp only [incompativeisEntreSi]
  exact decide_eq_decide.mpr ⟨fun h e => h e.symm, fun h e => h e.symm⟩

/-! ## Annex art. 12 -/

/-- Source: Lei 155/2015 [anexo] art. 12 n.º 3 (vigor 2024-03-01). Substitutes in a candidacy: half the maximum number
of electable candidates, rounded up, except for bastonário (none). -/
def suplentesExigidos (maximo : Nat) (bastonario : Bool) : Nat := if bastonario then 0 else (maximo + 1) / 2

/-- Source: Lei 155/2015 [anexo] art. 12 n.º 2, n.º 3, n.º 4 (vigor 2024-03-01). A candidacy is valid if subscribed by
at least 30 associates with inscription in force, lists as many members as the maximum electable plus the substitutes,
names (for collegial organs) the candidates for president and vice-president, and carries the acceptance of all
candidates. -/
def candidaturaValida (subscritores efetivos suplentes maximo : Nat) (bastonario orgaoColegial : Bool)
    (indicaPresidenteEVice aceitacaoDeTodos : Bool) : Bool :=
  decide (30 ≤ subscritores) && decide (efetivos = maximo) && decide (suplentes = suplentesExigidos maximo bastonario) &&
    (!orgaoColegial || indicaPresidenteEVice) && aceitacaoDeTodos

/-- Source: Lei 155/2015 [anexo] art. 12 n.º 5 (vigor 2024-03-01). With no candidacy, the new meeting is set within
120 days (of the declaration that the meeting is without effect). -/
def novaReuniaoAtempada (declaracao novaData : Date) : Bool := noPrazo declaracao novaData 120

/-- Source: Lei 155/2015 [anexo] art. 12 n.º 6 (vigor 2024-03-01). Sitting members stay in office until the new
members take office. -/
def continuaEmFuncoes (posseDosNovosJaOcorreu : Bool) : Bool := !posseDosNovosJaOcorreu

/-- Source: Lei 155/2015 [anexo] art. 12 n.º 7 (vigor 2024-03-01). The elections are held in November, on a date set by
the bastonário. -/
def eleicaoEmNovembro (d : Date) : Bool := decide (d.m = 11)

/-- Source: Lei 155/2015 [anexo] art. 12 n.º 8 (vigor 2024-03-01). The 40 % rule is lifted if the less represented sex
is under 20 % of the electoral universe. -/
def paridadeDispensada (universoH universoM : Nat) : Bool :=
  decide (100 * min universoH universoM < 20 * (universoH + universoM))

/-- Source: Lei 155/2015 [anexo] art. 12 n.º 8 (vigor 2024-03-01). Each sex has at least 40 % of the list (`h` men,
`m` women). -/
def proporcaoMinima40 (h m : Nat) : Bool := decide (40 * (h + m) ≤ 100 * h) && decide (40 * (h + m) ≤ 100 * m)

/-- Source: Lei 155/2015 [anexo] art. 12 n.º 8 (vigor 2024-03-01). A list complies with the gender-balance rule. -/
def listaCumpreParidade (universoH universoM h m : Nat) : Bool :=
  paridadeDispensada universoH universoM || proporcaoMinima40 h m

/-- A list of one or three people cannot meet the 40 % rule for both sexes, so only the exemption helps. -/
theorem paridade_impossivel_listas_1_e_3 (h m : Nat) (hs : h + m = 1 ∨ h + m = 3) : proporcaoMinima40 h m = false := by
  unfold proporcaoMinima40
  simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- Every other list size can comply. -/
theorem paridade_possivel_outros_tamanhos (n : Nat) (h1 : n ≠ 1) (h3 : n ≠ 3) :
    proporcaoMinima40 (n / 2) (n - n / 2) = true := by
  unfold proporcaoMinima40
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  omega

theorem suplentes_arredondados_para_cima (m : Nat) :
    m ≤ 2 * suplentesExigidos m false ∧ 2 * suplentesExigidos m false < m + 2 := by
  unfold suplentesExigidos
  simp only [Bool.false_eq_true, ↓reduceIte]
  omega

/-! ## Annex art. 13 -/

/-- The kind of election called. -/
inductive TipoEleicao where
  | nenhuma | intercalar | antecipadaParaTodosOsOrgaos
  deriving DecidableEq, Repr

/-- Source: Lei 155/2015 [anexo] art. 13 n.º 1 a) (vigor 1900-01-01). Resignation or definitive impediment of more
than half of the elected members, once the substitutions by list substitutes are exhausted. -/
def pressupostoVagas (eleitos vagas : Nat) (suplentesEsgotados : Bool) : Bool :=
  decide (eleitos < 2 * vagas) && suplentesEsgotados

/-- Source: Lei 155/2015 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The dissolution of the direction or regional
directions is decided by two thirds of the members of the organ, in an extraordinary meeting convened for that purpose
at least 15 days ahead. -/
def dissolucaoValida (membros favor : Nat) (reuniaoExtraordinariaExpressa : Bool) (convocacao reuniao : Date) : Bool :=
  decide (2 * membros ≤ 3 * favor) && reuniaoExtraordinariaExpressa && comAntecedencia convocacao reuniao 15

/-- The last year of a four-year mandate that began at `inicio`. -/
def noUltimoAno (inicio data : Date) : Bool := decide (addMonths inicio 36 ≤ data) && decide (data ≤ addMonths inicio 48)

/-- Source: Lei 155/2015 [anexo] art. 13 n.º 1, n.º 2 (vigor 1900-01-01). If a ground for intercalary elections
occurs, they are held; if it concerns the direction and occurs in the last year of the mandate, elections are early
for all organs. -/
def eleicaoNecessaria (orgao : Orgao) (fundamento : Bool) (ocorreNoUltimoAno : Bool) : TipoEleicao :=
  if !fundamento then .nenhuma
  else if orgao = .direcao && ocorreNoUltimoAno then .antecipadaParaTodosOsOrgaos else .intercalar

theorem vagas_exatamente_metade_nao_basta : pressupostoVagas 6 3 true = false := by decide

theorem dissolucao_exige_dois_tercos_dos_membros (membros favor : Nat) (c r : Date) :
    dissolucaoValida membros favor true c r = true → 2 * membros ≤ 3 * favor := by
  unfold dissolucaoValida
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  intro h; exact h.1.1

/-! ## Annex art. 17 -/

/-- Source: Lei 155/2015 [anexo] art. 17 n.º 2 (vigor 2024-03-01). The election must produce the members of art. 33
n.º 2 a) and b): two inscribed and two non-inscribed from law schools. -/
def eleitosDoConselhoSupervisorCompletos (inscritos naoInscritos : Nat) : Bool :=
  decide (inscritos = 2) && decide (naoInscritos = 2)

/-- Source: Lei 155/2015 [anexo] art. 17 n.º 3 (vigor 2024-03-01). The president is chosen among the non-inscribed
members. -/
def podeSerPresidenteDoConselhoSupervisor (inscritoNaOrdem : Bool) : Bool := !inscritoNaOrdem

/-- Source: Lei 155/2015 [anexo] art. 17 n.º 4 (vigor 2024-03-01). The personality of recognised merit is co-opted by
absolute majority of the members of the council, once the president is elected. -/
def cooptacaoAprovada (membros favor : Nat) (presidenteJaEleito : Bool) : Bool :=
  presidenteJaEleito && maioriaAbsoluta favor membros

/-- With the four elected members, three votes are needed to co-opt the fifth. -/
theorem cooptacao_exige_tres_de_quatro (f : Nat) (hf : f ≤ 4) :
    cooptacaoAprovada 4 f true = true ↔ 3 ≤ f := by
  unfold cooptacaoAprovada maioriaAbsoluta
  simp only [Bool.true_and, decide_eq_true_eq]
  omega

/-! ## Annex art. 20 -/

/-- Source: Lei 155/2015 [anexo] art. 20 (vigor 1900-01-01). Elected members take office before the president of the
mesa within 10 days of the closing of the electoral assembly. -/
def posseAtempada (encerramento posse : Date) : Bool := noPrazo encerramento posse 10

/-- 15 November 2026 is a Sunday. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (posseAtempada ⟨2026, 11, 5⟩) =
    [true, false] := by
  decide +kernel

/-! ## Annex art. 26 -/

/-- Source: Lei 155/2015 [anexo] art. 26 n.º 2 b) (vigor 2024-03-01). More than three consecutive, or more than five
non-consecutive, unjustified absences during the mandate. -/
def causaB (seguidas interpoladas : Nat) : Bool := decide (3 < seguidas) || decide (5 < interpoladas)

/-- Source: Lei 155/2015 [anexo] art. 26 n.º 2 b) (vigor 2024-03-01). Alternative reading: five or more
non-consecutive absences. -/
def causaBCincoOuMais (seguidas interpoladas : Nat) : Bool := decide (3 < seguidas) || decide (5 ≤ interpoladas)

/-- Source: Lei 155/2015 [anexo] art. 26 n.º 2 c) (vigor 2024-03-01). A sanction more serious than a warning, from the
moment the decision can no longer be appealed. -/
def causaC (sancaoSuperiorAAdvertencia irrecorrivel : Bool) : Bool := sancaoSuperiorAAdvertencia && irrecorrivel

/-- Source: Lei 155/2015 [anexo] art. 26 n.º 4 (vigor 2024-03-01). The loss under b) and c) is declared by the organ by
three quarters of the votes of its members. -/
def declaracaoPorTresQuartos (membros favor : Nat) : Bool := decide (3 * membros ≤ 4 * favor)

/-- Source: Lei 155/2015 [anexo] art. 26 n.º 2, n.º 4 (vigor 2024-03-01). Loss of mandate: on suspension or
cancellation of the inscription (a) or a decision of the general assembly for early elections (d) directly; for b) and
c) only once declared by the organ. -/
def mandatoPerdido (inscricaoSuspensaOuCancelada : Bool) (seguidas interpoladas : Nat)
    (sancaoSuperior irrecorrivel assembleiaDecideEleicoesAntecipadas declarada : Bool) : Bool :=
  inscricaoSuspensaOuCancelada || assembleiaDecideEleicoesAntecipadas ||
    ((causaB seguidas interpoladas || causaC sancaoSuperior irrecorrivel) && declarada)

/-- Source: Lei 155/2015 [anexo] art. 26 n.º 5 (vigor 2024-03-01). After a preventive suspension the punished office
holder stays suspended from functions until a decision that can no longer be appealed. -/
def suspensoDeFuncoes (suspensaoPreventiva decisaoIrrecorrivel : Bool) : Bool := suspensaoPreventiva && !decisaoIrrecorrivel

theorem leituras_art26_diferem : causaB 0 5 = false ∧ causaBCincoOuMais 0 5 = true := by decide

theorem tres_quartos_exemplos :
    declaracaoPorTresQuartos 3 2 = false ∧ declaracaoPorTresQuartos 3 3 = true ∧
    declaracaoPorTresQuartos 4 3 = true ∧ declaracaoPorTresQuartos 5 3 = false := by decide

/-! ## Annex art. 29 -/

/-- Source: Lei 155/2015 [anexo] art. 29 n.º 1 a) (vigor 1900-01-01). Ordinary meeting on the budget and activity plan,
until 31 December of the year. -/
def prazoOrcamentoEPlano (ano : Nat) : Date := passaFim ⟨ano, 12, 31⟩

/-- Source: Lei 155/2015 [anexo] art. 29 n.º 1 b) (vigor 1900-01-01). Ordinary meeting on the activity report and
accounts, until 30 April of the year. -/
def prazoRelatorioEContas (ano : Nat) : Date := passaFim ⟨ano, 4, 30⟩

/-- Source: Lei 155/2015 [anexo] art. 29 n.º 1 a), b) (vigor 1900-01-01). An ordinary meeting of the year held on
`data` meets the deadline for the budget and plan. -/
def reuniaoOrcamentoAtempada (ano : Nat) (data : Date) : Bool := decide (data ≤ prazoOrcamentoEPlano ano)

/-- Source: Lei 155/2015 [anexo] art. 29 n.º 1 b) (vigor 1900-01-01). An ordinary meeting held on `data` meets the
deadline for the report and accounts. -/
def reuniaoContasAtempada (ano : Nat) (data : Date) : Bool := decide (data ≤ prazoRelatorioEContas ano)

/-- 30 April 2023 and 31 December 2023 are Sundays; 1 May and 1 January are holidays. -/
example : reuniaoContasAtempada 2023 ⟨2023, 5, 2⟩ = true ∧
    reuniaoOrcamentoAtempada 2023 ⟨2024, 1, 2⟩ = true := by
  decide +kernel

/-- Source: Lei 155/2015 [anexo] art. 29 n.º 1 c) (vigor 1900-01-01). Every four years, in November, the electoral
assembly meets: the year of the next one. -/
def proximaAssembleiaEleitoral (anoDaUltima : Nat) : Nat := anoDaUltima + 4

/-- Source: Lei 155/2015 [anexo] art. 29 n.º 2 (vigor 1900-01-01). An extraordinary meeting is requested by at least
one fifth of the associates who are natural persons with inscription in force and in full exercise of rights
(`totalElegiveis`). -/
def pedidoDosAssociadosSuficiente (requerentes totalElegiveis : Nat) : Bool := decide (totalElegiveis ≤ 5 * requerentes)

/-- Source: Lei 155/2015 [anexo] art. 29 n.º 3 (vigor 1900-01-01). The meeting is convened at least eight days ahead. -/
def convocatoriaComAntecedencia (convocacao reuniao : Date) : Bool := comAntecedencia convocacao reuniao 8

/-- Source: Lei 155/2015 [anexo] art. 29 n.º 4 (vigor 1900-01-01). The extraordinary meetings are convened within 30
days of receipt of the request. -/
def convocacaoExtraordinariaAtempada (recepcao convocacao : Date) : Bool := noPrazo recepcao convocacao 30

/-- Source: Lei 155/2015 [anexo] art. 29 n.º 6 (vigor 1900-01-01). An associate may be represented by another who
does not represent more than five associates (`jaRepresentados` before this one). -/
def representacaoAdmitida (jaRepresentados : Nat) : Bool := decide (jaRepresentados + 1 ≤ 5)

theorem representacao_maximo_cinco : representacaoAdmitida 4 = true ∧ representacaoAdmitida 5 = false := by decide

/-- Even if the request is received on the last day, the meeting may be held more than 30 + 8 days after it, and
never earlier than 8 days after the convocation. -/
theorem convocacao_mais_reuniao_prazo_maximo_do_pedido (r c m : Date)
    (h1 : convocacaoExtraordinariaAtempada r c = true) (h2 : convocatoriaComAntecedencia c m = true) :
    r.toDays + 8 ≤ m.toDays := by
  unfold convocacaoExtraordinariaAtempada noPrazo at h1
  unfold convocatoriaComAntecedencia comAntecedencia at h2
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h1 h2
  omega

/-! ## Annex art. 32 -/

/-- Source: Lei 155/2015 [anexo] art. 32 n.º 2 (vigor 1900-01-01). An extraordinary meeting of the direction is held when
the bastonário sees fit or at the written request of the absolute majority of the members. -/
def reuniaoExtraordinariaDaDirecao (bastonarioEntendeConveniente : Bool) (pedidosEscritos membros : Nat) : Bool :=
  bastonarioEntendeConveniente || maioriaAbsoluta pedidosEscritos membros

/-- Source: Lei 155/2015 [anexo] art. 32 n.º 3, n.º 4 (vigor 1900-01-01). The direction cannot meet without a majority
of its members and without the bastonário or his substitute (the vice-president presides in his absence). -/
def direcaoPodeReunir (presentes membros : Nat) (bastonarioPresente vicePresidentePresente : Bool) : Bool :=
  maioriaAbsoluta presentes membros && (bastonarioPresente || vicePresidentePresente)

/-- Source: Lei 155/2015 [anexo] art. 32 n.º 5 (vigor 1900-01-01). Resolutions are taken by simple majority: more votes
for than against. -/
def maioriaSimples (favor contra : Nat) : Bool := decide (contra < favor)

/-- Source: Lei 155/2015 [anexo] art. 32 n.º 6 (vigor 1900-01-01). Third parties invited by the bastonário may take part;
if the guest is not an associate, a majority of the members must approve. -/
def convidadoAdmitido (associado : Bool) (aprovacoes membros : Nat) : Bool := associado || maioriaAbsoluta aprovacoes membros

/-- A resolution can pass with fewer votes than a majority of the members: 5 members, 3 present, one in favour. -/
theorem deliberacao_pode_ter_um_so_voto_favoravel :
    direcaoPodeReunir 3 5 true false = true ∧ maioriaSimples 1 0 = true := by decide

/-! ## Annex art. 33 -/

/-- Source: Lei 155/2015 [anexo] art. 33 n.º 1, n.º 2, n.º 3 (vigor 2024-03-01). The supervisory council has five voting
members (two inscribed, two non-inscribed from law schools, one personality of merit not inscribed); the provedor
dos destinatários dos serviços sits in addition, without vote. -/
def composicaoConselhoSupervisorValida (inscritos docentesNaoInscritos personalidades : Nat) : Bool :=
  decide (inscritos = 2) && decide (docentesNaoInscritos = 2) && decide (personalidades = 1)

/-- Number of voting members under n.º 2; with the provedor (n.º 3) the body has one more person. -/
def membrosComVoto (inscritos docentesNaoInscritos personalidades : Nat) : Nat := inscritos + docentesNaoInscritos + personalidades

/-- Source: Lei 155/2015 [anexo] art. 33 n.º 4 e) (vigor 2024-03-01). The internship regulation is approved on the
proposal of the direction. -/
def regulamentoDeEstagioAprovavel (propostaDaDirecao : Bool) : Bool := propostaDaDirecao

/-- Source: Lei 155/2015 [anexo] art. 33 n.º 4 i) (vigor 2024-03-01). The provedor can be dismissed for serious fault in
the exercise of functions, after hearing the direction. -/
def destituicaoDoProvedorAdmitida (faltaGrave direcaoOuvida : Bool) : Bool := faltaGrave && direcaoOuvida

/-- Source: Lei 155/2015 [anexo] art. 33 n.º 4 l) (vigor 2024-03-01). The binding opinion of the agency on the
non-overlap of exam subjects is to be given within 120 days of the request. -/
def parecerDaAgenciaAtempado (pedido emissao : Date) : Bool := noPrazoUtil pedido emissao 120

/-- 120 calendar days from 5 January 2026 would end on 5 May. -/
example : [⟨2026, 6, 26⟩, ⟨2026, 6, 27⟩].map (parecerDaAgenciaAtempado ⟨2026, 1, 5⟩) =
    [true, false] := by
  decide +kernel

/-- Source: Lei 155/2015 [anexo] art. 33 n.º 4 m) (vigor 2024-03-01). The remuneration of the members of the organs is
fixed by regulation of the council on the proposal of the general assembly. -/
def remuneracaoDeterminavel (propostaDaAssembleiaGeral : Bool) : Bool := propostaDaAssembleiaGeral

theorem composicao_tem_cinco_com_voto :
    composicaoConselhoSupervisorValida 2 2 1 = true ∧ membrosComVoto 2 2 1 = 5 := by decide

/-- Two seats (33 n.º 2 b)) filled by election need non-members, which the literal reading of art. 11 n.º 2 excludes
(see the finding): the composition that art. 17 n.º 2 demands from the election has two non-inscribed members. -/
theorem eleicao_exige_dois_nao_inscritos : eleitosDoConselhoSupervisorCompletos 2 2 = true := by decide

/-! ## Annex art. 34, 36 -/

/-- Source: Lei 155/2015 [anexo] art. 34 n.º 1 (vigor 1900-01-01). The supervisory council meets ordinarily every three
months: the next meeting is due by three months after the previous one. -/
def conselhoSupervisorReuniaoEmDia (anterior seguinte : Date) : Bool := decide (anterior ≤ seguinte) && decide (seguinte ≤ addMonths anterior 3)

/-- Source: Lei 155/2015 [anexo] art. 34 n.º 2 (vigor 1900-01-01). Extraordinary meeting of the supervisory council: on
the president's initiative, of three members, or at the request of the bastonário or of the president of the mesa. -/
def reuniaoExtraordinariaConselhoSupervisor (iniciativaDoPresidente : Bool) (membrosIniciantes : Nat)
    (pedidoDoBastonario pedidoDoPresidenteDaMesa : Bool) : Bool :=
  iniciativaDoPresidente || decide (3 ≤ membrosIniciantes) || pedidoDoBastonario || pedidoDoPresidenteDaMesa

/-- Source: Lei 155/2015 [anexo] art. 36 n.º 1 (vigor 1900-01-01). The conselho fiscalizador meets ordinarily every
three months. -/
def conselhoFiscalizadorReuniaoEmDia (anterior seguinte : Date) : Bool := decide (anterior ≤ seguinte) && decide (seguinte ≤ addMonths anterior 3)

/-- Source: Lei 155/2015 [anexo] art. 36 n.º 2 (vigor 1900-01-01). Extraordinary meeting of the conselho fiscalizador: on
the president's initiative, or at the request of the bastonário or of the president of the mesa (members alone cannot
convene it). -/
def reuniaoExtraordinariaConselhoFiscalizador (iniciativaDoPresidente pedidoDoBastonario pedidoDoPresidenteDaMesa : Bool) :
    Bool :=
  iniciativaDoPresidente || pedidoDoBastonario || pedidoDoPresidenteDaMesa

/-- Three members can convene the supervisory council but not the conselho fiscalizador. -/
theorem membros_convocam_supervisor_nao_fiscalizador :
    reuniaoExtraordinariaConselhoSupervisor false 3 false false = true ∧
    reuniaoExtraordinariaConselhoFiscalizador false false false = false := by decide

/-! ## Annex art. 41, 42 -/

/-- Source: Lei 155/2015 [anexo] art. 41 n.º 1 f), g) (vigor 1900-01-01). The regional direction submits its activity plan
proposal to the direction of the Ordem by 15 October of the year, after the regional assembly has approved it. -/
def propostaDePlanoRegionalEntregue (aprovadaPelaAssembleiaRegional : Bool) (ano : Nat)
    (entrega : Date) : Bool :=
  aprovadaPelaAssembleiaRegional && decide (entrega ≤ passaFim ⟨ano, 10, 15⟩)

/-- 15 October 2023 is a Sunday. -/
example : [⟨2023, 10, 16⟩, ⟨2023, 10, 17⟩].map (propostaDePlanoRegionalEntregue true 2023) =
    [true, false] := by
  decide +kernel

/-- Source: Lei 155/2015 [anexo] art. 42 n.º 1 (vigor 1900-01-01). Extraordinary meeting of a regional direction: on the
president's initiative or at the written request of the absolute majority of its members. -/
def reuniaoExtraordinariaDireccaoRegional (iniciativaDoPresidente : Bool) (pedidosEscritos membros : Nat) : Bool :=
  iniciativaDoPresidente || maioriaAbsoluta pedidosEscritos membros

/-- Source: Lei 155/2015 [anexo] art. 42 n.º 2 (vigor 1900-01-01). The minutes are sent to the seat within 15 days of the
meeting. -/
def ataEnviadaAtempadamente (reuniao envio : Date) : Bool := noPrazo reuniao envio 15

/-- Source: Lei 155/2015 [anexo] art. 42 n.º 3 (vigor 1900-01-01). The convention of the regional directions is convened
by the direction at least 15 days ahead. -/
def convencaoConvocadaAtempadamente (convocacao convencao : Date) : Bool := comAntecedencia convocacao convencao 15

/-! ## Annex art. 50, 51 -/

/-- Due date (day 10 of the following month) of the contribution and communication for fees invoiced in `mes` of `ano`. -/
def vencimentoMensal (ano mes : Nat) : Date :=
  passaFim (if mes = 12 then ⟨ano + 1, 1, 10⟩ else ⟨ano, mes + 1, 10⟩)

/-- 10 September 2023 is a Sunday. -/
example : vencimentoMensal 2023 8 = ⟨2023, 9, 11⟩ := by decide +kernel

/-- Source: Lei 155/2015 [anexo] art. 50 n.º 1 (vigor 2024-03-01). The ordinary contribution is 1 % of the gross fees
invoiced in the previous month, excluding the inventory fees (`honorariosInventario`), in units of 10^-5 cent. -/
def comparticipacaoOrdinaria (honorariosBrutos honorariosInventario : Cents) : Int :=
  scaled (honorariosBrutos - honorariosInventario) 1000

/-- Source: Lei 155/2015 [anexo] art. 50 n.º 1 (vigor 2024-03-01). The payment is made by day 10 of the following month
(here: `pagamento` not after the due date). -/
def comparticipacaoEmDia (ano mes : Nat) (pagamento : Date) : Bool := decide (pagamento ≤ vencimentoMensal ano mes)

/-- Source: Lei 155/2015 [anexo] art. 50 n.º 2 (vigor 2024-03-01). The extraordinary contribution is a percentage (milli-percent)
of the fees invoiced, set yearly by the general assembly on the proposal of the direction. -/
def comparticipacaoExtraordinaria (honorarios : Cents) (percentagemFixadaPelaAG : Rate) : Int := scaled honorarios percentagemFixadaPelaAG

/-- Source: Lei 155/2015 [anexo] art. 50 n.º 4 (vigor 2024-03-01). Compulsory penalty of 1 % of the amount owed for each
day of delay until payment, when the direction applies it; days of delay run from the day after the due date. -/
def sancaoCompulsoria (devida : Cents) (vencimento pagamento : Date) (aplicada : Bool) : Int :=
  if aplicada then scaled devida 1000 * (pagamento.toDays - vencimento.toDays : Nat) else 0

/-- Source: Lei 155/2015 [anexo] art. 51 (vigor 1900-01-01). The communication of the fees invoiced in the previous month
is due by day 10. -/
def comunicacaoDeHonorariosEmDia (ano mes : Nat) (envio : Date) : Bool := decide (envio ≤ vencimentoMensal ano mes)

theorem comunicacao_e_pagamento_mesmo_dia_limite (ano mes : Nat) (d : Date) :
    comunicacaoDeHonorariosEmDia ano mes d = comparticipacaoEmDia ano mes d := rfl

theorem sancao_proporcional_ao_atraso (d : Cents) (v p : Date) :
    sancaoCompulsoria d v p true = d * 1000 * ((p.toDays - v.toDays : Nat) : Int) := by
  simp [sancaoCompulsoria, scaled]

theorem comparticipacao_ordinaria_exclui_inventario (b : Cents) :
    comparticipacaoOrdinaria b b = 0 := by
  simp [comparticipacaoOrdinaria, scaled]

/-! ## Annex art. 53, 54 -/

/-- End of quarter `tri` (1 to 4) of `ano`. -/
def fimDoTrimestre (ano tri : Nat) : Date :=
  match tri with
  | 1 => ⟨ano, 3, 31⟩
  | 2 => ⟨ano, 6, 30⟩
  | 3 => ⟨ano, 9, 30⟩
  | _ => ⟨ano, 12, 31⟩

/-- Source: Lei 155/2015 [anexo] art. 53 n.º 2 (vigor 1900-01-01). The balancing payment is the difference between the
value set yearly by the general assembly and the gross fees invoiced (zero if the fees reach the value). -/
def prestacaoDeReequilibrio (valorFixado honorariosBrutos : Cents) : Cents := max 0 (valorFixado - honorariosBrutos)

/-- Source: Lei 155/2015 [anexo] art. 53 n.º 3 (vigor 1900-01-01). The payment must be requested within ten consecutive
days from the end of the quarter. -/
def pedidoDePrestacaoAtempado (ano tri : Nat) (pedido : Date) : Bool := noPrazo (fimDoTrimestre ano tri) pedido 10

/-- Source: Lei 155/2015 [anexo] art. 53 n.º 1 (vigor 1900-01-01). The payment is delivered within 30 days of the
request. -/
def entregaDaPrestacaoAtempada (pedido entrega : Date) : Bool := noPrazoUtil pedido entrega 30

/-- Source: Lei 155/2015 [anexo] art. 54 n.º 2 (vigor 2024-03-01). The disciplinary council may suspend the balancing
payment until the situation is cured, if the evaluation shows irregularities, deficient installations or lack of
effort and diligence. -/
def podeSuspenderPrestacao (irregularidades instalacoesDeficientes faltaDeEmpenho : Bool) : Bool :=
  irregularidades || instalacoesDeficientes || faltaDeEmpenho

/-- Source: Lei 155/2015 [anexo] art. 54 n.º 3 (vigor 2024-03-01). In the 12 months after a balancing payment is
awarded, no competition may be opened nor a licence granted for a notarial office in the same municipality. -/
def concursoOuLicencaProibidos (atribuicao data : Date) (mesmoMunicipio : Bool) : Bool :=
  mesmoMunicipio && decide (atribuicao < data) && decide (data ≤ addMonths atribuicao 12)

theorem prestacao_nunca_negativa (v h : Cents) : 0 ≤ prestacaoDeReequilibrio v h := by
  unfold prestacaoDeReequilibrio; exact Int.le_max_left _ _

theorem prestacao_decresce_com_honorarios (v h1 h2 : Int) (h : h1 ≤ h2) :
    prestacaoDeReequilibrio v h2 ≤ prestacaoDeReequilibrio v h1 := by
  unfold prestacaoDeReequilibrio
  show max 0 (v - h2) ≤ max 0 (v - h1)
  omega

/-- The request and the delivery, both in time, may take 53 days from the end of the quarter: 31
December 2026, request on 11 January 2027, delivery on 22 February. -/
theorem prestacao_pode_passar_dos_quarenta_dias :
    pedidoDePrestacaoAtempado 2026 4 ⟨2027, 1, 11⟩ = true ∧
    entregaDaPrestacaoAtempada ⟨2027, 1, 11⟩ ⟨2027, 2, 22⟩ = true ∧
    (fimDoTrimestre 2026 4).toDays + 53 = (⟨2027, 2, 22⟩ : Date).toDays := by
  decide +kernel

/-! ## Annex art. 63, 64 -/

/-- Source: Lei 155/2015 [anexo] art. 63 n.º 1 (vigor 2024-03-01). The contribution to the Caixa Notarial de Apoio ao
Inventário is 10 % of the gross fees collected in each inventory process (units of 10^-5 cent). -/
def contribuicaoCaixaInventario (honorariosBrutosCobrados : Cents) : Int := scaled honorariosBrutosCobrados 10000

/-- Source: Lei 155/2015 [anexo] art. 63 n.º 2 (vigor 2024-03-01). It is paid within 10 days after the communication of
art. 64 n.º 1 c). -/
def pagamentoCaixaAtempado (comunicacao pagamento : Date) : Bool := noPrazo comunicacao pagamento 10

/-- Source: Lei 155/2015 [anexo] art. 64 n.º 1 c) (vigor 1900-01-01). The amount of fees collected is communicated within
10 days after the issue of any note of fees or charges. -/
def comunicacaoDeHonorariosDoProcessoAtempada (emissaoDaNota envio : Date) : Bool := noPrazo emissaoDaNota envio 10

/-- Source: Lei 155/2015 [anexo] art. 64 n.º 2 (vigor 1900-01-01). The communication must identify every party who has a
waiver of prior payment of costs or legal aid, and the amount of fees that cannot be charged to them. -/
def comunicacaoCompleta (existemBeneficiarios identificaTodos indicaMontante : Bool) : Bool :=
  !existemBeneficiarios || (identificaTodos && indicaMontante)

/-- Payment may come 21 days after the note, and not only 10 + 10: the communication of a note of
5 November 2026 may wait until Monday the 16th. -/
theorem pagamento_pode_passar_dos_vinte_dias :
    comunicacaoDeHonorariosDoProcessoAtempada ⟨2026, 11, 5⟩ ⟨2026, 11, 16⟩ = true ∧
    pagamentoCaixaAtempado ⟨2026, 11, 16⟩ ⟨2026, 11, 26⟩ = true ∧
    (⟨2026, 11, 5⟩ : Date).toDays + 21 = (⟨2026, 11, 26⟩ : Date).toDays := by
  decide +kernel

theorem inventario_paga_dez_vezes_mais_que_ordinario (h : Cents) :
    contribuicaoCaixaInventario h = 10 * comparticipacaoOrdinaria h 0 := by
  simp [contribuicaoCaixaInventario, comparticipacaoOrdinaria, scaled]
  omega

end Law.Acts.Lei_155_2015.P001
