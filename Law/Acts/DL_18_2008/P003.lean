import Law.Publico.Contratos
import Law.Prazos.Counting

/-!
# DL n.º 18/2008, Código dos Contratos Públicos, articles 127-C to 214: batch 003

## Formalized (all of ctx `anexo`)
127-C (who cannot be invited to a special prior consultation), 129-A (simplified direct award after a disaster),
132, 164, 189 (what the programme or the invitation must state), 138 and 177 (list of competitors or candidates),
143 (electronic auction), 147 and 185 (prior hearing), 155, 158, 159, 161 (urgent public tender), 161-B (flexible
tender), 167 (notice of a restricted tender), 173, 190, 191, 192, 198 (minimum periods for applications and tenders),
187, 188 (qualification), 214 (dialogue phase).

## Modelling choices
* Money is `Nat` cents, as in `Law.Publico.Contratos`, whose thresholds are reused.
* Days are day numbers (`Date.toDays`). Article 470 fixes the counting: n.º 1 sends to the CPA
  (`Law.Prazos.cpaEnd`: first day excluded, weekends and holidays skipped); n.º 3 makes the periods
  for submitting tenders and applications continuous. So `fimUtil` is used for every period except
  those, which are plain sums of days, and except two minimum notices, which are counted back from
  the act with `addC C.biz` and whose last day does not move: `preInformacaoReduz` (article 191 n.º
  2 a)) and `primeiraSessaoOK214` (article 214 n.º 1). `C : Cal` is any calendar of holidays and
  closures. Moving the end of a continuous period that falls on a closed day is general law (CPA
  article 87 f)) and is not modelled: the minimum periods are lower bounds on the closing day.
* Article 470 n.º 2 is for the urgent tender only: to the period for tenders «não é aplicável o
  disposto na alínea b) do artigo 87.º do Código do Procedimento Administrativo», so the first day
  counts. The hours of article 158 run here from the first one.
* Part II, where all these articles are, applies to social services (annex IX) only from the
  threshold of article 474 (article 6-A n.º 1, and article 11 n.º 1 b) v) in the special sectors).
  In those sectors it applies to works, goods and other services also only from their thresholds
  (article 11 n.º 1 b) i) and iv)), except in the cases of article 11 n.ºs 2 and 3
  (`parteIIAplicavel`). It is a condition of `urgente155`; elsewhere it is presupposed.
* Periods in months or years end on the corresponding day (`Law.Prazos.addMonths`).
* The "ano económico" is the calendar year, as in `Law.Publico.Contratos`.
* Matters of judgment or proof are `Bool` inputs. `[Revogado]` paragraphs are skipped.

## Readings
* 127-C: alínea b) names only the thresholds for goods, services and design contests, so social
  services (annex IX) fall under those and not under the higher social-services thresholds. This
  matters only where part II applies to them. By law it never does here: article 127-B wants a value
  «inferior aos limiares referidos nos n.ºs 2, 3 ou 4 do artigo 474.º», and part II starts at that
  threshold.
* 129-A n.º 3: "apenas pelo período de um ano após o termo da vigência da declaração" is read as a last day, so awards
  while the declaration is in force are allowed; the strict reading (only after it ends) is `janela129AEstrita`.
* 129-A n.º 6: the text does not say whether the 30 days from the start of execution are counted under article 470 or
  article 471, so the counted end is an input.
* 132 n.º 1 o) is listed without condition, as written. 132 n.º 1 j), 164 n.º 1 m) and 189 n.º 2 d) have no
  "se for o caso" in the text, but are read as due only when some document may be in a foreign language. 164 n.º 1 j) and l) presuppose that minimum requirements exist
  (alínea h) says "se aplicável").
* 138 and 177 n.º 1: "no dia imediato" is the next calendar day, since it names a day and not a period.
* 143 n.º 1 wants two days elapsed ("decorridos"), so the auction opens after the second day. 214
  n.º 1 and 191 n.º 2 a) want an «antecedência mínima» of n days, which is counted back from the
  act: there are at least n working days (article 470 n.º 1) from the day of the notice, which
  counts, to the eve of the act. The maximum of 12 months of 191 n.º 2 a) runs by date.
* 155: "de uso corrente" qualifies goods and services alike, not works.
* 158: "desde que o prazo decorra integralmente em dias úteis" is read literally, for the whole period that is fixed
  (`prazoUrgenteOK`). The softer reading, in which only working-day hours count, is `prazoUrgenteBrando`.
* 167 n.º 3 c): the day of publication does not count (CPA article 87 b)), so the period to express
  interest ends after that day.
* 167 n.º 3 dispenses with "o anúncio previsto no número anterior", which literally is the EU notice of n.º 2. That leaves the
  national notice of n.º 1 in place; the other reading (a wrong cross-reference to n.º 1) is the second value of
  `Leitura167`.
* 214 n.º 6: «pelos seus representantes legais ou pelos representantes comuns dos agrupamentos
  candidatos, se existirem» can be an alternative, or can leave a group that has a common
  representative with that one only (`Leitura214`).

## Findings
* `art192_vazio`: article 192 lets special-sector entities go below the minimum of article 191 n.º 3, but never
  below 10 days. Article 191 n.º 3 is itself 10 days, so no period qualifies, and the agreement procedure of
  article 192 n.ºs 3 to 5 has nothing to apply to.
* `art155_limiar_exato` (depends on the reading): article 155 a) allows the urgent tender when the
  value "não exceda" the EU threshold, while article 20 n.º 1 b) allows a tender without EU notice
  only when the value is "inferior" to it. If the urgent tender never has an EU notice (article 157
  n.º 1 names only the Diário da República), the two disagree at exactly one value, the threshold
  itself. If it has one there, because article 156 n.º 1 brings in the rules of the public tender,
  nothing conflicts: article 20 n.º 1 a) allows it at any value (`art155_com_anuncio_ue`).

## Observations (not counted as findings)
* `art129A_fronteira`: at exactly the amount of article 128 n.º 1, the contract must be published with its object,
  price and term, though nothing obliges the parties to write them down ("superior" in n.º 2, "igual ou superior" in
  n.º 5).
* Article 129-A n.º 4 sets aside article 113 n.º 6 but not n.º 5, so the express rule against entities created to evade
  n.º 5 is not applicable there although n.º 5 itself is.
* `obras_urgente_inicio`, `prazoUrgente_max`: under the literal reading of article 158, a 72-hour period must start by
  the first instant of Wednesday, and no period can exceed 120 hours.
* `urgente155_sociais_so_no_limiar`, `urgente155_setorial_so_no_limiar`: article 155 a) stops at the
  thresholds of article 474, where part II begins for social services and, in the special sectors,
  for goods and services. For these article 155 a) opens the urgent tender at one value only, the
  threshold; for works in the special sectors, at none (`urgente155_obras_setorial_nunca`). For
  social services even that value depends on the reading of `art155_limiar_exato`: from the
  threshold up, articles 250-A and 250-B n.º 1 ask for a notice «no Jornal Oficial da União Europeia
  e no Diário da República». If the urgent tender cannot have an EU notice, no value is left.
* `propostas_antes_dos_documentos`: with no EU notice and for goods or services, the shortest tender period ends
  before the shortest period to prove technical and financial capacity, for a notification sent on a weekday.

## Left out
The content of portal forms and of model notices; article 214 n.º 2, equal treatment beyond separate meetings;
the references to annexes of the EU directives, taken as `Bool` inputs.
-/

namespace Law.Acts.DL_18_2008.P003
open Law.Prazos
open Law.Publico (Contratos.Tipo Contratos.Entidade)
open Law.Publico.Contratos (euThr simplifiedCap admissible caucaoDispensable)

/-- Day number (`Date.toDays`). -/
abbrev Dia := Nat

/-- Last day of a period of `n` days counted from day `s` under article 470 n.º 1 (working days, first day excluded). -/
def fimUtil (C : Cal) (s : Dia) (n : Nat) : Dia := cpaEnd C false s n

/-- Kinds of contracting entity that matter for the EU thresholds. -/
inductive Adj | estado | outra | sectorial
  deriving DecidableEq, Repr

/-- Contract objects. `sociais`: social and other specific services of annex IX. -/
inductive Objeto | obras | concessao | bensServ | sociais
  deriving DecidableEq, Repr

/-- EU thresholds by object and entity (article 474 n.ºs 2 to 4), with the values of `Law.Publico.Contratos`. -/
def limiar : Objeto → Adj → Nat
  | .obras, _ => euThr .obras
  | .concessao, _ => Law.Publico.Contratos.euThrConcessao
  | .bensServ, .estado => euThr (.bens .estado)
  | .bensServ, .outra => euThr (.bens .outra)
  | .bensServ, .sectorial => Law.Publico.Contratos.euThrSectorBens
  | .sociais, .sectorial => 100000000
  | .sociais, _ => Law.Publico.Contratos.euThrSocial

/-! ## Special prior consultation: who cannot be invited -/

/-- Source: DL 18/2008 [anexo] art. 127-C n.º 1 a), b) (vigor 1900-01-01). Accumulated price from which an entity is barred:
2 000 000 € for works and concessions, otherwise the goods and services threshold of the contracting entity. -/
def limite127C : Objeto → Adj → Nat
  | .obras, _ | .concessao, _ => 200000000
  | .bensServ, a | .sociais, a => limiar .bensServ a

/-- An earlier award by the same contracting entity to the entity concerned. `mesmaNecessidade`: the performances can
satisfy the same need as those of the contract to be concluded (article 127-C n.º 2). -/
structure Adjudicacao where
  ano : Nat
  preco : Nat
  consultaEspecial : Bool
  mesmaNecessidade : Bool

/-- Source: DL 18/2008 [anexo] art. 127-C n.º 1, n.º 2 (vigor 1900-01-01). The award counts: current year or the two before,
after a special prior consultation, for performances of the same type. -/
def conta127C (ano : Nat) (a : Adjudicacao) : Bool :=
  decide (a.ano ≤ ano) && decide (ano ≤ a.ano + 2) && a.consultaEspecial && a.mesmaNecessidade

/-- Source: DL 18/2008 [anexo] art. 127-C n.º 1 (vigor 1900-01-01). "Preço contratual acumulado" of the awards that count. -/
def acumulado127C (ano : Nat) (h : List Adjudicacao) : Nat :=
  ((h.filter (conta127C ano)).map (·.preco)).sum

/-- Source: DL 18/2008 [anexo] art. 127-C n.º 1 (vigor 1900-01-01). The entity cannot be invited: it is barred by article 113 n.º 5
(free supplies) or n.º 6 (set up to evade), or its accumulated price reaches the limit. -/
def impedida127C (o : Objeto) (a : Adj) (ano : Nat) (h : List Adjudicacao) (gratuitos fraude : Bool) : Bool :=
  gratuitos || fraude || decide (limite127C o a ≤ acumulado127C ano h)

/-! ## Exceptional situations: simplified direct award -/

/-- Source: DL 18/2008 [anexo] art. 129-A n.º 1 a), b) (vigor 1900-01-01). Ceiling: 500 000 € for works, 100 000 € for goods and
services; other contracts are not covered. -/
def limite129A : Contratos.Tipo → Option Nat
  | .obras => some 50000000
  | .bens _ => some 10000000
  | .outros => none

/-- Source: DL 18/2008 [anexo] art. 129-A n.º 3 (vigor 1900-01-01). Last day to adopt the direct award: one year after the
declaration (of siege, emergency or calamity) ceases to be in force. -/
def ultimoDia129A (termo : Date) : Date := Law.Prazos.addMonths termo 12

/-- Source: DL 18/2008 [anexo] art. 129-A n.º 3 (vigor 1900-01-01). Adopted reading: from the declaration to one year after its
end. -/
def janela129A (declaracao termo d : Date) : Bool := decide (declaracao ≤ d) && decide (d ≤ ultimoDia129A termo)

/-- Source: DL 18/2008 [anexo] art. 129-A n.º 3 (vigor 1900-01-01). Strict reading: only in the year that follows the end. -/
def janela129AEstrita (termo d : Date) : Bool := decide (termo < d) && decide (d ≤ ultimoDia129A termo)

/-- Source: DL 18/2008 [anexo] art. 129-A n.º 1, n.º 3 (vigor 1900-01-01). The simplified direct award may be used: the works,
goods or services are needed to rebuild affected areas or support people after an event that implied a declaration
(`necessaria`), the value is up to the ceiling, and the day is in the window. -/
def admissivel129A (k : Contratos.Tipo) (valor : Nat) (necessaria : Bool) (declaracao termo d : Date) : Bool :=
  necessaria && janela129A declaracao termo d &&
    match limite129A k with
    | some l => decide (valor ≤ l)
    | none => false

/-- Source: DL 18/2008 [anexo] art. 129-A n.º 2 (vigor 1900-01-01). Object, term and price must be put in writing when the
value is above the amount of article 128 n.º 1 (5 000 €, works 10 000 €). -/
def exigeEscrito129A (k : Contratos.Tipo) (valor : Nat) : Bool := decide (simplifiedCap k < valor)

/-- Source: DL 18/2008 [anexo] art. 129-A n.º 2, n.º 6 (vigor 1900-01-01). Is writing on day `escrito` in time? In general it
must precede the start of execution. If immediate execution is justified, it may come as late as the earlier of the end
of the 30 days from the start (`fim30`) and the day of the first invoice. -/
def escritoTempestivo129A (imediata : Bool) (inicio fim30 : Dia) (primeiraFatura : Option Dia) (escrito : Dia) : Bool :=
  decide (escrito < inicio) ||
    (imediata && decide (escrito ≤ match primeiraFatura with
      | some f => min fim30 f
      | none => fim30))

/-- Source: DL 18/2008 [anexo] art. 129-A n.º 4 (vigor 1900-01-01). Of the bars of article 113, n.º 2 (accumulated awards, with
n.ºs 3 and 4) and n.º 6 (entities set up to evade) do not apply; n.º 5 (free supplies) still does. -/
def impedida129A (_acumulado113n2 gratuitos113n5 _fraude113n6 : Bool) : Bool := gratuitos113n5

/-- The portal form of article 129-A n.º 5. -/
structure Formulario where
  objeto : Bool
  procedimento : Bool
  adjudicante : Bool
  adjudicatario : Bool
  preco : Bool
  prazoExecucao : Bool

/-- Source: DL 18/2008 [anexo] art. 129-A n.º 5 (vigor 1900-01-01). Publication on the public contracts portal is due when the
price is equal to or above the amount of article 128 n.º 1. -/
def exigePublicacao129A (k : Contratos.Tipo) (preco : Nat) : Bool := decide (simplifiedCap k ≤ preco)

/-- Source: DL 18/2008 [anexo] art. 129-A n.º 5 a) a f) (vigor 1900-01-01). The duty is met: not due, or a form with all six
items. -/
def publicacaoOK129A (k : Contratos.Tipo) (preco : Nat) (f : Option Formulario) : Bool :=
  !exigePublicacao129A k preco ||
    match f with
    | some f => f.objeto && f.procedimento && f.adjudicante && f.adjudicatario && f.preco && f.prazoExecucao
    | none => false

/-- Publication without a duty to write happens at exactly one price, the amount of article 128 n.º 1. -/
theorem art129A_fronteira (k : Contratos.Tipo) (p : Nat) :
    (exigePublicacao129A k p = true ∧ exigeEscrito129A k p = false) ↔ p = simplifiedCap k := by
  simp [exigePublicacao129A, exigeEscrito129A]; omega

/-- If the declaration did not end before it began, the readings of n.º 3 differ exactly on the days from the
declaration to its end (that fall within the year). -/
theorem janela129A_leituras (a b d : Date) (hab : a ≤ b) :
    (janela129A a b d = true ∧ janela129AEstrita b d = false) ↔ (a ≤ d ∧ d ≤ b ∧ d ≤ ultimoDia129A b) := by
  have hab' : a.key ≤ b.key := hab
  have h1 : (d ≤ b) ↔ ¬ (b < d) := by
    show d.key ≤ b.key ↔ ¬ (b.key < d.key); omega
  simp only [janela129A, janela129AEstrita, Bool.and_eq_true, Bool.and_eq_false_iff, decide_eq_true_eq,
    decide_eq_false_iff_not, h1]
  constructor
  · rintro ⟨⟨h2, h3⟩, h4 | h4⟩
    · exact ⟨h2, h4, h3⟩
    · exact absurd h3 h4
  · rintro ⟨h2, h4, h3⟩; exact ⟨⟨h2, h3⟩, Or.inl h4⟩

/-! ## Public tender: programme, list of competitors, auction, hearing -/

/-- Award criterion (article 74 n.º 1): multi-factor, or single-factor on an aspect that is or is not quantitative. -/
inductive Criterio | multifator | monofator (quantitativo : Bool)
  deriving DecidableEq, Repr

/-- Evaluation model, needed for the multi-factor criterion (article 74 n.º 2). -/
def Criterio.precisaModelo : Criterio → Bool
  | .multifator => true
  | .monofator _ => false

/-- Evaluation grid, needed for a single non-quantitative factor (article 74 n.º 3). -/
def Criterio.precisaGrelha : Criterio → Bool
  | .multifator => false
  | .monofator q => !q

/-- General period for keeping tenders open, in days (article 65). -/
def manutencaoGeral : Nat := 66

/-- Facts of a public tender on which the content of its programme depends. -/
structure Factos132 where
  delegacao : Bool             -- decision taken under delegated or sub-delegated power
  escolhaArtigo28 : Bool       -- procedure chosen under article 28
  docs57A : Bool               -- labour-cost document of article 57-A required
  linguaEstrangeira : Bool     -- some tender documents may be in a foreign language
  variantes : Bool             -- variant tenders admitted
  diasManutencao : Nat         -- period for keeping tenders open
  criterio : Criterio
  caucaoExigida : Bool
  ajusteDiretoFuturo : Bool    -- later direct award under article 25 n.º 1 a) or 27 n.º 1 a)
  reservado : Bool             -- reserved contract (articles 54-A or 250-D)
  pontuacaoMinima : Bool       -- minimum overall score set
  transmissaoEstabelecimento : Bool

/-- Items of article 132 n.º 1, in order, and the optional one of n.º 2. -/
inductive Item132
  | concurso | entidade | orgao | qualidadeDelegacao | fundamentoArtigo28 | valorOuPrecoBase | orgaoEsclarecimentos
  | docsHabilitacao | prazoHabilitacao | docs57 | docs57A | docsLinguaEstrangeira | seAdmiteVariantes | maxVariantes
  | prazoPropostas | prazoManutencao | modalidadeCriterio | modeloAvaliacao | grelhaAvaliacao
  | modoOuDispensaCaucao | valorCaucao | possibilidadeAjusteDireto | contratoReservado | pontuacaoGlobalMinima
  | listaTrabalhadores | precoAnormalmenteBaixo
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 132 n.º 1 a) a t), n.º 2 (vigor 2026-10-01). Whether the programme must state the item. The
abnormally low price (n.º 2) is optional; the worker list is only indicative but must be there. -/
def exige132 (f : Factos132) : Item132 → Bool
  | .qualidadeDelegacao => f.delegacao
  | .fundamentoArtigo28 => f.escolhaArtigo28
  | .docs57A => f.docs57A
  | .docsLinguaEstrangeira => f.linguaEstrangeira
  | .maxVariantes => f.variantes
  | .prazoManutencao => decide (manutencaoGeral < f.diasManutencao)
  | .modeloAvaliacao => f.criterio.precisaModelo
  | .grelhaAvaliacao => f.criterio.precisaGrelha
  | .valorCaucao => f.caucaoExigida
  | .possibilidadeAjusteDireto => f.ajusteDiretoFuturo
  | .contratoReservado => f.reservado
  | .pontuacaoGlobalMinima => f.pontuacaoMinima
  | .listaTrabalhadores => f.transmissaoEstabelecimento
  | .precoAnormalmenteBaixo => false
  | _ => true

/-- Source: DL 18/2008 [anexo] art. 132 n.º 1 (vigor 2026-10-01). The programme states everything it must. -/
def programaCompleto132 (f : Factos132) (indica : Item132 → Bool) : Prop :=
  ∀ i, exige132 f i = true → indica i = true

/-- Source: DL 18/2008 [anexo] art. 132 n.º 4 (vigor 2026-10-01), art. 164 n.º 6, art. 189 n.º 4 (vigor 1900-01-01). An
extra rule is allowed if it protects confidential information or the entity finds it convenient, and it does not prevent, restrict or
distort competition. -/
def regraAdicionalOK (protegeConfidencial conveniente afetaConcorrencia : Bool) : Bool :=
  (protegeConfidencial || conveniente) && !afetaConcorrencia

/-- Source: DL 18/2008 [anexo] art. 138 n.º 1, art. 177 n.º 1 (vigor 1900-01-01). Day on which the jury publishes the list of
competitors or candidates on the platform: the day after the submission period ends. -/
def diaLista (termo : Dia) : Dia := termo + 1

/-- Source: DL 18/2008 [anexo] art. 138 n.º 2, art. 177 n.º 2 (vigor 1900-01-01). Those on the list get a login and password and may
consult all the tenders or applications; nobody else may. -/
def podeConsultar (incluido : Bool) : Bool := incluido

/-- Source: DL 18/2008 [anexo] art. 138 n.º 3, art. 177 n.º 3 (vigor 1900-01-01). Complaint by someone left off the list: within
three days of publication, with proof of having submitted in time. -/
def reclamacaoOK (C : Cal) (publicacao dia : Dia) (incluido comprovativo : Bool) : Bool :=
  !incluido && comprovativo && decide (publicacao ≤ dia) && decide (dia ≤ fimUtil C publicacao 3)

/-- Outcome of a complaint. -/
inductive EfeitoReclamacao
  | indeferida
  | entraNaLista
  | novoPrazo (fecho novaLista : Dia)
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 138 n.º 4, art. 177 n.º 4 (vigor 1900-01-01). If the complaint is upheld but the tender or
application cannot be found, the jury sets a new period (`fecho`) and the list and access rules apply again. -/
def efeitoReclamacao (deferida encontrada : Bool) (fecho : Dia) : EfeitoReclamacao :=
  if !deferida then .indeferida
  else if encontrada then .entraNaLista
  else .novoPrazo fecho (diaLista fecho)

/-- Source: DL 18/2008 [anexo] art. 143 n.º 1 (vigor 1900-01-01). The auction may open only after two days have passed since the
invitations were sent. -/
def inicioLeilaoOK (C : Cal) (envioConvites inicio : Dia) : Bool := decide (fimUtil C envioConvites 2 < inicio)

/-- Source: DL 18/2008 [anexo] art. 143 n.º 2 (vigor 1900-01-01). The device must permanently show all competitors the overall
score and the ranking of all tenders and the new values of the attributes under auction. -/
def dispositivoLeilaoOK (pontuacaoGlobal ordenacao novosValores permanente aTodos : Bool) : Bool :=
  pontuacaoGlobal && ordenacao && novosValores && permanente && aTodos

/-- Source: DL 18/2008 [anexo] art. 147 (vigor 2021-06-20), art. 161-B n.º 1 b) (vigor 1900-01-01). Shortest period (days) for
competitors to comment on the preliminary report: five, or three if the entity uses the flexible regime to cut it.
`none`: a single tender, so no hearing (article 125 applies). -/
def minAudiencia147 (propostas : Nat) (reduzida : Bool) : Option Nat :=
  if propostas = 1 then none else some (if reduzida then 3 else 5)

/-- Source: DL 18/2008 [anexo] art. 147 (vigor 2021-06-20). The hearing is regular: the report goes to all competitors and the
period fixed, if a hearing is due, is not below the minimum. -/
def audienciaOK147 (propostas : Nat) (reduzida enviadoATodos : Bool) (prazo : Nat) : Bool :=
  match minAudiencia147 propostas reduzida with
  | none => true
  | some m => enviadoATodos && decide (m ≤ prazo)

/-! ## Urgent public tender -/

/-- Source: DL 18/2008 [anexo] art. 6-A n.º 1, art. 11 n.º 1 b) i), iv), v) (vigor 2026-10-01). Does
part II apply to a contract of this value? `semLimiar11`: it is one of those of article 11 n.ºs 2
and 3, to which it applies at any value. The exclusions of articles 4 to 5-B are not modelled. -/
def parteIIAplicavel (o : Objeto) (a : Adj) (valor : Nat) (semLimiar11 : Bool) : Bool :=
  match o, a with
  | .sociais, _ => decide (limiar .sociais a ≤ valor)
  | .obras, .sectorial | .bensServ, .sectorial => semLimiar11 || decide (limiar o a ≤ valor)
  | _, _ => true

/-- Source: DL 18/2008 [anexo] art. 155 a), b) (vigor 2026-10-01), with arts. 6-A n.º 1 and 11 n.º 1
(`parteIIAplicavel`). When the urgent tender may be used: urgency, single-factor criterion, and
either goods or services in current use up to the EU threshold, or works up to 300 000 €. -/
def urgente155 (o : Objeto) (a : Adj) (valor : Nat) (semLimiar11 urgencia usoCorrente : Bool)
    (c : Criterio) : Bool :=
  parteIIAplicavel o a valor semLimiar11 && urgencia && (c != .multifator) &&
    match o with
    | .obras => decide (valor ≤ 30000000)
    | .bensServ | .sociais => usoCorrente && decide (valor ≤ limiar o a)
    | .concessao => false

/-- Social services: below the threshold part II does not apply, and above it article 155 a) does
not allow the urgent tender. -/
theorem urgente155_sociais_so_no_limiar (a : Adj) (v : Nat) (s q : Bool) :
    urgente155 .sociais a v s true true (.monofator q) = true ↔ v = limiar .sociais a := by
  have hc : (Criterio.monofator q != .multifator) = true := by cases q <;> rfl
  cases a <;> simp [urgente155, parteIIAplicavel, limiar, hc]
  all_goals omega

/-- The same for goods and services in the special sectors, outside article 11 n.ºs 2 and 3. -/
theorem urgente155_setorial_so_no_limiar (v : Nat) (q : Bool) :
    urgente155 .bensServ .sectorial v false true true (.monofator q) = true ↔
      v = limiar .bensServ .sectorial := by
  have hc : (Criterio.monofator q != .multifator) = true := by cases q <;> rfl
  simp [urgente155, parteIIAplicavel, limiar, hc]
  omega

/-- Works in the special sectors, outside article 11 n.ºs 2 and 3: the limit of 300 000 € is below
the threshold at which part II begins, so the urgent tender is open at no value. -/
theorem urgente155_obras_setorial_nunca (v : Nat) (urgencia usoCorrente : Bool) (c : Criterio) :
    urgente155 .obras .sectorial v false urgencia usoCorrente c = false := by
  by_cases h : v ≤ 30000000
  · have : ¬ limiar .obras .sectorial ≤ v := by
      simp only [limiar, euThr]
      omega
    simp [urgente155, parteIIAplicavel, this]
  · simp [urgente155, h]

/-- The entity of `Law.Publico.Contratos` as an `Adj`. -/
def adjDe : Contratos.Entidade → Adj
  | .estado => .estado
  | .outra => .outra

/-- **Finding (depends on the urgent tender having no EU notice).** For goods and services, the
urgent tender is open while a tender without EU notice is not (article 20 n.º 1 b)) at exactly one
value: the EU threshold. -/
theorem art155_limiar_exato (e : Contratos.Entidade) (v : Nat) (s q : Bool) :
    (urgente155 .bensServ (adjDe e) v s true true (.monofator q) = true ∧
      admissible (.bens e) v .concNac = false) ↔ v = euThr (.bens e) := by
  have hc : (Criterio.monofator q != .multifator) = true := by cases q <;> rfl
  cases e <;> simp [urgente155, parteIIAplicavel, adjDe, limiar, admissible, hc]
  all_goals omega

/-- The other reading: with an EU notice, article 20 n.º 1 a) allows the tender at any value. This
is a clause of the definition of `admissible`. It does not mention `urgente155`, but as it holds for
every value, it holds for all those that article 155 a) accepts, the threshold included. -/
theorem art155_com_anuncio_ue (e : Contratos.Entidade) (v : Nat) :
    admissible (.bens e) v .concJOUE = true := by
  cases e <;> rfl

/-- Source: DL 18/2008 [anexo] art. 158 (vigor 2018-01-01). Shortest tender period in hours: 72 for works, 24 for goods and
services. -/
def minHoras158 (obras : Bool) : Nat := if obras then 72 else 24

/-- Source: DL 18/2008 [anexo] art. 158 (vigor 2018-01-01). The period from hour `ini` to hour `fim` (hours since day 0) is long
enough and lies wholly in working days. -/
def prazoUrgenteOK (C : Cal) (obras : Bool) (ini fim : Nat) : Prop :=
  ini + minHoras158 obras ≤ fim ∧ ∀ h, ini ≤ h → h < fim → C.biz (h / 24) = true

/-- Number of working-day hours in the `n` hours from `ini`. -/
def horasUteis (C : Cal) (ini : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => horasUteis C ini n + if C.biz ((ini + n) / 24) then 1 else 0

/-- Source: DL 18/2008 [anexo] art. 158 (vigor 2018-01-01). Softer reading: at least 24 or 72 of the hours fall in working
days, whatever lies between them. -/
def prazoUrgenteBrando (C : Cal) (obras : Bool) (ini fim : Nat) : Prop :=
  minHoras158 obras ≤ horasUteis C ini (fim - ini)

/-- A period that meets the literal reading also meets the softer one. -/
theorem literal_implica_brando (C : Cal) (o : Bool) (ini fim : Nat) (h : prazoUrgenteOK C o ini fim) :
    prazoUrgenteBrando C o ini fim := by
  obtain ⟨h1, h2⟩ := h
  have key : ∀ n, ini + n ≤ fim → horasUteis C ini n = n := by
    intro n
    induction n with
    | zero => intro _; rfl
    | succ n ih =>
      intro hn
      simp [horasUteis, ih (by omega), h2 (ini + n) (by omega) (by omega)]
  unfold prazoUrgenteBrando
  rw [key _ (by omega)]; omega

/-- Under the literal reading, a period for works starts on a Monday or Tuesday, or at the first instant of a
Wednesday, for every calendar. -/
theorem obras_urgente_inicio (C : Cal) (ini fim : Nat) (h : prazoUrgenteOK C true ini fim) :
    wd (ini / 24) ≤ 1 ∨ (wd (ini / 24) = 2 ∧ ini % 24 = 0) := by
  obtain ⟨h1, h2⟩ := h
  simp [minHoras158] at h1
  have b := fun k (hk : k < 72) => by
    have := biz_sub_bizW C _ (h2 (ini + k) (by omega) (by omega))
    simpa [bizW] using this
  have b0 := b 0 (by omega)
  have b1 := b 24 (by omega)
  have b2 := b 48 (by omega)
  have b3 := b 71 (by omega)
  unfold wd at *; omega

/-- Under the literal reading no period can be longer than 120 hours, since a longer one meets a weekend. -/
theorem prazoUrgente_max (C : Cal) (o : Bool) (ini fim : Nat) (h : prazoUrgenteOK C o ini fim) : fim ≤ ini + 120 := by
  obtain ⟨_, h2⟩ := h
  apply Classical.byContradiction; intro hc
  have b := fun k (hk : k ≤ 120) => by
    have := biz_sub_bizW C _ (h2 (ini + k) (by omega) (by omega))
    simpa [bizW] using this
  have b0 := b 0 (by omega)
  have b1 := b 24 (by omega)
  have b2 := b 48 (by omega)
  have b3 := b 72 (by omega)
  have b4 := b 96 (by omega)
  have b5 := b 120 (by omega)
  unfold wd at *; omega

/-- Source: DL 18/2008 [anexo] art. 159 (vigor 1900-01-01). Last day on which a competitor in an urgent tender is bound by the
tender: 10 days, with no extension of any kind. The start, the end of the submission period, comes from article 65. -/
def fimManutencao159 (C : Cal) (termoPropostas : Dia) : Dia := fimUtil C termoPropostas 10

/-- Source: DL 18/2008 [anexo] art. 161 (vigor 1900-01-01). Last day to present the qualification documents in an urgent tender:
two days from notification of the award, or fewer if the programme says so (a longer period there has no effect). -/
def limiteHabilitacao161 (C : Cal) (notificacao : Dia) (programa : Option Nat) : Dia :=
  fimUtil C notificacao (match programa with
    | some p => min p 2
    | none => 2)

/-! ## Flexible public tender (also applied to the special prior consultation by article 127-A n.º 3) -/

/-- Source: DL 18/2008 [anexo] art. 161-B n.º 1 a) (vigor 1900-01-01). Reasons for not dividing into lots are due when article
46-A n.º 2 requires them (`exigido46A`) and the entity has not used the power to dispense with them. -/
def fundamentaLotes161B (exigido46A regimeFlexivel dispensou : Bool) : Bool :=
  exigido46A && !(regimeFlexivel && dispensou)

/-- Source: DL 18/2008 [anexo] art. 161-B n.º 2 a), b) (vigor 1900-01-01). The security may be waived because the awardee shows
both that it cannot make a cash deposit for lack of liquidity, certified by an auditor or accountant, and that at least
two insurers or banks gave it neither the insurance nor the joint-liability declaration. -/
def impossibilidadeCaucao161B (faltaLiquidez comprovadaPorTermo : Bool) (entidadesQueRecusaram : Nat) : Bool :=
  faltaLiquidez && comprovadaPorTermo && decide (2 ≤ entidadesQueRecusaram)

/-- Source: DL 18/2008 [anexo] art. 161-B n.º 2 (vigor 1900-01-01). The security may be waived on the grounds of article 88 n.º 2
(price below 1 000 000 €, awardee under articles 2 or 7, contract under article 95 n.º 1 c)) or, only under the flexible regime, for impossibility. -/
def caucaoDispensavel161B (regimeFlexivel : Bool) (preco : Nat) (adjudicatario2ou7 contrato95c impossibilidade : Bool) : Bool :=
  caucaoDispensable preco || adjudicatario2ou7 || contrato95c || (regimeFlexivel && impossibilidade)

/-- Source: DL 18/2008 [anexo] art. 161-B n.º 3 (vigor 1900-01-01). When the security was waived for impossibility, the entity may
retain up to 10 % of a payment, if the specifications provide for it (article 88 n.º 3). -/
def retencaoOK161B (caucaoDispensada previstaNoCaderno : Bool) (pagamento retido : Nat) : Bool :=
  decide (retido = 0) || (caucaoDispensada && previstaNoCaderno && decide (10 * retido ≤ pagamento))

/-- Source: DL 18/2008 [anexo] art. 161-B n.º 4 (vigor 1900-01-01). Days to lodge an administrative challenge, for the other
parties to comment, and to decide: three each, instead of the five of articles 270, 273 and 274. -/
def diasImpugnacao (flexivel : Bool) : Nat := if flexivel then 3 else 5

/-- Source: DL 18/2008 [anexo] art. 161-B n.º 4 (vigor 1900-01-01). Last day to lodge the challenge, from notification. -/
def limiteImpugnar (C : Cal) (flexivel : Bool) (notificacao : Dia) : Dia :=
  fimUtil C notificacao (diasImpugnacao flexivel)

/-- Source: DL 18/2008 [anexo] art. 161-B n.º 4 (vigor 1900-01-01). Last day to decide, after which silence is rejection: from
lodging, or, if the other parties are heard, from the end of their period, itself counted from their notification. -/
def limiteDecidir (C : Cal) (flexivel : Bool) (apresentacao : Dia) (notificacaoContrainteressados : Option Dia) : Dia :=
  match notificacaoContrainteressados with
  | none => fimUtil C apresentacao (diasImpugnacao flexivel)
  | some n => fimUtil C (fimUtil C n (diasImpugnacao flexivel)) (diasImpugnacao flexivel)

/-! ## Restricted tender: programme and notice -/

/-- Source: DL 18/2008 [anexo] art. 187 n.º 1 (vigor 2026-10-01). Days for the qualification decision: 44, or a longer period
fixed in the programme. -/
def diasQualificacao (programa : Option Nat) : Nat :=
  match programa with
  | some p => max 44 p
  | none => 44

/-- Facts of a restricted tender on which the content of its programme depends. -/
structure Factos164 where
  delegacao : Bool
  escolhaArtigo28 : Bool
  requisitosMinimos : Bool          -- minimum technical or financial requirements set
  docsCapacidadeNaCandidatura : Bool -- their proof is due with the application
  docsTerceirosNaCandidatura : Bool  -- proof of third parties' resources is due with the application
  linguaEstrangeira : Bool
  sistemaSelecao : Bool             -- qualification by the selection system
  diasQualificacao : Nat            -- period for the qualification decision
  leilao : Bool
  criterio : Criterio
  ajusteDiretoFuturo : Bool
  reservado : Bool

/-- Items of article 164 n.º 1, in order. -/
inductive Item164
  | concurso | entidade | orgao | qualidadeDelegacao | fundamentoArtigo28 | valorOuPrecoBase | orgaoEsclarecimentos
  | docsHabilitacaoEPrazo | requisitosMinimos | docsCapacidade | prazoDocsCapacidade | docsTerceiros
  | prazoDocsTerceiros | docsLinguaEstrangeira | modeloCandidatos | numeroQualificar | prazoCandidaturas
  | prazoQualificacao | seHaLeilao | indicacoesLeilao | modalidadeCriterio | modeloAvaliacao | grelhaAvaliacao
  | possibilidadeAjusteDireto | contratoReservado
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 164 n.º 1 a) a u) (vigor 1900-01-01). Whether the programme must state the item. For proof of
capacity and of third parties' resources it states the documents if they come with the application, and otherwise the
period to present them after qualification. -/
def exige164 (f : Factos164) : Item164 → Bool
  | .qualidadeDelegacao => f.delegacao
  | .fundamentoArtigo28 => f.escolhaArtigo28
  | .requisitosMinimos => f.requisitosMinimos
  | .docsCapacidade => f.requisitosMinimos && f.docsCapacidadeNaCandidatura
  | .prazoDocsCapacidade => f.requisitosMinimos && !f.docsCapacidadeNaCandidatura
  | .docsTerceiros => f.requisitosMinimos && f.docsTerceirosNaCandidatura
  | .prazoDocsTerceiros => f.requisitosMinimos && !f.docsTerceirosNaCandidatura
  | .docsLinguaEstrangeira => f.linguaEstrangeira
  | .modeloCandidatos | .numeroQualificar => f.sistemaSelecao
  | .prazoQualificacao => decide (diasQualificacao none < f.diasQualificacao)
  | .indicacoesLeilao => f.leilao
  | .modeloAvaliacao => f.criterio.precisaModelo
  | .grelhaAvaliacao => f.criterio.precisaGrelha
  | .possibilidadeAjusteDireto => f.ajusteDiretoFuturo
  | .contratoReservado => f.reservado
  | _ => true

/-- Source: DL 18/2008 [anexo] art. 164 n.º 1, n) ii) (vigor 1900-01-01). The programme states everything it must, and under the
selection system the number of candidates to qualify is at least five. -/
def programaCompleto164 (f : Factos164) (indica : Item164 → Bool) (numeroAQualificar : Nat) : Prop :=
  (∀ i, exige164 f i = true → indica i = true) ∧ (f.sistemaSelecao = true → 5 ≤ numeroAQualificar)

/-- What the periodic indicative notice says, for article 167 n.º 3. `fimManifestacao`: last day for interested parties to
express interest, if stated. -/
structure AnuncioPeriodico where
  publicacao : Date
  indicaPrestacoes : Bool
  indicaConcursoLimitado : Bool
  fimManifestacao : Option Date

/-- Source: DL 18/2008 [anexo] art. 167 n.º 3 a), b), c) (vigor 1900-01-01). The periodic notice
replaces the tender notice: it states the performances, the procedure, and a period to express
interest that ends after the publication and at most 11 months from it. -/
def periodicoSubstitui (a : AnuncioPeriodico) : Bool :=
  a.indicaPrestacoes && a.indicaConcursoLimitado &&
    match a.fimManifestacao with
    | some f => decide (a.publicacao < f) && decide (f ≤ Law.Prazos.addMonths a.publicacao 11)
    | none => false

/-- The two notices of a restricted tender: in the Diário da República (n.º 1) and in the EU Official Journal (n.º 2,
article 131). -/
inductive Anuncio167 | diarioRepublica | jornalOficialUE
  deriving DecidableEq, Repr

/-- Which notice n.º 3 means by "o anúncio previsto no número anterior": that of n.º 2 (literal) or that of n.º 1. -/
inductive Leitura167 | literal | remissaoParaN1
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 167 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Whether a notice must be published. `exigeUE`: the EU
notice is compulsory for the contract. A valid periodic notice removes the EU one in both readings (n.º 3 also names the
special-sector notice of article 131 n.º 3) and the national one only in the second. -/
def exigeAnuncio167 (l : Leitura167) (exigeUE : Bool) (p : Option AnuncioPeriodico) : Anuncio167 → Bool
  | .jornalOficialUE => exigeUE && !(p.any periodicoSubstitui)
  | .diarioRepublica => !(p.any periodicoSubstitui && l == .remissaoParaN1)

/-- Source: DL 18/2008 [anexo] art. 167 n.º 4 (vigor 1900-01-01). An expression of interest is in order: in writing, with name, tax
number, address or seat, and e-mail address if the party has one. -/
def manifestacaoOK167 (escrita nome nif domicilio temEmail indicaEmail : Bool) : Bool :=
  escrita && nome && nif && domicilio && (!temEmail || indicaEmail)

/-- Source: DL 18/2008 [anexo] art. 167 n.º 5 (vigor 1900-01-01). The invitation to apply is in order: sent to all interested
parties at once, with the programme, after the period to express interest and within one month of its end. -/
def convite167OK (fimManifestacao envio : Date) (simultaneo comPrograma : Bool) : Bool :=
  simultaneo && comPrograma && decide (fimManifestacao < envio) && decide (envio ≤ Law.Prazos.addMonths fimManifestacao 1)

/-- Source: DL 18/2008 [anexo] art. 167 n.º 6 a) a d) (vigor 1900-01-01). What that invitation must state: the periodic notice, the
performances, the website and price of the specifications, and the duration of the contract. -/
def conteudoConvite167OK (anuncioPeriodico prestacoes sitioEPreco prazoVigencia : Bool) : Bool :=
  anuncioPeriodico && prestacoes && sitioEPreco && prazoVigencia

/-! ## Restricted tender: applications and qualification -/

/-- Source: DL 18/2008 [anexo] art. 173 (vigor 2018-01-01). Without EU notice, applications may close no earlier than six days
after the national notice is sent for publication. With EU notice this article does not apply. -/
def fechoCandidaturasOK173 (anuncioUE : Bool) (envioAnuncio fecho : Dia) : Bool :=
  anuncioUE || decide (envioAnuncio + 6 ≤ fecho)

/-- Source: DL 18/2008 [anexo] art. 185 (vigor 1900-01-01). Hearing of the candidates on the preliminary report: sent to all, with
a period of at least five days. A single candidate is heard too, unlike a single competitor under article 147. -/
def audienciaOK185 (enviadoATodos : Bool) (prazo : Nat) : Bool := enviadoATodos && decide (5 ≤ prazo)

/-- Source: DL 18/2008 [anexo] art. 187 n.º 1 (vigor 2026-10-01). Last day to decide on qualification and notify the candidates,
with the final report, from the end of the application period. -/
def limiteQualificacao (C : Cal) (termoCandidaturas : Dia) (programa : Option Nat) : Dia :=
  fimUtil C termoCandidaturas (diasQualificacao programa)

/-- Source: DL 18/2008 [anexo] art. 187 n.º 6 (vigor 2026-10-01). There is no qualification when unforeseen circumstances require
changing fundamental aspects of the tender documents, or supervening ones justify it (article 79 n.º 1 c) and d)). -/
def semQualificacao (circunstancias79c circunstancias79d : Bool) : Bool := circunstancias79c || circunstancias79d

/-- Source: DL 18/2008 [anexo] art. 187 n.º 7 a), b) (vigor 2026-10-01). The procedure ends because qualification is impossible:
no candidate, or all applications excluded. The list has one entry per application: is it excluded? -/
def extingue187 (excluidas : List Bool) : Bool := excluidas.isEmpty || excluidas.all id

/-- Source: DL 18/2008 [anexo] art. 187 n.º 8 (vigor 2026-10-01). All candidates must be notified of a decision not to qualify, or
of extinction because all applications were excluded. -/
def notificaTodos187 (c79c c79d : Bool) (excluidas : List Bool) : Bool :=
  semQualificacao c79c c79d || (!excluidas.isEmpty && excluidas.all id)

/-- The 44 days are working days, so they take at least 60 calendar days whatever the calendar. -/
theorem qualificacao_60_dias (C : Cal) (s : Dia) : s + 60 ≤ limiteQualificacao C s none :=
  cpa_weekend_floor C s 44 (by decide)

/-- What a qualified candidate did within the period set in the programme or the notification. -/
structure Comprovacao where
  soDeclarados : Bool          -- the minimum requirements had only been declared
  apresentouDocs : Bool        -- presented every supporting document
  demonstrou : Bool            -- showed that the minimum requirements are met
  compromissosTerceiros : Bool -- relies on commitments of third parties
  confirmou : Bool             -- confirmed them

/-- Source: DL 18/2008 [anexo] art. 188 n.º 1, n.º 2 (vigor 1900-01-01). The notification is in order: to all candidates, together
with a period of at least five days to present documents and confirm commitments. -/
def notificacaoOK188 (aTodos : Bool) (prazo : Nat) : Bool := aTodos && decide (5 ≤ prazo)

/-- Source: DL 18/2008 [anexo] art. 188 n.º 2 a), b) (vigor 1900-01-01). Last day to present documents and confirm commitments. -/
def fimDocumentos188 (C : Cal) (notificacao : Dia) (prazo : Nat) : Dia := fimUtil C notificacao prazo

/-- Source: DL 18/2008 [anexo] art. 188 n.º 2 a), b), n.º 3 a), b), c) (vigor 1900-01-01). A fact that makes the qualification lapse:
any document due is missing, the requirements are not shown to be met, or a third party's commitment is not confirmed.
Documents are due only if the requirements had merely been declared. -/
def factoCaducidade188 (c : Comprovacao) : Bool :=
  (c.soDeclarados && !c.apresentouDocs) || !c.demonstrou || (c.compromissosTerceiros && !c.confirmou)

/-- Source: DL 18/2008 [anexo] art. 188 n.º 4 (vigor 1900-01-01). The candidate must be given a period of at most five days to
comment in writing before the qualification is declared to have lapsed. -/
def pronunciaOK188 (prazo : Nat) : Bool := decide (1 ≤ prazo) && decide (prazo ≤ 5)

/-- State of the qualification of one candidate. -/
inductive Qualificacao | mantem | prazoAdicional | caduca
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 188 n.º 3, n.º 4 (vigor 1900-01-01). Effect of the fact, with article 86 n.ºs 1 and 4 adapted: a
formal irregularity that was cured (`suprida`) has none; if the fact is not imputable to the candidate an additional
period is given (`adicional`: not yet over, met or missed) and only missing it makes the qualification lapse. -/
def estadoQualificacao188 (c : Comprovacao) (suprida imputavel : Bool) (adicional : Option Bool) : Qualificacao :=
  if !factoCaducidade188 c || suprida then .mantem
  else if imputavel then .caduca
  else match adicional with
    | none => .prazoAdicional
    | some true => .mantem
    | some false => .caduca

/-- Source: DL 18/2008 [anexo] art. 188 n.º 4 (vigor 1900-01-01). When the qualification of `x`
lapses, the next ranked candidate takes the place (article 86 n.º 6, adapted); if `x` was not
qualified nothing changes. `reservas`: ranked candidates left out, best first; empty outside the
selection system, where candidates are not ranked. -/
def substitui188 {Candidato : Type} [DecidableEq Candidato]
    (qualificados reservas : List Candidato) (x : Candidato) : List Candidato :=
  if x ∈ qualificados then qualificados.erase x ++ reservas.take 1 else qualificados

/-- A replacement never makes the list longer. -/
theorem substitui188_length_le {Candidato : Type} [DecidableEq Candidato]
    (qualificados reservas : List Candidato) (x : Candidato) :
    (substitui188 qualificados reservas x).length ≤ qualificados.length := by
  unfold substitui188
  split
  · rename_i h
    have := List.length_pos_of_mem h
    simp only [List.length_append, List.length_erase_of_mem h, List.length_take]
    omega
  · exact Nat.le_refl _

/-! ## Restricted tender: invitation and tenders -/

/-- Source: DL 18/2008 [anexo] art. 189 n.º 1 (vigor 1900-01-01). Invitations are in order: each qualified candidate is sent one on
the day of the notification of the qualification decision, and nobody else is. Entries: qualified?, day of sending. -/
def convitesOK189 (notificacao : Dia) (candidatos : List (Bool × Option Dia)) : Bool :=
  candidatos.all fun c => c.2 == if c.1 then some notificacao else none

/-- Facts on which the content of the invitation depends. -/
structure Factos189 where
  anuncioUE : Bool          -- a notice under article 131 n.ºs 1 to 3 was published
  docs57c : Bool            -- documents of article 57 n.º 1 c) required
  linguaEstrangeira : Bool
  variantes : Bool
  diasManutencao : Nat
  caucaoExigida : Bool

/-- Items of article 189 n.º 2, in order. -/
inductive Item189
  | concurso | anuncioNacional | anuncioUE | docs57c | docsLinguaEstrangeira | seAdmiteVariantes | maxVariantes
  | prazoPropostas | prazoManutencao | modoOuDispensaCaucao | valorCaucao
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 189 n.º 2 a) a i) (vigor 1900-01-01). Whether the invitation must state the item. -/
def exige189 (f : Factos189) : Item189 → Bool
  | .anuncioUE => f.anuncioUE
  | .docs57c => f.docs57c
  | .docsLinguaEstrangeira => f.linguaEstrangeira
  | .maxVariantes => f.variantes
  | .prazoManutencao => decide (manutencaoGeral < f.diasManutencao)
  | .valorCaucao => f.caucaoExigida
  | _ => true

/-- Source: DL 18/2008 [anexo] art. 189 n.º 2 (vigor 1900-01-01). The invitation states everything it must. -/
def conviteCompleto189 (f : Factos189) (indica : Item189 → Bool) : Prop := ∀ i, exige189 f i = true → indica i = true

/-- Source: DL 18/2008 [anexo] art. 189 n.º 6 (vigor 1900-01-01). Which rule holds when the documents differ: the programme, then
the invitation, then the notices. `none`: the document is silent on the point. -/
def prevalece189 {α : Type} (programa convite anuncio : Option α) : Option α :=
  match programa, convite with
  | some r, _ => some r
  | none, some r => some r
  | none, none => anuncio

/-- Source: DL 18/2008 [anexo] art. 190 n.º 1, n.º 2 (vigor 2018-01-01). Shortest tender period (days from sending the invitation)
without EU notice: six; 14 for works, which may be cut to six if the works are manifestly simple. -/
def minPropostas190 (obras manifestaSimplicidade : Bool) : Nat :=
  if obras && !manifestaSimplicidade then 14 else 6

/-- From a weekday, five working days take at least a calendar week. -/
theorem cinco_dias_uma_semana (C : Cal) (s : Nat) (hs : bizW s = true) : s + 7 ≤ cpaEnd C false s 5 := by
  have h1 := bizW_five s hs
  have h2 := addC_sub C.biz bizW (biz_sub_bizW C) s 5
  have h3 := roll_ge C.opn (addC C.biz s 5)
  unfold cpaEnd
  simp only [Bool.false_eq_true, ↓reduceIte]
  omega

/-- For a notification and invitation sent on a weekday (Monday to Friday) and with the shortest periods, tenders for
goods or services close before the candidate's period to prove its capacity ends, whatever the holidays. -/
theorem propostas_antes_dos_documentos (C : Cal) (s : Nat) (hs : bizW s = true) (simples : Bool) :
    s + minPropostas190 false simples < fimDocumentos188 C s 5 := by
  have h : minPropostas190 false simples = 6 := by simp [minPropostas190]
  rw [h]
  exact cinco_dias_uma_semana C s hs

/-- A prior information notice, for article 191 n.º 2. -/
structure PreInformacao where
  envio : Date                -- day it was sent for publication
  contemplaPrestacoes : Bool  -- it covers the performances of the contract
  informacaoCompleta : Bool   -- it had all the information of annex V, part B, section I, then available

/-- The prior notice shortens the tender period: it covers the contract, was complete, and was sent
at least 35 working days, counted back from the day the tender notice was sent, and at most 12
months before it.

Source: DL 18/2008 [anexo] arts. 191 n.º 2 a), b) (vigor 2021-06-20) and 470 n.º 1; DL 4/2015
[anexo] art. 87 b), c) (vigor 1900-01-01), counted back. -/
def preInformacaoReduz (C : Cal) (p : PreInformacao) (envioAnuncio : Date) : Bool :=
  p.contemplaPrestacoes && p.informacaoCompleta &&
    decide (addC C.biz (p.envio.toDays - 1) 35 < envioAnuncio.toDays) &&
    decide (envioAnuncio ≤ Law.Prazos.addMonths p.envio 12)

/-- For a tender notice sent on Friday 20 March 2026, a prior notice sent on Sunday 1 February is
too late and one sent on Friday 30 January is in time. -/
example :
    let enviada := fun dia : Date => preInformacaoReduz pt ⟨dia, true, true⟩ ⟨2026, 3, 20⟩
    enviada ⟨2026, 2, 1⟩ = false ∧ enviada ⟨2026, 1, 30⟩ = true := by decide +kernel

/-- Source: DL 18/2008 [anexo] art. 191 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5 (vigor 2021-06-20). Shortest tender period (days from sending
the invitation) with EU notice: 25; 10 with a qualifying prior notice, in the special sectors, or in duly reasoned
urgency. The urgency reduction to 15 days of article 136 n.º 3 does not apply (n.º 4). -/
def minPropostas191 (preInformacao sectorEspecial urgencia : Bool) : Nat :=
  if preInformacao || sectorEspecial || urgencia then 10 else 25

/-- Source: DL 18/2008 [anexo] art. 190 n.º 1 (vigor 2018-01-01), art. 191 n.º 1 (vigor 2021-06-20). Tenders may close on day `fecho`:
not before the minimum, counted from the day the invitation was sent. -/
def fechoPropostasOK (minimo : Nat) (envioConvite fecho : Dia) : Bool := decide (envioConvite + minimo ≤ fecho)

/-- Source: DL 18/2008 [anexo] art. 192 n.º 1, n.º 2 (vigor 1900-01-01). Period open to agreement: a special-sector entity may fix
one below the minimum of article 191 n.º 3 (`minimo191n3`), but never below 10 days. -/
def prazoAcordavel192 (minimo191n3 : Nat) (sectorEspecial : Bool) (prazo : Nat) : Bool :=
  sectorEspecial && decide (prazo < minimo191n3) && decide (10 ≤ prazo)

/-- Source: DL 18/2008 [anexo] art. 192 n.º 3, n.º 4 (vigor 1900-01-01). Is a written disagreement
in time? Not before the day the candidate received the invitation, and within two days of it. -/
def discordanciaTempestiva192 (C : Cal) (rececao dia : Dia) : Bool :=
  decide (rececao ≤ dia ∧ dia ≤ fimUtil C rececao 2)

/-- Source: DL 18/2008 [anexo] art. 192 n.º 3, n.º 4 (vigor 1900-01-01). Tender period after the candidates' reaction: as fixed if
no qualified candidate disagreed in time, otherwise 19 days from sending the invitation, notified to all at once. -/
def prazoFinal192 (prazo : Nat) (discordanciasTempestivas : List Bool) : Nat :=
  if discordanciasTempestivas.any id then 19 else prazo

/-- Source: DL 18/2008 [anexo] art. 192 n.º 5 (vigor 1900-01-01). The extension rules of article 64 do not apply to a period that was
accepted because nobody disagreed. -/
def prorrogavel192 (discordanciasTempestivas : List Bool) : Bool := discordanciasTempestivas.any id

/-- With article 191 n.º 3 in force, no period whatever can be fixed under article 192. -/
theorem art192_vazio (preInformacao urgencia sector : Bool) (prazo : Nat) :
    prazoAcordavel192 (minPropostas191 preInformacao true urgencia) sector prazo = false := by
  cases sector <;> simp [prazoAcordavel192, minPropostas191]

/-- Article 192 has content only if the minimum of article 191 n.º 3 is above 10 days. -/
theorem art192_util_sse (m : Nat) : (∃ p, prazoAcordavel192 m true p = true) ↔ 10 < m := by
  simp only [prazoAcordavel192, Bool.true_and, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨p, h1, h2⟩; omega
  · intro h; exact ⟨10, h, Nat.le_refl _⟩

/-! ## Negotiation procedure and competitive dialogue -/

/-- Source: DL 18/2008 [anexo] art. 198 n.º 1, n.º 2, n.º 3 (vigor 2018-01-01). Shortest application period in the negotiation
procedure: 30 days, or 25 if a periodic notice with the indications of article 167 n.º 3 was published; up to seven days
less if the notices were prepared and sent electronically in the required format. -/
def minCandidaturas198 (anuncioPeriodico eletronico : Bool) : Nat :=
  (if anuncioPeriodico then 25 else 30) - (if eletronico then 7 else 0)

/-- Source: DL 18/2008 [anexo] art. 198 n.º 1, n.º 2 (vigor 2018-01-01). Applications may close on day `fecho`. The minimum runs from
the sending of the notice to the EU Publications Office or, with a periodic notice, of the invitation to apply. -/
def fechoCandidaturasOK198 (anuncioPeriodico eletronico : Bool) (envioAnuncio envioConvite fecho : Dia) : Bool :=
  decide ((if anuncioPeriodico then envioConvite else envioAnuncio) + minCandidaturas198 anuncioPeriodico eletronico ≤ fecho)

/-- Notice of the first dialogue session is in order: date, time and place, to every qualified
candidate whose solution was admitted, at least three working days ahead, counted back from the
session. The jury schedules the other sessions freely.

Source: DL 18/2008 [anexo] arts. 214 n.º 1 (vigor 1900-01-01) and 470 n.º 1; DL 4/2015 [anexo]
art. 87 b), c) (vigor 1900-01-01), counted back. -/
def primeiraSessaoOK214 (C : Cal) (notificacao sessao : Dia) (dataHoraLocal aTodosAdmitidos : Bool) : Bool :=
  dataHoraLocal && aTodosAdmitidos && decide (addC C.biz (notificacao - 1) 3 < sessao)

/-- For a session on Wednesday 18 March 2026, a notice on Sunday the 15th is too late and one on
Friday the 13th is in time. -/
example :
    let notificada := fun dia : Date =>
      primeiraSessaoOK214 pt dia.toDays (Date.toDays ⟨2026, 3, 18⟩) true true
    notificada ⟨2026, 3, 15⟩ = false ∧ notificada ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Who appears for a candidate at a dialogue session. -/
inductive Representante | legal | comumDoAgrupamento | tecnico
  deriving DecidableEq, Repr

/-- Article 214 n.º 6: either representative will do, or only the common one if there is one. -/
inductive Leitura214 | alternativa | soComum
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 214 n.º 6 (vigor 1900-01-01). The candidate is duly represented,
in each reading. Technicians may come along but do not suffice. `representanteComum`: the candidate
is a group that has one. -/
def representacaoOK214 (l : Leitura214) (representanteComum : Bool)
    (presentes : List Representante) : Bool :=
  let comum := representanteComum && presentes.contains .comumDoAgrupamento
  match l with
  | .alternativa => presentes.contains .legal || comum
  | .soComum => if representanteComum then comum else presentes.contains .legal

/-- The readings differ exactly when a group with a common representative sends only the legal
representatives of its members. -/
theorem leituras214 (r : Bool) (presentes : List Representante) :
    representacaoOK214 .alternativa r presentes ≠ representacaoOK214 .soComum r presentes ↔
      r = true ∧ presentes.contains .legal = true ∧
        presentes.contains .comumDoAgrupamento = false := by
  unfold representacaoOK214
  generalize presentes.contains .legal = legal
  generalize presentes.contains .comumDoAgrupamento = comum
  revert r legal comum
  decide

/-- Source: DL 18/2008 [anexo] art. 214 n.º 2, n.º 4 (vigor 1900-01-01). A session is in order: the jury meets one candidate alone,
gives no discriminatory information, and minutes are signed by those present or record the refusal to sign
(article 120 n.º 3). -/
def sessaoOK214 (candidatosPresentes : Nat) (informacaoDiscriminatoria ata assinadaOuRecusaMencionada : Bool) : Bool :=
  decide (candidatosPresentes = 1) && !informacaoDiscriminatoria && ata && assinadaOuRecusaMencionada

/-- Source: DL 18/2008 [anexo] art. 214 n.º 3, n.º 4 (vigor 1900-01-01). A candidate's solution or information may be disclosed to
others only with its express written consent if given in confidence; other information is secret while the dialogue
phase lasts (article 120 n.º 5). -/
def podeDivulgar214 (confidencial consentimentoEscrito faseEmCurso : Bool) : Bool :=
  consentimentoEscrito || (!confidencial && !faseEmCurso)

/-- Source: DL 18/2008 [anexo] art. 214 n.º 5 a), b) (vigor 1900-01-01). The dialogue goes on until the jury identifies a solution
that can meet the entity's needs or declares that none does. -/
def dialogoProssegue214 (identificouSolucao declarouNenhuma : Bool) : Bool := !identificouSolucao && !declarouNenhuma

end Law.Acts.DL_18_2008.P003
