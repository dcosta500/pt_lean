import Law.Common
import Law.Publico.Contratos
import Law.Prazos.Suspensos
import Law.Fiscal.CPPT

/-!
# Código dos Contratos Públicos (DL n.º 18/2008, anexo) — batch 002: arts. 54-A to 127-B

## Formalized
* Who may take part: arts. 54-A (reserved contracts), 55 (impediments).
* Bids and jury: arts. 65 (bid validity), 68 (jury), 72 (clarifications and cure of irregularities).
* Award: arts. 78 (award notice), 79 (grounds for not awarding).
* From award to signature: arts. 85, 86 (qualification documents), 87-A (other lapses), 90, 91 (caução),
  93 (third-party commitments), 96 (content of the contract), 101, 102 (draft), 104 (signature), 107 (archive).
* Consulta prévia and ajuste direto: arts. 115, 116, 120, 122, 123, 127-B.

## Modelling choices
* Money is in cents (`Nat`). EU thresholds and contract types come from `Law.Publico.Contratos` (art. 474).
* Days are day numbers (`Date.toDays`). Art. 470 n.º 1 sends the deadlines of contract formation to
  art. 87 of the CPA: the day of the event is excluded and the count stops on Saturdays, Sundays and
  holidays. `cpaEnd calendario false s k` is the last day of such a deadline, with the national
  calendar (`Law.Prazos.calendario`). Municipal holidays and tolerância de ponto are left out, so a
  real deadline can end later. For a minimum notice counted back from an act (arts. 104 n.º 3 and
  120 n.º 1) the effect of a day left out is the opposite: the last day for the notice is earlier.
  Art. 470 n.º 3 makes only the deadlines to submit bids, applications and solutions continuous.
* Periods in months or years end on the corresponding day, or on the last day of a shorter month (`addMeses`). The CPA
  has no rule for this, and its art. 87 c) cannot be applied to a period counted in months.
* "Há menos de três anos" is strict: the third anniversary is already outside.
* Judgments the law leaves open ("falta grave", "interesse transfronteiriço certo", "facto imputável") are `Bool` inputs.

## Readings
* Art. 55 n.º 1 h): the five years run from the date the sentence became final. In b) the text ties "há menos de três
  anos" to the crime ("cometido"), not to the sentence.
* Art. 55 n.º 3 a) "A dívida não exceda 10 000 €": one ceiling for tax and social security together, or one for each
  creditor. This is the parameter `LeituraDivida`; they differ only if both debts exist (`leituras_divida_coincidem`).
* Art. 54-A n.º 1 c): "de uso corrente" is applied to goods as well as services.
* Art. 78 n.º 1: "30 dias após a celebração" may be working days (art. 470 n.º 1) or calendar days
  (if the notice is no longer part of the formation of the contract). This is the parameter
  `Contagem`. In calendar days the Code's rule for the execution phase is followed (art. 471 n.º 1
  a), b) and d)): an end on a Saturday, Sunday or holiday «transfere-se para o 1.º dia útil
  seguinte». The other reading, for a contract that art. 471 does not cover, is Código Civil
  art. 279 e), where a Saturday does not move.
* Art. 65: the 66 days count in working days, by art. 470 n.º 1 (CPA art. 87). Art. 470 n.º 3 makes
  continuous only the deadlines to submit bids, applications and solutions.
* Art. 78 n.º 4: the words "quando o anúncio ... desse sistema tenha sido publicado" qualify only the dynamic
  purchasing system. Framework agreements follow the condition of n.º 1 itself.
* Art. 55 n.º 1 g): the three years run from the use of the undeclared labour, not from the sanction.
* Art. 55 n.º 3: `impedido` takes the facts of n.º 3 (entity authorizes, declaration given) and computes the authorization with
  `autorizadoN3`; it is not a free input.
* Art. 122 n.º 1: "salvo no caso previsto no n.º 4 do artigo 67.º" is read as an exception to the ranking only; the three-day
  period for the report stays.
* Art. 96 n.º 7 is applied only to contracts reduced to writing, because n.º 1 is.
* Arts. 104 n.º 3 a) and 120 n.º 1, «antecedência mínima»: the days are counted back from the act.
  There are at least 5 or 3 working days from the day of the notice, which counts, to the eve of
  the signature or of the session. The 3 days of art. 104 n.º 3 b) are the period given to sign,
  and not a notice.

## Findings
* Art. 78 n.º 2 (`anuncio_78_n2_letra_morta`): it lists the ajustes diretos of arts. 24 n.º 1 b), 25 n.º 1 b) and 26 n.º 1 b), but
  those need an estimated value below the EU threshold and n.º 2 needs a price at or above the same threshold. The duty
  arises only if the price exceeds the estimated value. Art. 24 n.º 1 b) ("contratos de valor inferior aos limiares") has the
  same shape and is covered by the theorem. Art. 17 n.º 1 defines the estimated value as an estimate, not as a cap, so the
  duty is not strictly impossible; it needs a price above the estimate.
  Reading: arts. 25 n.º 1 b) and 26 n.º 1 b) say "valor estimado"; art. 24 n.º 1 b) says
  only "valor", read as the estimated value (art. 17 n.º 2). If it meant the price, the duty would
  be impossible for 24 n.º 1 b). The caps are those of art. 474 n.º 3, and for 24 n.º 1 b) those
  of n.º 4 in the special sectors ("consoante o caso").
* Art. 91 n.º 4 (`art91_omite_proposta_seguinte`): the duty to award to the next bid covers only "o caso previsto no
  n.º 1" (failure attributable to the awardee). If the award lapses under n.º 3 (not attributable, extra time missed), no
  paragraph says it, while art. 86 n.º 6 covers "os números anteriores". (N.º 3 also speaks of "documentos em falta",
  words of art. 86 n.º 4 that do not fit a caução.)
  Reading: it depends on taking "o caso previsto no n.º 1" literally. If it means the failure to
  provide the caução, which n.º 3 also describes ("nos termos do n.º 1"), n.º 4 covers n.º 3 too
  and arts. 86 and 91 agree.
* Art. 96 n.º 6 vs art. 102 n.º 4 (`ajustamento_confirmado_cede_a_proposta`): an adjustment that removes a term of the bid
  becomes part of the contract when confirmed against the awardee's refusal, but n.º 6 lets only adjustments
  "aceites pelo adjudicatário" prevail over the bid. Read literally, the removed term wins. Reading art. 102 n.º 4 as a
  special rule avoids this.
* Art. 55 n.º 3 vs art. 81 n.º 1 (`autorizado_nao_comprova_81`): an operator with a debt of up to 10 000 € can be
  authorized to take part, but the awardee must still prove that it is not in the situations of alíneas d) and e), with no
  exception for authorized operators. Arts. 70 n.º 2 c) and 87-A n.º 1 have the same silence. It depends on a
  literal reading: n.º 3 b) ("caso celebre contrato") shows that the contract was meant to be possible.
  Art. 81 n.º 10 only changes who obtains the documents. Art. 55-A n.º 2 does not cover d) and e).

## Observed, not counted as findings
* Art. 55 n.º 1 b): the impediment can never arise if the sentence becomes final three or more years after the crime
  (`alineaB_esgotada`).
* Art. 93 has no rule for failures that are not attributable to the awardee, unlike arts. 86 and 91
  (`compromissos_sem_prazo_adicional`).
* Art. 107 n.º 1: the four years run from the signature. A procedure that ends without a contract has no starting date,
  although g) lists the causes of non-award.
* Art. 123 n.º 1 already allows three days, so art. 161-B n.º 1 b) ("reduzir para três dias") adds nothing to the
  consulta prévia especial, to which art. 127-A n.º 3 applies it.

## Left out
* Coimas for these breaches (arts. 456 to 458), art. 55-A (an input in art. 87-A), the model forms of the notices,
  competence and signature formalities, and the general rule on damages of art. 87-A n.º 4.
-/

namespace Law.Acts.DL_18_2008.P002

open Law.Publico.Contratos (Entidade Tipo euThr cpThr euThrConcessao euThrSocial euThrSectorBens)
open Law.Prazos (calendario cpaEnd roll addC W Adequate opn_sub_biz biz_sub_bizW bizW bizW_bounds
  cpa_transfer_idle cpa_weekend_floor addC_hit addC_add addC_mono_k addC_mono_s addC_strict addC_sub
  roll_ge roll_mono firstFrom_le_of)
open Law.Fiscal.CPPT (open_within_ten)

/-! ## Dates -/

/-- The same day `k` months later, or the last day of that month if it has no such day. -/
def addMeses (t : Date) (k : Nat) : Date :=
  let z := t.y * 12 + (t.m - 1) + k
  let y := z / 12
  let m := z % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- "Há menos de `anos` anos": `facto` is not after `hoje`, and its anniversary number `anos` has not been reached. -/
def haMenosDe (anos : Nat) (facto hoje : Date) : Bool :=
  decide (facto ≤ hoje) && decide (hoje < addMeses facto (12 * anos))

/-! ## Working days (art. 470 n.º 1) -/

/-- There is a working day within every ten days, so the search for the next one finds it. -/
theorem biz_adequado : Adequate calendario.biz := fun d =>
  let ⟨z, h1, h2, h3⟩ := open_within_ten (d + 1)
  ⟨z, by omega, by unfold W; omega, opn_sub_biz _ _ h3⟩

/-- The transfer of art. 87 f) is idle: a period of working days ends on the last day counted. -/
theorem prazo_uteis_eq (s : Nat) {k : Nat} (hk : 1 ≤ k) :
    cpaEnd calendario false s k = addC calendario.biz s k := by
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  exact cpa_transfer_idle calendario (fun _ => rfl) biz_adequado s j

theorem prazo_uteis_mono (s : Nat) {j k : Nat} (h : j ≤ k) :
    cpaEnd calendario false s j ≤ cpaEnd calendario false s k :=
  roll_mono _ (addC_mono_k _ _ h)

theorem prazo_uteis_mono_dia {s t : Nat} (h : s ≤ t) (k : Nat) :
    cpaEnd calendario false s k ≤ cpaEnd calendario false t k :=
  roll_mono _ (addC_mono_s _ h k)

/-! ## Art. 54-A: reserved contracts -/

inductive ObjetoReserva
  /-- "locação ou aquisição de bens móveis ou aquisição de serviços" -/
  | bensOuServicos (e : Entidade)
  | empreitada
  | concessaoObrasPublicas
  | concessaoServicos
  | outro
  deriving DecidableEq, Repr

structure ContratoReserva where
  objeto : ObjetoReserva
  /-- estimated value, in cents -/
  valor : Nat
  /-- goods or services "de uso corrente" -/
  usoCorrente : Bool
  /-- the contract shows an "interesse transfronteiriço certo" -/
  interesseTransfronteiricoCerto : Bool
  /-- procedure of an entidade intermunicipal, associação de autarquias locais, autarquia local or empresa local -/
  promotorLocal : Bool
  deriving DecidableEq, Repr

/-- The four groups for which participation can be reserved (n.º 1 a) to d)). -/
inductive Reserva | insercaoSocial | pme | territorio | startup
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 54-A n.º 1 (vigor 1900-01-01). May this contract be reserved for this group? a) always; b) goods/services below 474 n.º 3 b)/c), works and concessions below 500 000 €; c) local promoters, current use, below 474 n.º 3 c); d) goods/services below 474 n.º 3 b)/c); c) and d) need no certain cross-border interest. -/
def reservaAdmissivel (r : Reserva) (c : ContratoReserva) : Bool :=
  match r, c.objeto with
  | .insercaoSocial, _ => true
  | .pme, .bensOuServicos e => decide (c.valor < euThr (.bens e))
  | .pme, .empreitada | .pme, .concessaoObrasPublicas | .pme, .concessaoServicos => decide (c.valor < 50000000)
  | .territorio, .bensOuServicos _ =>
      c.promotorLocal && c.usoCorrente && decide (c.valor < euThr (.bens .outra)) && !c.interesseTransfronteiricoCerto
  | .startup, .bensOuServicos e => decide (c.valor < euThr (.bens e)) && !c.interesseTransfronteiricoCerto
  | _, _ => false

structure CandidatoReserva where
  /-- main object is "a integração social e profissional de pessoas com deficiência ou desfavorecidas" -/
  objetoIntegracaoSocial : Bool
  trabalhadores : Nat
  /-- workers with a duly recognized disability, or disadvantaged (each counted once) -/
  trabalhadoresDeficientesOuDesfavorecidos : Nat
  /-- micro, small or medium enterprise, "devidamente certificada" -/
  pmeCertificada : Bool
  /-- seat and effective activity in the territory of the entidade intermunicipal of the contracting entity -/
  sedeEAtividadeNoTerritorio : Bool
  /-- recognized under art. 2 of Lei 21/2023 -/
  startupReconhecida : Bool
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 54-A n.º 1 (vigor 1900-01-01). Who can be candidate or bidder when the procedure is reserved; in a), at least 30 % of the workers must be disabled or disadvantaged. -/
def elegivelReserva (r : Reserva) (x : CandidatoReserva) : Bool :=
  match r with
  | .insercaoSocial => x.objetoIntegracaoSocial
      && decide (30 * x.trabalhadores ≤ 100 * x.trabalhadoresDeficientesOuDesfavorecidos)
  | .pme => x.pmeCertificada
  | .territorio => x.sedeEAtividadeNoTerritorio
  | .startup => x.startupReconhecida

/-- Source: DL 18/2008 [anexo] art. 54-A n.º 2 (vigor 1900-01-01). When participation is reserved, the notice must refer to this article. -/
def anuncioReservaRegular (reservado anuncioRefereArt54A : Bool) : Bool := !reservado || anuncioRefereArt54A

/-- The only reservation open to works and concessions of 500 000 € or more is the one of a), which has no ceiling. -/
theorem obras_acima_500k_so_insercaoSocial (c : ContratoReserva) (r : Reserva)
    (ho : c.objeto = .empreitada ∨ c.objeto = .concessaoObrasPublicas ∨ c.objeto = .concessaoServicos)
    (hv : 50000000 ≤ c.valor) : reservaAdmissivel r c = true ↔ r = .insercaoSocial := by
  have hn : ¬ c.valor < 50000000 := by omega
  rcases ho with h | h | h <;> cases r <;> simp [reservaAdmissivel, h, hn]

/-- The bar on contracts with certain cross-border interest does not protect much: whenever a contract could be
reserved for start-ups, it could also be reserved for SMEs, and b) has no such bar. -/
theorem startup_implica_pme (c : ContratoReserva) (h : reservaAdmissivel .startup c = true) :
    ∀ t : Bool, reservaAdmissivel .pme { c with interesseTransfronteiricoCerto := t } = true := by
  intro t
  cases ho : c.objeto <;> simp_all [reservaAdmissivel]

/-! ## Art. 55: impediments -/

/-- To whom the facts of alíneas b), c) and h) are attributed (n.º 5). -/
inductive Imputacao
  | propriaEntidade
  /-- member of the bodies of "administração, direção ou gerência" who is in office -/
  | titularEmFuncoes
  | titularCessado
  | terceiro
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 55 n.º 5 (vigor 2026-10-01). Facts of b), c) and h) count when attributed to the entity itself or to the holders of its management bodies who are in office. -/
def Imputacao.gera : Imputacao → Bool
  | .propriaEntidade | .titularEmFuncoes => true
  | .titularCessado | .terceiro => false

/-- The crimes of n.º 1 h) i) to vi). -/
inductive CrimeH
  | organizacaoCriminosa | corrupcao | fraude | branqueamentoOuFinanciamentoTerrorismo | terrorismo
  | trabalhoInfantilOuTrafico
  deriving DecidableEq, Repr

/-- A conviction by a final sentence. -/
structure Condenacao where
  cometido : Date
  transito : Date
  afetaHonorabilidadeProfissional : Bool
  crimeH : Option CrimeH
  imputacao : Imputacao
  deriving DecidableEq, Repr

/-- An administrative sanction in professional matters. -/
structure SancaoProfissional where
  faltaGrave : Bool
  praticada : Date
  imputacao : Imputacao
  deriving DecidableEq, Repr

/-- The consequences that l) requires. -/
inductive ConsequenciaL
  | resolucaoPorIncumprimento | indemnizacao | sancoesNoMaximoDo329 | outrasEquivalentes
  deriving DecidableEq, Repr

structure Deficiencia where
  data : Date
  significativaOuPersistente : Bool
  consequencia : Option ConsequenciaL
  deriving DecidableEq, Repr

structure Divida where
  /-- in cents; 0 if there is no debt -/
  montante : Nat
  /-- one of the situations of art. 208 n.º 2 of the Código Contributivo, or of art. 177-A n.º 1 b) to d) of the CPPT -/
  situacaoEquiparada : Bool
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 55 n.º 2 (vigor 2026-10-01). A debtor is in order when there is no debt, or the debt is in one of the situations of art. 208 n.º 2 CRCSPSS or art. 177-A n.º 1 b) to d) CPPT. -/
def Divida.regularizada (d : Divida) : Bool := d.montante == 0 || d.situacaoEquiparada

structure Operador where
  insolventeOuEmLiquidacaoDissolucaoCessacao : Bool
  /-- covered by, or waiting for, a restructuring agreement or recovery plan provided for in the law -/
  acordoOuPlanoDeRecuperacao : Bool
  condenacoes : List Condenacao
  sancoesProfissionais : List SancaoProfissional
  /-- social security, in Portugal or in the State of nationality or main establishment -/
  segurancaSocial : Divida
  /-- taxes, likewise -/
  impostos : Divida
  /-- f): periods (first and last day) of bans on taking part in public procurement, art. 460 included -/
  proibicoes : List (Date × Date)
  /-- g): dates of the use of undeclared labour that was sanctioned -/
  trabalhoNaoDeclarado : List Date
  /-- i): helped to prepare the procedure documents, with an advantage that distorts competition -/
  assessoriaComVantagem : Bool
  /-- j) -/
  influenciaIndevidaOuInformacaoErronea : Bool
  /-- k): a conflict of interest exists -/
  conflitoDeInteresses : Bool
  /-- k): less severe measures (those of n.º 4, for instance) can effectively correct it -/
  conflitoCorrigivel : Bool
  deficiencias : List Deficiencia
  /-- m) -/
  fortesIndiciosFalsearConcorrencia : Bool
  deriving DecidableEq, Repr

inductive Alinea55 | a | b | c | d | e | f | g | h | i | j | k | l | m
  deriving DecidableEq, Repr

/-- b) of art. 55 n.º 1, for one conviction. -/
def Condenacao.alineaB (c : Condenacao) (hoje : Date) : Bool :=
  decide (c.transito ≤ hoje) && c.afetaHonorabilidadeProfissional && haMenosDe 3 c.cometido hoje && c.imputacao.gera

/-- h) of art. 55 n.º 1, for one conviction. -/
def Condenacao.alineaH (c : Condenacao) (hoje : Date) : Bool :=
  c.crimeH.isSome && haMenosDe 5 c.transito hoje && c.imputacao.gera

/-- Source: DL 18/2008 [anexo] art. 55 n.º 1 (vigor 2026-10-01). Whether the operator is, on the day `hoje`, in the situation of each alínea a) to m), before any authorization of n.º 3. -/
def naSituacao (o : Operador) (hoje : Date) : Alinea55 → Bool
  | .a => o.insolventeOuEmLiquidacaoDissolucaoCessacao && !o.acordoOuPlanoDeRecuperacao
  | .b => o.condenacoes.any (·.alineaB hoje)
  | .c => o.sancoesProfissionais.any fun s => s.faltaGrave && haMenosDe 3 s.praticada hoje && s.imputacao.gera
  | .d => !o.segurancaSocial.regularizada
  | .e => !o.impostos.regularizada
  | .f => o.proibicoes.any fun p => decide (p.1 ≤ hoje) && decide (hoje ≤ p.2)
  | .g => o.trabalhoNaoDeclarado.any (haMenosDe 3 · hoje)
  | .h => o.condenacoes.any (·.alineaH hoje)
  | .i => o.assessoriaComVantagem
  | .j => o.influenciaIndevidaOuInformacaoErronea
  | .k => o.conflitoDeInteresses && !o.conflitoCorrigivel
  | .l => o.deficiencias.any fun x => x.significativaOuPersistente && x.consequencia.isSome && haMenosDe 3 x.data hoje
  | .m => o.fortesIndiciosFalsearConcorrencia

/-- "A dívida não exceda 10 000 €": both debts together, or each one. -/
inductive LeituraDivida | total | porCredor
  deriving DecidableEq, Repr

/-- The part of a debt that is not in order. -/
def Divida.irregular (d : Divida) : Nat := if d.regularizada then 0 else d.montante

/-- Source: DL 18/2008 [anexo] art. 55 n.º 3 (vigor 2026-10-01). The contracting entity may authorize an operator whose debts are not in order if the debt is at most 10 000 € and the operator declares on its honour that it assigns the credit and authorizes the retention. -/
def autorizadoN3 (l : LeituraDivida) (o : Operador) (entidadeAutoriza declaracaoCessaoERetencao : Bool) : Bool :=
  entidadeAutoriza && declaracaoCessaoERetencao &&
    match l with
    | .total => decide (o.segurancaSocial.irregular + o.impostos.irregular ≤ 1000000)
    | .porCredor => decide (o.segurancaSocial.irregular ≤ 1000000) && decide (o.impostos.irregular ≤ 1000000)

/-- The alíneas that n.º 3 does not touch. -/
def outrasAlineas : List Alinea55 := [.a, .b, .c, .f, .g, .h, .i, .j, .k, .l, .m]

/-- Source: DL 18/2008 [anexo] art. 55 n.ºs 1 and 3 (vigor 2026-10-01). An operator cannot take part if it is in any situation of n.º 1, except that d) and e) do not exclude an operator authorized under n.º 3: the entity authorizes, the debt is at most 10 000 € and the declaration is given (`autorizadoN3`). -/
def impedido (l : LeituraDivida) (o : Operador) (hoje : Date) (entidadeAutoriza declaracaoCessaoERetencao : Bool) : Bool :=
  outrasAlineas.any (naSituacao o hoje) ||
    ((naSituacao o hoje .d || naSituacao o hoje .e) && !autorizadoN3 l o entidadeAutoriza declaracaoCessaoERetencao)

/-- Source: DL 18/2008 [anexo] art. 55 n.º 1 (vigor 2026-10-01). "... ou integrar qualquer agrupamento": one impeded member is enough to taint the group. Each member comes with its own authorization (entity authorizes, declaration given). -/
def agrupamentoImpedido (l : LeituraDivida) (membros : List (Operador × Bool × Bool)) (hoje : Date) : Bool :=
  membros.any fun x => impedido l x.1 hoje x.2.1 x.2.2

/-- What the awardee must prove under art. 81 n.º 1: that it is not in the situations of art. 55 n.º 1 b), d), e) and h). -/
def podeComprovar81 (o : Operador) (hoje : Date) : Bool :=
  !([Alinea55.b, .d, .e, .h].any (naSituacao o hoje))

/-- The two readings of the 10 000 € ceiling agree unless both debts are irregular. -/
theorem leituras_divida_coincidem (o : Operador) (x y : Bool)
    (h : o.segurancaSocial.irregular = 0 ∨ o.impostos.irregular = 0) :
    autorizadoN3 .total o x y = autorizadoN3 .porCredor o x y := by
  rcases h with h | h <;> simp [autorizadoN3, h]

/-- The total reading is the stricter one, and 6 000 € owed to each creditor separates them. -/
theorem leituras_divida_diferem :
    (∀ o x y, autorizadoN3 .total o x y = true → autorizadoN3 .porCredor o x y = true) ∧
    ∃ o, autorizadoN3 .total o true true = false ∧ autorizadoN3 .porCredor o true true = true := by
  constructor
  · intro o x y h
    simp [autorizadoN3] at h ⊢
    obtain ⟨h1, h2⟩ := h
    exact ⟨h1, by omega, by omega⟩
  · exact ⟨⟨false, false, [], [], ⟨600000, false⟩, ⟨600000, false⟩, [], [], false, false, false, false, [], false⟩, by decide⟩

/-- Finding: an operator authorized under n.º 3 can take part, but cannot give the proof that art. 81 n.º 1 asks of the
awardee, because it still is in the situation of d) or e). -/
theorem autorizado_nao_comprova_81 (l : LeituraDivida) (o : Operador) (hoje : Date)
    (hde : naSituacao o hoje .d = true ∨ naSituacao o hoje .e = true)
    (hout : outrasAlineas.any (naSituacao o hoje) = false)
    (ha : autorizadoN3 l o true true = true) :
    impedido l o hoje true true = false ∧ podeComprovar81 o hoje = false := by
  refine ⟨by simp [impedido, hout, ha], ?_⟩
  rcases hde with h | h <;> simp [podeComprovar81, h]

/-- In b) the three years run from the crime. If the sentence becomes final three or more years after it, b) never
applies, however recent the sentence is. -/
theorem alineaB_esgotada (c : Condenacao) (h : addMeses c.cometido 36 ≤ c.transito) (hoje : Date) :
    c.alineaB hoje = false := by
  by_cases ht : c.transito ≤ hoje
  · have hn : ¬ hoje < addMeses c.cometido (12 * 3) := by
      change (addMeses c.cometido 36).key ≤ c.transito.key at h
      change c.transito.key ≤ hoje.key at ht
      change ¬ hoje.key < (addMeses c.cometido 36).key
      omega
    simp [Condenacao.alineaB, haMenosDe, hn]
  · simp [Condenacao.alineaB, ht]

/-! ## Arts. 65, 68 and 72: bids and jury -/

/-- Source: DL 18/2008 [anexo] art. 65 (vigor 1900-01-01). Last day on which bidders are bound: 66 days from the end of the deadline to submit bids, or the longer period fixed in the programme or invitation (a shorter one has no effect). -/
def fimManutencaoProposta (termoApresentacao : Nat) (fixado : Option Nat) : Nat :=
  cpaEnd calendario false termoApresentacao (max 66 (fixado.getD 66))

/-- Counted in working days, the 66 days are at least 92 calendar days, and holidays add to them. -/
theorem manutencao_min_dias_corridos (t : Nat) : t + 92 ≤ fimManutencaoProposta t none := by
  have h := cpa_weekend_floor calendario t 66 (by omega)
  simpa [fimManutencaoProposta] using h

/-- Bids due on 31 March 2026: with Good Friday, 1 May, Corpo de Deus and 10 June, the bidders are
bound until 7 July, 98 days later. -/
example : fimManutencaoProposta (Date.toDays ⟨2026, 3, 31⟩) none = Date.toDays ⟨2026, 7, 7⟩ := by
  decide +kernel

/-- Source: DL 18/2008 [anexo] art. 68 n.º 1 (vigor 1900-01-01). The jury takes office on the working day after the notice is sent for publication or the invitation is sent. -/
def inicioFuncoesJuri (envioAnuncioOuConvite : Nat) : Nat :=
  cpaEnd calendario false envioAnuncioOuConvite 1

/-- A vote of the jury. Experts may attend, but have no vote (n.º 6). -/
structure Deliberacao where
  membrosEfetivos : Nat
  presentes : Nat
  favor : Nat
  contra : Nat
  fundamentada : Bool
  /-- the reasons of every dissenting member are in the minutes -/
  razoesDosVencidosEmAta : Bool
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 68 n.ºs 2, 3 and 4 (vigor 1900-01-01). The jury works only with as many members present as effective members, nobody abstains, decisions give reasons, and the minutes record the reasons of dissenting members. -/
def Deliberacao.regular (d : Deliberacao) : Bool :=
  d.presentes == d.membrosEfetivos && d.favor + d.contra == d.presentes && d.fundamentada
    && (min d.favor d.contra == 0 || d.razoesDosVencidosEmAta)

/-- Source: DL 18/2008 [anexo] art. 68 n.º 3 (vigor 1900-01-01). Decisions are taken by majority of votes. -/
def Deliberacao.aprovada (d : Deliberacao) : Bool := d.regular && decide (d.contra < d.favor)

/-- With the odd number of members that art. 67 n.º 1 requires, the full quorum and the ban on abstention make a tie
impossible: every regular vote either passes or has a majority against. -/
theorem juri_sem_empate (d : Deliberacao) (hr : d.regular = true) (himpar : d.membrosEfetivos % 2 = 1) :
    d.favor ≠ d.contra := by
  simp [Deliberacao.regular] at hr
  obtain ⟨⟨⟨h1, h2⟩, _⟩, _⟩ := hr
  omega

/-- Source: DL 18/2008 [anexo] art. 72 n.º 2 (vigor 2026-10-01). Clarifications become part of the bid unless they contradict its documents, alter or complete its attributes, or try to fill omissions that lead to exclusion under art. 70 n.º 3 a). -/
def esclarecimentoIntegraProposta (contrariaDocumentos alteraOuCompletaAtributos visaSuprirOmissaoExcludente : Bool) : Bool :=
  !contrariaDocumentos && !alteraOuCompletaAtributos && !visaSuprirOmissaoExcludente

/-- Formal irregularities named in art. 72 n.º 3; the list is not closed ("incluindo, designadamente"). -/
inductive Irregularidade
  /-- a) missing or wrong documents that only prove facts or qualities; the declarations of annexes I and V and the
  European Single Procurement Document count as such -/
  | documentoComprovativo (factosAnterioresAApresentacao : Bool)
  /-- b) -/
  | faltaTraducao
  /-- c) -/
  | assinaturaEmFaltaOuInsuficiente
  | outra (formal : Bool)
  deriving DecidableEq, Repr

def Irregularidade.formal : Irregularidade → Bool
  | .documentoComprovativo anteriores => anteriores
  | .faltaTraducao | .assinaturaEmFaltaOuInsuficiente => true
  | .outra f => f

/-- Source: DL 18/2008 [anexo] art. 72 n.º 3 (vigor 2026-10-01). The jury must ask for the cure of formal irregularities that need it, if the cure cannot change the content and respects equal treatment and competition. -/
def deveSolicitarSuprimento (i : Irregularidade) (careceDeSuprimento podeModificarConteudo
    desrespeitaIgualdadeOuConcorrencia : Bool) : Bool :=
  i.formal && careceDeSuprimento && !podeModificarConteudo && !desrespeitaIgualdadeOuConcorrencia

/-- Source: DL 18/2008 [anexo] art. 72 n.º 3 (vigor 2026-10-01). The cure is in time if made within the period the jury fixed, which cannot exceed five days. A signature is cured by a signed ratification limited to documents already submitted (c)). -/
def suprimentoRegular (i : Irregularidade) (pedido prazoFixado entrega : Nat)
    (ratificacaoAssinadaELimitada : Bool) : Bool :=
  decide (prazoFixado ≤ 5) && decide (entrega ≤ cpaEnd calendario false pedido prazoFixado) &&
    (i != .assinaturaEmFaltaOuInsuficiente || ratificacaoAssinadaELimitada)

/-- Source: DL 18/2008 [anexo] art. 72 n.º 4 (vigor 2026-10-01). The jury corrects slips of writing or calculation on its own motion when both the error and its correction are evident to anyone. -/
def retificacaoOficiosa (erroDeEscritaOuCalculo erroEvidente correcaoEvidente : Bool) : Bool :=
  erroDeEscritaOuCalculo && erroEvidente && correcaoEvidente

/-- Source: DL 18/2008 [anexo] art. 72 n.º 5 (vigor 2026-10-01). Requests under n.ºs 1 and 3 and their answers must be on the electronic platform, and all candidates and bidders notified at once. -/
def publicidadeEsclarecimentos (pedidoNaPlataforma respostaNaPlataforma todosNotificadosDeImediato : Bool) : Bool :=
  pedidoNaPlataforma && respostaNaPlataforma && todosNotificadosDeImediato

/-! ## Art. 78: award notice -/

/-- Grounds of ajuste direto in arts. 24 to 27 that are in force. -/
inductive Fundamento
  | art24a | art24b | art24c | art24d | art24e
  | art25a | art25b | art25c
  | art26n1a | art26n1b | art26n1c | art26n1d | art26n1e | art26n1f
  | art26n2
  | art27a | art27b | art27c | art27d | art27e | art27g | art27h | art27i | art27j
  /-- arts. 19 to 21 (value), or any other ground -/
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 78 n.º 2 (vigor 2026-10-01). The grounds listed there: 24 n.º 1 a) to c) and e); 25 n.º 1 a) and b); 26 n.º 1 a) to d) and n.º 2; 27 n.º 1 a), c) and d). -/
def Fundamento.abrangidoN2 : Fundamento → Bool
  | .art24a | .art24b | .art24c | .art24e | .art25a | .art25b | .art26n1a | .art26n1b | .art26n1c | .art26n1d
  | .art26n2 | .art27a | .art27c | .art27d => true
  | _ => false

/-- Source: DL 18/2008 [anexo] art. 78 n.º 2 a) to c) (vigor 2026-10-01). Threshold by contract: 474 n.º 3 a) for works, c) for goods and services, b) when the contracting entity is the State; none for other contracts. -/
def limiar78N2 : Tipo → Option Nat
  | .obras => some (euThr .obras)
  | .bens .estado => some (euThr (.bens .estado))
  | .bens .outra => some (euThr (.bens .outra))
  | .outros => none

/-- Source: DL 18/2008 [anexo] art. 78 n.º 3 (vigor 2026-10-01). Thresholds for contracts that directly and mainly concern water, energy, transport or postal activities of art. 7 entities: 474 n.º 4 a) for works (5 404 000 €, the same as n.º 3 a)), b) for goods and services. -/
def limiar78N3 : Tipo → Option Nat
  | .obras => some 540400000
  | .bens _ => some euThrSectorBens
  | .outros => none

def limiar78 (t : Tipo) (setorEspecial : Bool) : Option Nat := if setorEspecial then limiar78N3 t else limiar78N2 t

/-- How the contract was formed. -/
inductive Formacao
  /-- n.º 1: any procedure advertised, or not, in the JOUE (framework agreements included, n.º 4) -/
  | procedimento (anuncioJOUE : Bool)
  | ajusteDireto (f : Fundamento)
  /-- n.º 4: contract under a dynamic purchasing system -/
  | sistemaAquisicaoDinamico (anuncioInstituicaoNoJOUE : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 78 n.ºs 1 to 4 (vigor 2026-10-01). Must the award be announced in the JOUE? Yes after a JOUE notice (of the procedure, or of the dynamic system), and after the listed ajustes diretos with a price at or above the threshold. -/
def anuncioAdjudicacaoObrigatorio (f : Formacao) (t : Tipo) (setorEspecial : Bool) (preco : Nat) : Bool :=
  match f with
  | .procedimento j => j
  | .sistemaAquisicaoDinamico j => j
  | .ajusteDireto g => g.abrangidoN2 && match limiar78 t setorEspecial with
      | some l => decide (l ≤ preco)
      | none => false

/-- Counting of the 30 days of art. 78 (see the header). -/
inductive Contagem | uteis | corridos
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 470 n.º 1 (vigor 2018-01-01) and art. 471 n.º 1 a), b) and d)
(vigor 1900-01-01). Working days, or continuous days whose end passes a Saturday, Sunday or
holiday. -/
def Contagem.fimPrazo (c : Contagem) (s k : Nat) : Nat :=
  match c with
  | .uteis => cpaEnd calendario false s k
  | .corridos => roll calendario.opn (s + k)

/-- Source: DL 18/2008 [anexo] art. 78 n.º 1 (vigor 2026-10-01). Last day to publish the award notice: 30 days after the contract is signed. -/
def fimAnuncioAdjudicacao (c : Contagem) (celebracao : Nat) : Nat := c.fimPrazo celebracao 30

/-- Source: DL 18/2008 [anexo] art. 78 n.º 5 (vigor 2026-10-01). Contracts under a framework agreement or dynamic system: if the prices of a quarter add up to more than the threshold of n.º 2, a notice is due within 30 days after the end of the quarter. `none` if no notice is due. -/
def anuncioTrimestral (c : Contagem) (t : Tipo) (precosDoTrimestre : List Nat) (fimDoTrimestre : Nat) : Option Nat :=
  match limiar78N2 t with
  | some l => if l < precosDoTrimestre.sum then some (c.fimPrazo fimDoTrimestre 30) else none
  | none => none

/-- Source: DL 18/2008 [anexo] art. 78 n.ºs 6 and 7 (vigor 2026-10-01). Extra content: concessions also need the notices of arts. 32 and 33 of Directive 2014/23/UE; after a prior or periodic notice, if no more contracts will be signed in its period, the award notice must say so. -/
def conteudoAnuncioRegular (concessao anunciosDiretiva23 publicitadoPorPreInformacao semMaisContratos
    indicaSemMaisContratos : Bool) : Bool :=
  (!concessao || anunciosDiretiva23) &&
    (!(publicitadoPorPreInformacao && semMaisContratos) || indicaSemMaisContratos)

/-- The value ceilings that arts. 24 n.º 1 b), 25 n.º 1 b) and 26 n.º 1 b) set for these grounds.
The State gets the threshold of 474 n.º 3 b) and the others that of c), which is the wider reading
of "inferior aos limiares referidos nas alíneas b) e c)".
`setor` picks the ceiling of art. 24 n.º 1 b), by its "consoante o caso": in the special sectors,
the ceiling of art. 474 n.º 4; outside them, that of art. 474 n.º 3. -/
def valorPermitidoPeloFundamento (f : Fundamento) (t : Tipo) (setor : Bool)
    (estimado : Nat) : Bool :=
  match f, t with
  -- art. 24 n.º 1 b): "n.ºs 2, 3 ou 4 ... consoante o caso", n.º 4 in the special sectors
  | .art24b, .obras => decide (estimado < euThr .obras)
  | .art24b, .bens e => decide (estimado < if setor then euThrSectorBens else euThr (.bens e))
  | .art24b, .outros => false
  | .art25b, .obras => decide (estimado < euThr .obras)
  | .art25b, _ => false
  | .art26n1b, .bens e => decide (estimado < euThr (.bens e))
  | .art26n1b, _ => false
  | _, _ => true

/-- Finding: for the value-capped grounds of arts. 24 n.º 1 b), 25 n.º 1 b) and 26 n.º 1 b), n.º 2 never requires a notice as long as the
price does not exceed the estimated value, in the general regime and in the special sectors. -/
theorem anuncio_78_n2_letra_morta (f : Fundamento) (hf : f = .art24b ∨ f = .art25b ∨ f = .art26n1b) (t : Tipo) (setor : Bool)
    (estimado preco : Nat) (hp : preco ≤ estimado)
    (hv : valorPermitidoPeloFundamento f t setor estimado = true) :
    anuncioAdjudicacaoObrigatorio (.ajusteDireto f) t setor preco = false := by
  rcases hf with rfl | rfl | rfl <;> cases t <;> (try rename_i e; cases e) <;> cases setor <;>
    simp_all [valorPermitidoPeloFundamento, anuncioAdjudicacaoObrigatorio, limiar78, limiar78N2, limiar78N3,
      euThr, euThrSectorBens, Fundamento.abrangidoN2] <;> omega

/-- At exactly the threshold, a listed ajuste direto must be announced (n.º 2: "igual ou superior") but a quarter of
framework contracts need not be (n.º 5: "ultrapassar"). -/
theorem limiar_exato_78 (c : Contagem) (t : Tipo) (l q : Nat) (h : limiar78N2 t = some l) :
    anuncioAdjudicacaoObrigatorio (.ajusteDireto .art24c) t false l = true ∧ anuncioTrimestral c t [l] q = none := by
  simp [anuncioAdjudicacaoObrigatorio, limiar78, h, Fundamento.abrangidoN2, anuncioTrimestral]

/-- The reading of the 30 days matters by at least 10 calendar days, with holidays too: 22 working
days already reach day 30, and 8 more take 10 days or more. -/
theorem contagem_78 (s : Nat) :
    fimAnuncioAdjudicacao .corridos s + 10 ≤ fimAnuncioAdjudicacao .uteis s := by
  have h22 : s + 30 ≤ addC calendario.biz s 22 := by
    have := (bizW_bounds s 22 (by omega)).1
    have := addC_sub calendario.biz bizW (biz_sub_bizW calendario) s 22
    omega
  have hopn : calendario.opn (addC calendario.biz s 22) = true :=
    (Bool.and_true _).trans (addC_hit _ biz_adequado s 21)
  have hfim : roll calendario.opn (s + 30) ≤ addC calendario.biz s 22 :=
    firstFrom_le_of _ _ _ _ h22 hopn
  have h8 := (bizW_bounds (roll calendario.opn (s + 30)) 8 (by omega)).1
  have := addC_sub calendario.biz bizW (biz_sub_bizW calendario)
    (roll calendario.opn (s + 30)) 8
  have := addC_mono_s calendario.biz hfim 8
  rw [← addC_add, show (22 + 8 : Nat) = 30 from rfl] at this
  have := roll_ge calendario.opn (addC calendario.biz s 30)
  simp only [fimAnuncioAdjudicacao, Contagem.fimPrazo, cpaEnd, Bool.false_eq_true, ↓reduceIte]
  omega

/-- Signed on 11 May 2026, day 30 is 10 June, a holiday: in calendar days the notice is due on the
11th, in working days on 24 June. -/
example : [Contagem.corridos, .uteis].map
      (fimAnuncioAdjudicacao · (Date.toDays ⟨2026, 5, 11⟩)) =
    [Date.toDays ⟨2026, 6, 11⟩, Date.toDays ⟨2026, 6, 24⟩] := by
  decide +kernel

/-! ## Art. 79: grounds for not awarding -/

/-- The facts behind each ground in force (a) and b) are revoked; art. 80-A now covers procedures without bids). -/
structure FactosNaoAdjudicacao where
  /-- c) unforeseen circumstances make it necessary to change fundamental aspects of the procedure documents -/
  alterarAspetosFundamentais : Bool
  /-- d) supervening circumstances about the grounds of the decision to contract justify it -/
  circunstanciasSupervenientes : Bool
  /-- e) -/
  fixouPrecoBase : Bool
  todosPrecosInaceitaveisFundamentadamente : Bool
  /-- f) -/
  dialogoOuParceriaInovacao : Bool
  algumaSolucaoSatisfaz : Bool
  /-- g) for a framework agreement with several entities, the minimum number in the programme -/
  minimoAcordoQuadro : Option Nat
  apresentadas : Nat
  admitidas : Nat
  /-- h) the minimum overall score, if one was defined -/
  pontuacaoMinima : Option Nat
  /-- scores of the bids that were evaluated -/
  pontuacoes : List Nat
  deriving DecidableEq, Repr

inductive CausaNaoAdjudicacao | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 79 n.º 1 (vigor 2026-10-01). When each ground c) to h) holds. In g), too few bids submitted or too few admitted; in h), no bid reached the minimum score. -/
def causaVerificada (x : FactosNaoAdjudicacao) : CausaNaoAdjudicacao → Bool
  | .c => x.alterarAspetosFundamentais
  | .d => x.circunstanciasSupervenientes
  | .e => !x.fixouPrecoBase && x.todosPrecosInaceitaveisFundamentadamente
  | .f => x.dialogoOuParceriaInovacao && !x.algumaSolucaoSatisfaz
  | .g => match x.minimoAcordoQuadro with
      | some n => decide (x.apresentadas < n) || decide (x.admitidas < n)
      | none => false
  | .h => match x.pontuacaoMinima with
      | some p => !x.pontuacoes.isEmpty && x.pontuacoes.all (· < p)
      | none => false

/-- Source: DL 18/2008 [anexo] art. 79 n.º 1 (vigor 2026-10-01). There is no award, and the procedure ends, when any of the grounds holds. -/
def naoHaAdjudicacao (x : FactosNaoAdjudicacao) : Bool :=
  [CausaNaoAdjudicacao.c, .d, .e, .f, .g, .h].any (causaVerificada x)

/-- Source: DL 18/2008 [anexo] art. 79 n.º 3 (vigor 2026-10-01). Only on ground c), a new procedure must start within six months of the notification of the decision (n.º 2: to all bidders); this is the last day. -/
def prazoNovoProcedimento (causa : CausaNaoAdjudicacao) (notificacao : Date) : Option Date :=
  if causa = .c then some (addMeses notificacao 6) else none

/-- Source: DL 18/2008 [anexo] art. 79 n.º 4 (vigor 2026-10-01). On grounds c) and d), each bidder whose bid was not excluded is paid the proven costs of preparing the bid. Result in cents. -/
def indemnizacaoNaoAdjudicacao (causa : CausaNaoAdjudicacao) (propostaExcluida : Bool) (encargosComprovados : Nat) : Nat :=
  if (causa = .c ∨ causa = .d) ∧ propostaExcluida = false then encargosComprovados else 0

/-! ## Arts. 85 to 93: lapse of the award -/

/-- Source: DL 18/2008 [anexo] art. 85 n.º 2 (vigor 2026-10-01). Last day to present the qualification documents: the period fixed, plus an extension granted at the awardee's request, of at most five days. `none` if the extension is not lawful. -/
def fimPrazoHabilitacao (notificacao prazoFixado prorrogacao : Nat) (pedidaPeloAdjudicatario : Bool) : Option Nat :=
  if prorrogacao = 0 then some (cpaEnd calendario false notificacao prazoFixado)
  else if prorrogacao ≤ 5 ∧ pedidaPeloAdjudicatario = true then
    some (cpaEnd calendario false notificacao (prazoFixado + prorrogacao))
  else none

/-- Source: DL 18/2008 [anexo] art. 85 n.ºs 1 and 3 (vigor 2026-10-01). Which bidders are notified of the awardee's qualification (all at the same time) and can consult the documents on the platform: those whose bids were not excluded. Each bidder comes with `true` if its bid was excluded. -/
def destinatariosHabilitacao {α : Type} (concorrentes : List (α × Bool)) : List α :=
  (concorrentes.filter fun x => !x.2).map (·.1)

/-- A period and what the awardee did: last day, and day of compliance if any. -/
structure Cumprimento where
  fim : Nat
  feito : Option Nat
  deriving DecidableEq, Repr

def Cumprimento.falhou (c : Cumprimento) : Bool :=
  match c.feito with
  | some d => decide (c.fim < d)
  | none => true

structure FactosHabilitacao where
  /-- a) documents due in the period of the programme, as extended under art. 85 n.º 2 -/
  documentos : Cumprimento
  /-- b) documents asked for under art. 81 n.º 8, if any -/
  pedidosN8 : Option Cumprimento
  /-- c) cure of formal irregularities requested under n.º 1, if any -/
  suprimento : Option Cumprimento
  /-- c) documents neither in Portuguese nor with a certified translation -/
  semPortuguesNemTraducao : Bool
  /-- c) the programme accepts documents in a foreign language without translation -/
  programaDispensaTraducao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 86 n.º 2 (vigor 2026-10-01). Whether one of the failures a), b) or c) occurred, leaving fault aside. -/
def FactosHabilitacao.falha (x : FactosHabilitacao) : Bool :=
  x.documentos.falhou || x.pedidosN8.any (·.falhou) || x.suprimento.any (·.falhou)
    || (x.semPortuguesNemTraducao && !x.programaDispensaTraducao)

/-- What happens to the award. In `caduca`, the fields say whether the article requires a prior hearing of the awardee
before the lapse, and whether it orders the award to the next bid. -/
inductive Desfecho
  | mantem
  /-- the awardee gets, and is still within, an additional period -/
  | prazoAdicional
  | caduca (audienciaPrevia adjudicaSeguinte : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 86 n.ºs 2, 3, 4 and 6 (vigor 2026-10-01). A failure attributable to the awardee makes the award lapse, after a hearing; otherwise it gets an additional period (`adicional` = `none` while running), and the award lapses if it is missed. In both cases the next bid is awarded. -/
def efeitoHabilitacao (falha imputavel : Bool) (adicional : Option Bool) : Desfecho :=
  if !falha then .mantem
  else if imputavel then .caduca true true
  else match adicional with
    | none => .prazoAdicional
    | some true => .mantem
    | some false => .caduca false true

/-- Source: DL 18/2008 [anexo] art. 91 n.ºs 1 to 4 (vigor 2026-10-01). Failure to provide the caução: the same scheme as art. 86, but n.º 4 orders the award to the next bid only "no caso previsto no n.º 1", the attributable failure. -/
def efeitoCaucao (falha imputavel : Bool) (adicional : Option Bool) : Desfecho :=
  if !falha then .mantem
  else if imputavel then .caduca true true
  else match adicional with
    | none => .prazoAdicional
    | some true => .mantem
    | some false => .caduca false false

/-- Source: DL 18/2008 [anexo] art. 91 n.º 5 (vigor 2026-10-01). In works contracts and public works concessions, the failure to provide the caução is communicated at once to the IMPIC. -/
def comunicaIMPIC (falha empreitadaOuConcessaoDeObras : Bool) : Bool := falha && empreitadaOuConcessaoDeObras

/-- Source: DL 18/2008 [anexo] art. 93 (vigor 2026-10-01). If the awardee does not confirm the third-party commitments within the period fixed or its extension (`c.fim`), the award lapses after a hearing, and the next bid is awarded. Fault is irrelevant. -/
def efeitoCompromissos (c : Cumprimento) : Desfecho := if c.falhou then .caduca true true else .mantem

/-- Causes of art. 87-A n.º 1; the list is open ("designadamente"). -/
inductive CausaSuperveniente
  | impossibilidadeNaturalOuJuridica (respeitaAoAdjudicatario : Bool)
  | extincaoEntidadeAdjudicante
  | extincaoAdjudicatario
  /-- awardee in a situation of art. 55, art. 113 n.º 6 or art. 114 n.ºs 2 and 3, with or without a waiver (art. 55-A) -/
  | situacaoImpeditiva (relevada : Bool)
  | outra (respeitaAoAdjudicatario : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 87-A n.ºs 1 to 3 (vigor 2026-10-01). Supervening causes that make the contract impossible: the award lapses; a hearing is required for impediments, which may be waived; the next bid is awarded if the cause concerns the awardee. -/
def efeitoSuperveniente (causa : CausaSuperveniente) (inviabilizaCelebracao : Bool) : Desfecho :=
  match causa with
  | .situacaoImpeditiva relevada => if relevada then .mantem else .caduca true true
  | .impossibilidadeNaturalOuJuridica a | .outra a => if inviabilizaCelebracao then .caduca false a else .mantem
  | .extincaoEntidadeAdjudicante => if inviabilizaCelebracao then .caduca false false else .mantem
  | .extincaoAdjudicatario => if inviabilizaCelebracao then .caduca false true else .mantem

/-- The prior hearing before a lapse: notification, period fixed, and day of the written answer if any. -/
structure Audiencia where
  notificacao : Nat
  prazo : Nat
  resposta : Option Nat
  deriving DecidableEq, Repr

/--
Source: DL 18/2008 [anexo] art. 86 n.º 3 (vigor 2026-10-01). Hearing before the lapse for qualification documents.
Source: DL 18/2008 [anexo] art. 87-A n.º 2 (vigor 2026-10-01). The same for impediments.
Source: DL 18/2008 [anexo] art. 91 n.º 2 (vigor 2026-10-01). The same for the caução.
Source: DL 18/2008 [anexo] art. 93 n.º 2 (vigor 2026-10-01). The same for commitments.
The period cannot exceed five days; the lapse can be declared on `dia` once the awardee has answered or the period ended. -/
def caducidadeDeclaravel (a : Audiencia) (dia : Nat) : Bool :=
  decide (1 ≤ a.prazo) && decide (a.prazo ≤ 5) &&
    (a.resposta.any (· ≤ dia) || decide (cpaEnd calendario false a.notificacao a.prazo < dia))

/-- Finding: when the failure is not attributable to the awardee and the additional period is also missed, art. 86 orders
the award to the next bid and art. 91 does not. In every other case the two articles have the same effect. -/
theorem art91_omite_proposta_seguinte (falha imputavel : Bool) (adicional : Option Bool) :
    efeitoHabilitacao falha imputavel adicional ≠ efeitoCaucao falha imputavel adicional ↔
      falha = true ∧ imputavel = false ∧ adicional = some false := by
  cases falha <;> cases imputavel <;> rcases adicional with _ | _ | _ <;> decide

/-- An awardee without fault keeps the award for the time being under arts. 86 and 91, but loses it under art. 93. -/
theorem compromissos_sem_prazo_adicional (c : Cumprimento) (h : c.falhou = true) :
    efeitoHabilitacao true false none = .prazoAdicional ∧ efeitoCaucao true false none = .prazoAdicional ∧
    efeitoCompromissos c = .caduca true true := by
  simp [efeitoHabilitacao, efeitoCaucao, efeitoCompromissos, h]

/-! ## Art. 90: how the caução is provided -/

/-- Source: DL 18/2008 [anexo] art. 90 n.º 1 (vigor 1900-01-01). The caução is provided within 10 days of the notification of art. 77 n.º 2, and proved to the contracting entity by the following (working) day. -/
def caucaoTempestiva (notificacao prestacao comprovacao : Nat) : Bool :=
  decide (prestacao ≤ cpaEnd calendario false notificacao 10) &&
    decide (comprovacao ≤ cpaEnd calendario false prestacao 1)

structure Deposito where
  emPortugalEmInstituicaoDeCredito : Bool
  aOrdemDaEntidadeIndicada : Bool
  especificaOFim : Bool
  deriving DecidableEq, Repr

def Deposito.regular (d : Deposito) : Bool :=
  d.emPortugalEmInstituicaoDeCredito && d.aOrdemDaEntidadeIndicada && d.especificaOFim

/-- Forms of caução of n.º 2. -/
inductive FormaCaucao
  | dinheiro (d : Deposito)
  | titulos (d : Deposito) (emitidosOuGarantidosPeloEstado : Bool)
  /-- `asseguraPagamentoImediato`: up to the value of the caução (n.ºs 6 and 7); `diminuiGarantias`: n.º 8 -/
  | garantiaBancaria (bancoAutorizado asseguraPagamentoImediato diminuiGarantias : Bool)
  /-- the policy of n.º 7 is needed only if the programme requires it -/
  | seguroCaucao (programaExigeApolice seguradoraAutorizada asseguraPagamentoImediato diminuiGarantias : Bool)
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 90 n.ºs 2, 3, 6, 7 and 8 (vigor 1900-01-01). Admissible forms: deposit in money or in securities issued or guaranteed by the State, bank guarantee, or surety insurance, each with its requirements. All costs fall on the awardee (n.º 9). -/
def FormaCaucao.admissivel : FormaCaucao → Bool
  | .dinheiro d => d.regular
  | .titulos d estado => d.regular && estado
  | .garantiaBancaria banco paga diminui => banco && paga && !diminui
  | .seguroCaucao exige autorizada paga diminui => (!exige || (autorizada && paga)) && !diminui
  | .outra => false

/-- Source: DL 18/2008 [anexo] art. 90 n.º 4 (vigor 1900-01-01). Value of deposited securities, in hundredths of a cent: nominal value, unless the average quotation of the last three months is below par, and then 90 % of that average. Both arguments in cents, for the whole deposit. -/
def valorTitulos (nominal mediaCotacao : Nat) : Nat :=
  if mediaCotacao < nominal then 90 * mediaCotacao else 100 * nominal

/-- Cliff at par: one cent below it, the securities lose more than 10 % of the value they have at par. -/
theorem titulos_degrau (n : Nat) (h : 0 < n) :
    valorTitulos n n = 100 * n ∧ valorTitulos n (n - 1) + 90 = 90 * n := by
  unfold valorTitulos
  rw [if_neg (by omega), if_pos (by omega)]
  omega

/-- The value never exceeds the nominal value, whatever the quotation, and never falls when the quotation rises. -/
theorem titulos_limite_e_monotonia (n a b : Nat) (h : a ≤ b) :
    valorTitulos n b ≤ 100 * n ∧ valorTitulos n a ≤ valorTitulos n b := by
  unfold valorTitulos
  repeat' split
  all_goals omega

/-! ## Arts. 96, 101 and 102: content and draft of the contract -/

/-- The elements of art. 96 n.º 1. -/
inductive Elemento96 | a | b | c | d | e | f | g | h | i | j
  deriving DecidableEq, Repr

/-- State of an element of n.º 1 in a given contract. -/
inductive EstadoElemento
  /-- there is nothing to state: no adjustments, no caução, no modification clauses, ... -/
  | naoAplicavel
  | noClausulado
  /-- missing from the clauses, but present in the documents of n.º 2 -/
  | soNosDocumentosN2
  | falta
  deriving DecidableEq, Repr

def elementos96 : List Elemento96 := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j]

/-- Source: DL 18/2008 [anexo] art. 96 n.º 1 (vigor 2026-10-01). When the contract is in writing, its clauses must contain every applicable element a) to j). -/
def clausuladoCompleto (reduzidoAEscrito : Bool) (x : Elemento96 → EstadoElemento) : Bool :=
  !reduzidoAEscrito || elementos96.all fun el => x el == .noClausulado || x el == .naoAplicavel

/-- Source: DL 18/2008 [anexo] art. 96 n.º 7 (vigor 2026-10-01). The contract is void if an element a) to i) is missing, unless it is in the documents of n.º 2. Alínea j) does not count. -/
def contratoNulo (reduzidoAEscrito : Bool) (x : Elemento96 → EstadoElemento) : Bool :=
  reduzidoAEscrito && elementos96.any fun el => el != .j && x el == .falta

/-- Alínea j) is mandatory but has no nullity: a written contract can lack it, and only it, and still be valid. -/
theorem falta_de_j_nao_anula (x : Elemento96 → EstadoElemento) (hj : x .j = .falta)
    (h : ∀ el, el ≠ .j → x el ≠ .falta) : clausuladoCompleto true x = false ∧ contratoNulo true x = false := by
  constructor
  · simp [clausuladoCompleto, elementos96, hj]
  · simp [contratoNulo, elementos96, h]

/-- The documents of art. 96 n.º 2, in the order of the list. -/
inductive Documento96
  | suprimentosErrosEOmissoes | esclarecimentosDoCaderno | cadernoDeEncargos | propostaAdjudicada
  | esclarecimentosDaProposta
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 96 n.º 2 (vigor 2026-10-01). These documents are always part of the contract, written or not; corrections of errors and omissions only if the competent body expressly accepted them. -/
def Documento96.integra (d : Documento96) (errosExpressamenteAceites : Bool) : Bool :=
  match d with
  | .suprimentosErrosEOmissoes => errosExpressamenteAceites
  | _ => true

def Documento96.ordem : Documento96 → Nat
  | .suprimentosErrosEOmissoes => 0
  | .esclarecimentosDoCaderno => 1
  | .cadernoDeEncargos => 2
  | .propostaAdjudicada => 3
  | .esclarecimentosDaProposta => 4

/-- Source: DL 18/2008 [anexo] art. 96 n.º 5 (vigor 2026-10-01). If two documents of n.º 2 diverge, the one listed first prevails. -/
def prevaleceEntreDocumentos (x y : Documento96) : Documento96 := if x.ordem ≤ y.ordem then x else y

/-- An adjustment to the contract proposed by the contracting entity under art. 99. -/
structure Ajustamento where
  /-- proposed in accordance with art. 99 -/
  conformeArt99 : Bool
  /-- art. 99 n.º 3: removes unnecessary or disproportionate terms or conditions of the bid -/
  excluiTermosDaProposta : Bool
  /-- accepted by the awardee, expressly or by silence (art. 101) -/
  aceite : Bool
  /-- after a refusal, confirmed by the body competent to contract -/
  confirmadoPeloOrgao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 102 n.ºs 3 and 4 (vigor 2026-10-01). Adjustments refused by the awardee are not part of the contract, except those of art. 99 n.º 3 that the competent body confirmed. -/
def Ajustamento.integraContrato (a : Ajustamento) : Bool :=
  a.conformeArt99 && (a.aceite || (a.excluiTermosDaProposta && a.confirmadoPeloOrgao))

/-- Source: DL 18/2008 [anexo] art. 96 n.º 6 (vigor 2026-10-01). When the clauses diverge from a document of n.º 2, the document prevails, except for adjustments proposed under art. 99 and accepted under art. 101. `none` if the clause does not come from an adjustment. Returns whether the clause prevails. -/
def clausulaPrevalece (origem : Option Ajustamento) : Bool :=
  match origem with
  | some a => a.conformeArt99 && a.aceite
  | none => false

/-- Finding: an adjustment that is part of the contract gives way to the bid it corrects exactly when it was refused and
then confirmed under art. 102 n.º 4. -/
theorem ajustamento_confirmado_cede_a_proposta (a : Ajustamento) :
    (a.integraContrato = true ∧ clausulaPrevalece (some a) = false) ↔
      (a.conformeArt99 = true ∧ a.aceite = false ∧ a.excluiTermosDaProposta = true ∧ a.confirmadoPeloOrgao = true) := by
  rcases a with ⟨a1, a2, a3, a4⟩
  cases a1 <;> cases a2 <;> cases a3 <;> cases a4 <;> decide

inductive Procedimento | ajusteDireto | consultaPrevia | outro
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 101 (vigor 2018-01-01). Days to complain about the draft: five, or two in ajuste direto and consulta prévia. -/
def diasReclamacao : Procedimento → Nat
  | .ajusteDireto | .consultaPrevia => 2
  | .outro => 5

/-- Source: DL 18/2008 [anexo] art. 101 (vigor 2018-01-01). Day on which the draft and the proposed adjustments are accepted: the day of express acceptance, or the end of the period if there was no complaint in time. `none` if there was. -/
def aceitacaoMinuta (p : Procedimento) (notificacao : Nat) (aceitacaoExpressa reclamacao : Option Nat) : Option Nat :=
  let fim := cpaEnd calendario false notificacao (diasReclamacao p)
  match aceitacaoExpressa, reclamacao with
  | some d, _ => some d
  | none, some r => if r ≤ fim then none else some fim
  | none, none => some fim

inductive FundamentoReclamacao
  /-- obligations that contradict the documents that make up the contract (art. 96 n.ºs 2 and 5) -/
  | obrigacaoContrariaAosDocumentos
  /-- obligations that are not in those documents -/
  | obrigacaoAusenteDosDocumentos
  | recusaDosAjustamentos
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 102 n.º 1 (vigor 2026-10-01). The only grounds on which the draft can be challenged. -/
def FundamentoReclamacao.admissivel : FundamentoReclamacao → Bool
  | .outro => false
  | _ => true

/-- Source: DL 18/2008 [anexo] art. 102 n.º 2 (vigor 2026-10-01). Day and result (`true` = granted) of a complaint received on day `r`: the decision notified within 10 days, or else rejection by silence at the end of them. A decision after the 10 days is ignored, because silence has already rejected the complaint (a modelling choice). -/
def decisaoReclamacao (r : Nat) (resposta : Option (Nat × Bool)) : Nat × Bool :=
  match resposta with
  | some (dia, deferida) =>
    if dia ≤ cpaEnd calendario false r 10 then (dia, deferida)
    else (cpaEnd calendario false r 10, false)
  | none => (cpaEnd calendario false r 10, false)

/-! ## Art. 104: signature -/

structure ContextoOutorga where
  procedimento : Procedimento
  anuncioNoJOUE : Bool
  /-- contract under a framework agreement that covers all its aspects, or that was made with a single entity -/
  acordoQuadroCompletoOuUnicaEntidade : Bool
  propostaUnica : Bool
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 104 n.º 2 (vigor 2021-06-20). Whether the 10-day standstill of n.º 1 a) applies: not in ajuste direto or consulta prévia, nor without a JOUE notice, nor in the framework agreements of c), nor with a single bid. -/
def aplicaStandstill (x : ContextoOutorga) : Bool :=
  x.procedimento == .outro && x.anuncioNoJOUE && !x.acordoQuadroCompletoOuUnicaEntidade && !x.propostaUnica

structure FactosOutorga where
  /-- acceptance of the draft, or decision on the complaint -/
  aceitacaoOuDecisao : Nat
  /-- notification of the award to all bidders -/
  notificacaoAdjudicacao : Nat
  /-- day on which all required qualification documents had been presented -/
  habilitacao : Option Nat
  caucaoDevida : Bool
  caucaoComprovada : Option Nat
  compromissosExigidos : Bool
  compromissosConfirmados : Option Nat
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 104 n.º 1 b) to d) (vigor 2021-06-20). By that day the qualification documents were presented, the caução (if due) proved, and the commitments (if any) confirmed. -/
def FactosOutorga.condicoes (f : FactosOutorga) (dia : Nat) : Bool :=
  f.habilitacao.any (· ≤ dia) && (!f.caucaoDevida || f.caucaoComprovada.any (· ≤ dia))
    && (!f.compromissosExigidos || f.compromissosConfirmados.any (· ≤ dia))

/-- Source: DL 18/2008 [anexo] art. 104 n.ºs 1 and 2 (vigor 2021-06-20). The contract is signed within 30 days of the acceptance of the draft or the decision on the complaint, never before the conditions of b) to d), nor before 10 days have passed since the award was notified to all bidders, when that standstill applies. -/
def outorgaRegular (x : ContextoOutorga) (f : FactosOutorga) (dia : Nat) : Bool :=
  decide (dia ≤ cpaEnd calendario false f.aceitacaoOuDecisao 30) &&
    (!aplicaStandstill x || decide (cpaEnd calendario false f.notificacaoAdjudicacao 10 < dia)) &&
    f.condicoes dia

/-- Source: DL 18/2008 [anexo] art. 104 n.º 3 (vigor 2021-06-20). Communication to the awardee: in person, at least five days before the signature; by electronic means, a period to sign and send of at least three days. -/
inductive ComunicacaoOutorga
  | presencial (comunicada outorga : Nat)
  | eletronica (prazo : Nat)
  deriving DecidableEq, Repr

/-- Whether the communication respects the minimum: in person, five working days counted back from
the signature; by electronic means, a period of three days to sign.

Source: DL 18/2008 [anexo] arts. 104 n.º 3 (vigor 2021-06-20) and 470 n.º 1; DL 4/2015 [anexo]
art. 87 b), c) (vigor 1900-01-01), counted back. -/
def ComunicacaoOutorga.regular : ComunicacaoOutorga → Bool
  | .presencial c o => decide (cpaEnd calendario false (c - 1) 5 < o)
  | .eletronica p => decide (3 ≤ p)

/-- For a signature on Friday 20 March 2026, a communication on Sunday the 15th is too late and one
on Friday the 13th is in time. -/
example :
    let comunicada := fun dia : Date =>
      (ComunicacaoOutorga.presencial dia.toDays (Date.toDays ⟨2026, 3, 20⟩)).regular
    comunicada ⟨2026, 3, 15⟩ = false ∧ comunicada ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- 10 June 2026 is a holiday: for a signature on Wednesday the 17th, a communication of that day
leaves only four working days, and the last day that serves is Tuesday the 9th. -/
example :
    let comunicada := fun dia : Date =>
      (ComunicacaoOutorga.presencial dia.toDays (Date.toDays ⟨2026, 6, 17⟩)).regular
    comunicada ⟨2026, 6, 10⟩ = false ∧ comunicada ⟨2026, 6, 9⟩ = true := by decide +kernel

/-- Source: DL 18/2008 [anexo] art. 104 n.º 4 (vigor 2021-06-20). If the procedure followed an urgency criterion, or there is compelling unforeseeable urgency, and the contract must start at once, performance may start before the written contract, which must be signed within 30 days of that start. -/
def outorgaPosteriorRegular (criterioDeUrgencia urgenciaImperiosaImprevisivel necessariaExecucaoImediata : Bool)
    (inicioPrestacoes outorga : Nat) : Bool :=
  (criterioDeUrgencia || urgenciaImperiosaImprevisivel) && necessariaExecucaoImediata
    && decide (outorga ≤ cpaEnd calendario false inicioPrestacoes 30)

/-- The standstill never closes the 30-day window. If the draft is accepted (or the complaint decided) no earlier than the
award is notified, days 11 to 30 counted from the acceptance are always open, once b) to d) are met. -/
theorem janela_outorga_aberta (x : ContextoOutorga) (f : FactosOutorga) (k : Nat) (hk : 11 ≤ k ∧ k ≤ 30)
    (hn : f.notificacaoAdjudicacao ≤ f.aceitacaoOuDecisao)
    (hc : f.condicoes (cpaEnd calendario false f.aceitacaoOuDecisao k) = true) :
    outorgaRegular x f (cpaEnd calendario false f.aceitacaoOuDecisao k) = true := by
  have h1 := prazo_uteis_mono f.aceitacaoOuDecisao hk.2
  have h2 : cpaEnd calendario false f.notificacaoAdjudicacao 10 <
      cpaEnd calendario false f.aceitacaoOuDecisao k := by
    have h3 := prazo_uteis_mono_dia hn 10
    have h4 := addC_strict calendario.biz f.aceitacaoOuDecisao (show 10 < k by omega)
    rw [← prazo_uteis_eq _ (by omega), ← prazo_uteis_eq _ (by omega)] at h4
    omega
  simp [outorgaRegular, hc, h1, h2]

/-! ## Art. 107: archive -/

/-- Source: DL 18/2008 [anexo] art. 107 n.º 1 (vigor 1900-01-01). Last day of the duty to keep the documents: four years from the signature of the contract. `none` if no contract was signed, because the text gives no other starting date. -/
def conservarAte (celebracao : Option Date) : Option Date := celebracao.map (addMeses · 48)

/-- Source: DL 18/2008 [anexo] art. 107 n.ºs 1 and 2 (vigor 1900-01-01). Whether a document must be kept on the day `hoje`: those that justify the decisions taken or that inform the European Commission, and all notifications and communications. -/
def deveConservar (justificaDecisoesOuInformaComissao notificacaoOuComunicacao : Bool) (celebracao hoje : Date) : Bool :=
  (justificaDecisoesOuInformaComissao || notificacaoOuComunicacao) && decide (celebracao ≤ hoje)
    && decide (hoje ≤ addMeses celebracao 48)

/-- Source: DL 18/2008 [anexo] art. 107 n.º 3 (vigor 1900-01-01). A report on the procedure is sent to the European Commission only at its request. -/
def deveEnviarRelatorio (pedidoDaComissao : Bool) : Bool := pedidoDaComissao

/-! ## Arts. 115, 116, 120, 122 and 123: consulta prévia and ajuste direto -/

/-- Facts that decide which contents of the invitation are required. -/
structure ContextoConvite where
  consultaPrevia : Bool
  /-- some documents of the bid may be in a foreign language (art. 58 n.º 2) -/
  admiteLinguaEstrangeira : Bool
  caucaoExigida : Bool
  /-- a minimum overall score was set (art. 79 n.º 1 h)) -/
  pontuacaoMinima : Bool
  /-- performance involves the transfer of the establishment -/
  transmissaoEstabelecimento : Bool
  /-- the bids will be negotiated -/
  negociacao : Bool
  /-- ajuste direto after a design contest, art. 27 n.º 1 g) -/
  aposConcursoDeConcecao : Bool
  deriving DecidableEq, Repr

/-- Contents of the invitation: alíneas a) to m) of n.º 1 and the items of n.º 2. -/
inductive ElementoConvite
  | a | b | c | d | e | f | g | h | i | j | k | l | m
  /-- n.º 2 a): whether there will be negotiation -/
  | indicaNegociacao
  /-- n.º 2 a) i): aspects not open to negotiation -/
  | aspetosNaoNegociaveis
  /-- n.º 2 a) ii): whether it is electronic, and on what terms -/
  | negociacaoEletronica
  /-- n.º 2 b): award criterion, factors and subfactors (no grid or model is needed) -/
  | criterioAdjudicacao
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 115 n.ºs 1 and 2 (vigor 1900-01-01). Which contents the invitation must have. Alíneas f), j), l) and m) only when they apply; n.º 2 only in consulta prévia, and its i) and ii) only if there is negotiation. -/
def ElementoConvite.exigido (x : ContextoConvite) : ElementoConvite → Bool
  | .f => x.admiteLinguaEstrangeira
  | .j => x.caucaoExigida
  | .l => x.pontuacaoMinima
  | .m => x.transmissaoEstabelecimento
  | .indicaNegociacao | .criterioAdjudicacao => x.consultaPrevia
  | .aspetosNaoNegociaveis | .negociacaoEletronica => x.consultaPrevia && x.negociacao
  | _ => true

def elementosConvite : List ElementoConvite :=
  [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .indicaNegociacao, .aspetosNaoNegociaveis,
   .negociacaoEletronica, .criterioAdjudicacao]

/-- Source: DL 18/2008 [anexo] art. 115 n.ºs 1 k), 2, 4 and 5 b) (vigor 1900-01-01). A regular invitation has every required content, gives at most five days for the qualification documents, is sent electronically, and, after a design contest, comes with specifications substantially identical to those of the contest. -/
def conviteRegular (x : ContextoConvite) (contem : ElementoConvite → Bool) (diasHabilitacao : Nat)
    (meioEletronico cadernoIdenticoAoDoConcurso : Bool) : Bool :=
  elementosConvite.all (fun el => !el.exigido x || contem el) && decide (diasHabilitacao ≤ 5) && meioEletronico
    && (!x.aposConcursoDeConcecao || cadernoIdenticoAoDoConcurso)

/-- With the extension of art. 85 n.º 2, the qualification documents in these procedures are due within 10 days at most. -/
theorem habilitacao_convite_max_10 (n p e fim : Nat) (pedida : Bool) (hp : p ≤ 5)
    (h : fimPrazoHabilitacao n p e pedida = some fim) : fim ≤ cpaEnd calendario false n 10 := by
  unfold fimPrazoHabilitacao at h
  repeat' split at h
  · cases h; exact prazo_uteis_mono n (by omega)
  · rename_i h2; cases h; exact prazo_uteis_mono n (by omega)
  · cases h

/-- Source: DL 18/2008 [anexo] art. 116 (vigor 1900-01-01). May clarifications be given or documents corrected on day `d` of a period of `p` days to submit the bid? If `p` is below six, until the day before the last; otherwise the general rule of art. 50 n.º 5, until the end of the second third (or the limit fixed in the invitation, not modelled). -/
def esclarecimentoTempestivo (p d : Nat) : Bool :=
  if p < 6 then decide (d + 1 ≤ p) else decide (3 * d ≤ 2 * p)

/-- The special rule gains time over the second third only for periods of four and five days, and then just one day. For
shorter periods both rules end on the same day. -/
theorem art116_ganho (p d : Nat) (hp : 1 ≤ p) (hp6 : p < 6) :
    (esclarecimentoTempestivo p d = true ∧ ¬ 3 * d ≤ 2 * p) ↔ (p = 4 ∧ d = 3) ∨ (p = 5 ∧ d = 4) := by
  simp [esclarecimentoTempestivo, hp6]
  omega

/-- The notice of the first negotiation session is regular if it gives date, time and place at least
three working days ahead, counted back from the session, and the format.

Source: DL 18/2008 [anexo] arts. 120 n.ºs 1 and 2 (vigor 1900-01-01) and 470 n.º 1; DL 4/2015
[anexo] art. 87 b), c) (vigor 1900-01-01), counted back. -/
def convocatoriaRegular (notificacao sessao : Nat) (indicaDataHoraLocal indicaFormato : Bool) : Bool :=
  decide (cpaEnd calendario false (notificacao - 1) 3 < sessao) && indicaDataHoraLocal &&
    indicaFormato

/-- For a session on Wednesday 18 March 2026, a notice on Sunday the 15th is too late and one on
Friday the 13th is in time. -/
example :
    let notificada := fun dia : Date =>
      convocatoriaRegular dia.toDays (Date.toDays ⟨2026, 3, 18⟩) true true
    notificada ⟨2026, 3, 15⟩ = false ∧ notificada ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- For a session on Friday 12 June 2026, a notice on Tuesday the 9th is too late, because the 10th
is a holiday, and one on Monday the 8th is in time. -/
example :
    let notificada := fun dia : Date =>
      convocatoriaRegular dia.toDays (Date.toDays ⟨2026, 6, 12⟩) true true
    notificada ⟨2026, 6, 9⟩ = false ∧ notificada ⟨2026, 6, 8⟩ = true := by decide +kernel

/-- Source: DL 18/2008 [anexo] art. 120 n.ºs 2, 3 and 4 (vigor 1900-01-01). Conduct of the sessions: a change of format is announced beforehand; the minutes are signed by those present, or record the refusal to sign; all bidders have the same opportunities. -/
def sessaoRegular (mudouFormato informouPreviamente ataAssinadaPorTodos recusaMencionada oportunidadesIguais : Bool) : Bool :=
  (!mudouFormato || informouPreviamente) && (ataAssinadaPorTodos || recusaMencionada) && oportunidadesIguais

inductive FaseNegocial | negociacao | audienciaPrevia
  deriving DecidableEq, Repr

/--
Source: DL 18/2008 [anexo] art. 120 n.º 5 (vigor 1900-01-01). During negotiation the minutes and the bidders' communications are secret.
Source: DL 18/2008 [anexo] art. 123 n.º 2 (vigor 1900-01-01). During the prior hearing the bidders have access to them and to the full final bids. -/
def acessoAAtasEComunicacoes : FaseNegocial → Bool
  | .negociacao => false
  | .audienciaPrevia => true

/-- Source: DL 18/2008 [anexo] art. 122 n.º 1 (vigor 1900-01-01). Last day for the reasoned preliminary report: three days after the bids are analysed and the criterion applied. -/
def fimRelatorioPreliminar (aplicacaoDoCriterio : Nat) : Nat :=
  cpaEnd calendario false aplicacaoDoCriterio 3

/-- Source: DL 18/2008 [anexo] art. 122 n.º 1 (vigor 1900-01-01). The report must propose the ranking of the bids, except when the jury was dispensed because there is a single bid (art. 67 n.º 4). The "salvo" is read as qualifying the ranking ("no qual deve propor a ordenação das mesmas, salvo ..."), not the duty to make the report or its deadline. -/
def deveProporOrdenacao (juriDispensadoPropostaUnica : Bool) : Bool := !juriDispensadoPropostaUnica

/-- Source: DL 18/2008 [anexo] art. 122 n.º 2 (vigor 1900-01-01). The report proposes the exclusion of a bid for any ground of art. 70 n.ºs 2 and 3, or if the final version changes attributes about aspects declared not negotiable (art. 121 n.º 1). -/
def proporExclusao (motivoArt70N2ou3 versaoFinalAlteraAtributoNaoNegociavel : Bool) : Bool :=
  motivoArt70N2ou3 || versaoFinalAlteraAtributoNaoNegociavel

/-- Source: DL 18/2008 [anexo] art. 122 n.º 3 (vigor 1900-01-01). The report must mention the clarifications given under art. 72, if any. -/
def relatorioRefereEsclarecimentos (houveEsclarecimentos refere : Bool) : Bool := !houveEsclarecimentos || refere

/-- Source: DL 18/2008 [anexo] art. 123 n.º 1 (vigor 1900-01-01). The prior hearing is regular if the report goes to all bidders with a period of at least three days to answer in writing. -/
def audienciaPreviaRegular (enviadoATodos : Bool) (prazoFixado : Nat) : Bool := enviadoATodos && decide (3 ≤ prazoFixado)

/-! ## Art. 127-B: consulta prévia especial -/

/-- The thresholds of art. 474 n.ºs 2, 3 and 4. -/
inductive Limiar474 | n2 | n3a | n3b | n3c | n3d | n4a | n4b | n4c
  deriving DecidableEq, Repr

/-- Amounts of art. 474, in cents. -/
def Limiar474.montante : Limiar474 → Nat
  | .n2 => euThrConcessao
  | .n3a => euThr .obras
  | .n3b => euThr (.bens .estado)
  | .n3c => euThr (.bens .outra)
  | .n3d => euThrSocial
  | .n4a => 540400000
  | .n4b => euThrSectorBens
  | .n4c => 100000000

/-- The objects that allow the procedure. -/
inductive Objeto127B
  /-- a) projects financed or co-financed by European funds -/
  | fundosEuropeus
  /-- b) public or controlled-cost housing, or housing whose management passed to the municipalities -/
  | habitacao
  /-- c) buildings transferred to the municipalities by decentralization -/
  | imoveisDescentralizados
  /-- d) computers, software, cloud, consultancy and works for digital transformation -/
  | transformacaoDigital
  /-- e) goods, services or works to build or renovate health, continuing care or social support buildings -/
  | saudeOuApoioSocial
  /-- f) interventions that a ministerial despacho declares priority or strategic -/
  | prioritarias (despachoDoMembroDoGoverno : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 127-B a) to f) (vigor 1900-01-01). Whether the object allows the consulta prévia especial. -/
def Objeto127B.abrangido : Objeto127B → Bool
  | .prioritarias despacho => despacho
  | .outro => false
  | _ => true

/-- Source: DL 18/2008 [anexo] art. 127-B (vigor 1900-01-01). The consulta prévia especial needs one of the objects a) to f) and an estimated value below both the threshold of art. 474 that fits the contract and 2 000 000 €. -/
def consultaPreviaEspecial (o : Objeto127B) (l : Limiar474) (valorEstimado : Nat) : Bool :=
  o.abrangido && decide (valorEstimado < l.montante) && decide (valorEstimado < 200000000)

/-- The 2 000 000 € ceiling matters only for works and concessions. For every other contract the EU threshold is lower. -/
theorem teto_2M_so_obras_e_concessoes (l : Limiar474) :
    (∃ o v, v < l.montante ∧ o.abrangido = true ∧ consultaPreviaEspecial o l v = false) ↔
      l = .n2 ∨ l = .n3a ∨ l = .n4a := by
  constructor
  · rintro ⟨o, v, hv, ho, h⟩
    cases l <;> simp_all [consultaPreviaEspecial, Limiar474.montante, euThr, euThrSocial, euThrSectorBens] <;> omega
  · intro h
    refine ⟨.fundosEuropeus, 200000000, ?_, rfl, ?_⟩ <;> rcases h with rfl | rfl | rfl <;> decide

/-- What the special regime adds for goods and services, over the general consulta prévia (below 130 000 €, art. 20
n.º 1 c)): only the values from 130 000 € to 139 000 € for the State, and to 216 000 € for other entities. -/
theorem ganho_bens_e_servicos (o : Objeto127B) (ho : o.abrangido = true) (v : Nat) :
    ((consultaPreviaEspecial o .n3b v = true ∧ ¬ v < cpThr (.bens .estado)) ↔ 13000000 ≤ v ∧ v < 13900000) ∧
    ((consultaPreviaEspecial o .n3c v = true ∧ ¬ v < cpThr (.bens .outra)) ↔ 13000000 ≤ v ∧ v < 21600000) := by
  simp [consultaPreviaEspecial, ho, Limiar474.montante, euThr, cpThr]
  omega

end Law.Acts.DL_18_2008.P002
