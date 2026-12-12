import Law.Common
import Law.Prazos.Counting
import Law.Civil.GeralObrigacoes

/-!
# Código Civil (DL 47344/1966, annex): successions, periods and conditions (arts. 2020.º–2270.º)

## Articles formalized
2020 (maintenance of the surviving partner), 2034 (indignity), 2046 (estate not yet accepted,
*herança jacente*), 2049 (notice to the heirs), 2059 (lapse of the right to accept), 2067 (creditors of
the person who repudiates), 2070 (preferences), 2080 (who is *cabeça-de-casal*), 2101 (right to demand
partition), 2103-A (home of the family), 2130 (pre-emption of co-heirs), 2166 and 2167 (disinheritance and
its challenge), 2178 (reduction of gifts), 2196 (gift to the accomplice in adultery), 2209 (closed will),
2248 (resolution for breach of a charge), 2258 (legacy of usufruct), 2270 (delivery of a legacy).

## Modelling choices and readings
* Periods in months and years follow art. 279.º c) (`Law.Civil.GeralObrigacoes.addMonths`), periods in days
  `Law.Prazos.ccEnd` (so "quinze dias" are two weeks, art. 279.º d)). Where an act must be done by the
  end of a period, an end on a Sunday or holiday moves to the next open day, and for acts in court
  judicial holidays count as Sundays (art. 279.º e)): `fimPrazo`. Where the period only measures a state
  (arts. 2046.º, 2070.º, 2080.º, 2101.º, 2103.º-A, 2196.º, 2258.º) there is no transfer.
* For rights that can be exercised in or out of court, `emJuizo` says which.
* 2034 b): the penalty "superior a dois anos" is that of the crime falsely attributed, not that of the
  slander. 2034 d): "dolosamente" governs the acts on the will; taking advantage of them is a separate case.
* 2166 n.º 1 a): homicide and slanderous denunciation are crimes against the person or honour; false
  testimony is left to line b), which needs no minimum penalty.
* 2049 n.º 1: the fifteen days run from the calling ("seguintes").
* 2080: a person who fits several lines holds the first. N.ºs 2 to 4 rank only the candidates of lines c)
  and d); several executors are appointed jointly (art. 2329.º n.º 1) and are not ranked here.
* 2101 n.º 2: whether a convention for more than five years is void or is cut to five years is not said
  (`reduz`).
* 2103-A n.º 2 refers to "n.º 2 do artigo 1093.º", see Observations; `Remissao` selects the reading.
* 2130 n.º 1: without notice, the action of art. 1410.º (six months from knowledge of the essential
  elements of the sale, price deposited within 15 days of the action).
* 2258: a longer term fixed by the testator for a legal person is cut to the 30 years of art. 1443.º.
* 2270: whether the exception for impossibility also covers the second part ("dentro do mesmo prazo") is
  left open (`ressalvaNoGenero`). The text does not say when delivery is due once the year is excused.
* Judgments of fact are `Bool` inputs (justified refusal of maintenance, essential subrogation, ...).

## Findings
* `sem_nascimento_jacente_sem_fim`: art. 2046 n.º 2 extends the state of *herança jacente* "até ao nascimento
  completo e com vida do nascituro" when procedures are pending at the end of the three years. It gives no
  end for procedures that fail: read literally, the estate then stays *jacente* for ever. Lei 32/2006
  art. 23.º n.º 5 repeats the words and art. 22.º limits the start and the number of attempts, not the
  outcome. Reading "caso esteja pendente" as "enquanto" removes the gap (`cessacao_termina_jacencia`).
* `testamento_publico_sem_caducidade`: art. 2167 counts the two years "a contar da abertura do testamento".
  Only closed and international wills are opened (Código do Notariado, DL 207/1995, arts. 111.º–112.º); a
  disinheritance in a public will has no such event, so on the literal text the period never starts.
  It depends on not reading the words as the opening of the succession, nor falling back on art. 329.º.

## Observations (not claimed as errors)
* `remissao_1093_leituras`: art. 2103-A n.º 2 excuses absence "nos casos previstos no n.º 2 do artigo
  1093.º", which today lists the people deemed to live with the tenant. The pointer is saved only by two
  transitional rules (DL 321-B/1990 art. 4.º, to RAU art. 64.º n.º 2; Lei 6/2006 art. 60.º n.º 2, to the
  equivalent place of the new regime), which lead to art. 1072.º n.º 2. The two readings differ exactly
  when an excused absence exceeds one year.
* `reducao_ate_doze_anos`: the recipient of a gift can be sued up to twelve years after the forced heir
  learns of the call (ten to accept, two more from acceptance).
* `indignidade_e_deserdacao_nao_coincidem`: neither list contains the other.
* `separacao_de_facto_ate_seis_anos_nao_salva`: a separation long enough for divorce (art. 1781.º a)) does not
  save the gift of art. 2196.º until it exceeds six years.
* `encargo_vencido_apos_vinte_anos`: a charge first in default after the twenty years of art. 2248 n.º 3
  never allows resolution.

## Left out
Effects of indignity and its declaration (arts. 2035.º–2038.º, partly in `Law.Civil.Familia2`); amount of
maintenance; excuse and removal of the *cabeça-de-casal*; suspension agreed or provided by other laws.
-/

namespace Law.Acts.DL_47344_1966.P006
open Law Law.Date
open Law.Prazos (Cal roll ccOpen ccJuizoOpen ccEnd)
open Law.Civil.GeralObrigacoes (addMonths addYears WF wf_addMonths addMonths_mono addMonths_chain_le le_trans')

/-! ## Common pieces -/

/-- Last day (day number) to act within `k` months of `s`: arts. 279.º c) and e), 296.º. -/
def fimPrazo (C : Cal) (emJuizo : Bool) (s : Date) (k : Nat) : Nat :=
  roll (if emJuizo then ccJuizoOpen C else ccOpen C) (addMonths s k).toDays

/-- A fact with a date has happened by `t`. -/
def ate (o : Option Date) (t : Date) : Bool :=
  match o with
  | some d => decide (d ≤ t)
  | none => false

/-! ## Art. 2020.º: maintenance from the estate, de facto union -/

/-- Claim of the surviving member of a de facto union. -/
structure AlimentosUniao where
  membroSobrevivo : Bool
  morte : Date
  /-- day on which the right was exercised -/
  exercicio : Date
  emJuizo : Bool
  /-- facts of art. 2019.º, "com as necessárias adaptações" -/
  casou : Bool
  novaUniao : Bool
  indignoPeloComportamento : Bool

/-- Source: DL 47344/1966 [anexo] art. 2020 n.º 2 (vigor 2010-09-04). The right lapses if not exercised in the two years after the death. -/
def caducou2020 (C : Cal) (a : AlimentosUniao) : Bool :=
  decide (fimPrazo C a.emJuizo a.morte 24 < a.exercicio.toDays)

/-- Source: DL 47344/1966 [anexo] art. 2020 n.ºs 1, 2, 3 (vigor 2010-09-04). Right against the estate: survivor, in time, and no ground of cessation of art. 2019.º. -/
def temAlimentos2020 (C : Cal) (a : AlimentosUniao) : Bool :=
  a.membroSobrevivo && !caducou2020 C a && !(a.casou || a.novaUniao || a.indignoPeloComportamento)

/-! ## Arts. 2034.º, 2166.º, 2167.º: indignity and disinheritance -/

/-- Person against whom the crime was committed, seen from the deceased. -/
inductive Vitima
  | autorDaSucessao | conjuge | descendente | ascendente | adoptante | adoptado
  | terceiro
  deriving DecidableEq, Repr

/-- The persons listed in both articles. -/
def Vitima.protegida : Vitima → Bool
  | .terceiro => false
  | _ => true

inductive Participacao
  | autor | cumplice | outra
  deriving DecidableEq, Repr

inductive Crime
  /-- consummated or not: "ainda que não consumado" -/
  | homicidioDoloso (consumado : Bool)
  /-- `penaImputado`: months of prison for the crime falsely attributed -/
  | denunciaCaluniosa (penaImputado : Nat)
  | falsoTestemunho (penaImputado : Nat)
  /-- other crime; `pessoaBensOuHonra`: against the person, property or honour -/
  | outro (doloso pessoaBensOuHonra : Bool)
  deriving DecidableEq, Repr

/-- A conviction. `pena`: months of prison provided for the crime of the conviction. -/
structure Condenacao where
  crime : Crime
  participacao : Participacao
  vitima : Vitima
  pena : Nat
  deriving DecidableEq, Repr

/-- Facts about a person called to the succession. -/
structure Sucessivel where
  condenacoes : List Condenacao
  /-- induced the deceased, by deceit or coercion, to make, revoke or change the will -/
  induziuTestamento : Bool
  /-- prevented it by the same means -/
  impediuTestamento : Bool
  /-- removed, hid, destroyed, forged or suppressed the will, before or after the death -/
  actoSobreTestamento : Bool
  /-- that act was intentional -/
  actoDoloso : Bool
  /-- took advantage of one of those facts -/
  aproveitou : Bool
  /-- refused due maintenance to the deceased or the spouse -/
  recusouAlimentos : Bool
  /-- the refusal had a just cause -/
  justaCausa : Bool

/-- Source: DL 47344/1966 [anexo] art. 2034 a) (vigor 1900-01-01). Conviction, as author or accomplice, of intentional homicide, even if attempted, of a protected person. -/
def indigno_a (c : Condenacao) : Bool :=
  c.vitima.protegida && (match c.participacao with | .outra => false | _ => true) &&
    (match c.crime with | .homicidioDoloso _ => true | _ => false)

/-- Source: DL 47344/1966 [anexo] art. 2034 b) (vigor 1900-01-01). Slanderous denunciation or false testimony about a crime with prison over two years. -/
def indigno_b (c : Condenacao) : Bool :=
  c.vitima.protegida &&
    (match c.crime with
      | .denunciaCaluniosa p => decide (24 < p)
      | .falsoTestemunho p => decide (24 < p)
      | _ => false)

/-- Source: DL 47344/1966 [anexo] art. 2034 (vigor 1900-01-01). Any of the four grounds a) to d) of indignity. -/
def indigno (s : Sucessivel) : Bool :=
  s.condenacoes.any indigno_a || s.condenacoes.any indigno_b ||
    (s.induziuTestamento || s.impediuTestamento) ||
    ((s.actoSobreTestamento && s.actoDoloso) || s.aproveitou)

/-- The three causes of art. 2166.º n.º 1. -/
inductive Causa
  /-- a) -/
  | crimeDoloso
  /-- b) -/
  | caluniaOuFalsoTestemunho
  /-- c) -/
  | recusaDeAlimentos
  deriving DecidableEq, Repr

/-- An intentional crime against person, property or honour. Homicide is against the person; slanderous
denunciation is taken as against honour; false testimony is left to line b). -/
def Crime.dolosoContraPessoaBensHonra : Crime → Bool
  | .homicidioDoloso _ => true
  | .denunciaCaluniosa _ => true
  | .falsoTestemunho _ => false
  | .outro d p => d && p

/-- Source: DL 47344/1966 [anexo] art. 2166 n.º 1 a), b), c) (vigor 1900-01-01). The stated cause really occurs. -/
def ocorre (s : Sucessivel) : Causa → Bool
  | .crimeDoloso => s.condenacoes.any fun c =>
      c.crime.dolosoContraPessoaBensHonra && c.vitima.protegida && decide (6 < c.pena)
  | .caluniaOuFalsoTestemunho => s.condenacoes.any fun c => c.vitima.protegida &&
      (match c.crime with | .denunciaCaluniosa _ => true | .falsoTestemunho _ => true | _ => false)
  | .recusaDeAlimentos => s.recusouAlimentos && !s.justaCausa

/-- A clause of disinheritance. -/
structure Deserdacao where
  herdeiroLegitimario : Bool
  emTestamento : Bool
  /-- cause expressly declared, if any -/
  causa : Option Causa

/-- Source: DL 47344/1966 [anexo] art. 2166 n.º 1 (vigor 1900-01-01). Forced heir, in a will, with a declared cause that is one of the listed facts. -/
def deserdacaoFundada (d : Deserdacao) (s : Sucessivel) : Bool :=
  d.herdeiroLegitimario && d.emTestamento &&
    (match d.causa with | some c => ocorre s c | none => false)

/-- Source: DL 47344/1966 [anexo] art. 2167 (vigor 1900-01-01). The action based on the absence of the cause is in time: two years from the opening of the will; with no opening the period has not started. -/
def impugnacaoATempo (C : Cal) (aberturaDoTestamento : Option Date) (accao : Date) : Bool :=
  match aberturaDoTestamento with
  | some a => decide (accao.toDays ≤ fimPrazo C true a 24)
  | none => true

/-- Source: DL 47344/1966 [anexo] arts. 2166 n.º 1, 2167 (vigor 1900-01-01). A disinheritance made in due form stands unless the absence of the cause is raised in time; `accao` is the day of the action, if any. -/
def deserdacaoSubsiste (C : Cal) (d : Deserdacao) (s : Sucessivel) (aberturaDoTestamento accao : Option Date) : Bool :=
  d.herdeiroLegitimario && d.emTestamento &&
    (match d.causa with
      | none => false
      | some c => ocorre s c ||
          (match accao with
            | some t => !impugnacaoATempo C aberturaDoTestamento t
            | none => true))

/-- Source: DL 47344/1966 [anexo] arts. 2034, 2166 n.º 2 (vigor 1900-01-01). No capacity to succeed: unworthy, or disinherited and so treated as unworthy for all effects. -/
def semCapacidadeSucessoria (s : Sucessivel) (deserdado : Bool) : Bool := indigno s || deserdado

/-- A conviction for slander about a minor crime allows disinheritance, not indignity; deceit in the
making of the will is indignity, but not a cause for disinheritance. -/
theorem indignidade_e_deserdacao_nao_coincidem :
    (∃ s, ocorre s .caluniaOuFalsoTestemunho = true ∧ indigno s = false) ∧
    (∃ s, indigno s = true ∧ ∀ c, ocorre s c = false) := by
  refine ⟨⟨⟨[⟨.denunciaCaluniosa 24, .autor, .conjuge, 36⟩], false, false, false, false, false, false,
    false⟩, by decide⟩, ⟨⟨[], true, false, false, false, false, false, false⟩, by decide, ?_⟩⟩
  intro c; cases c <;> decide

/-- A false cause that nobody challenges within two years of the opening excludes the heir all the same. -/
theorem causa_falsa_consolida (C : Cal) (d : Deserdacao) (s : Sucessivel) (c : Causa) (a t : Date)
    (hl : d.herdeiroLegitimario = true) (ht : d.emTestamento = true) (hc : d.causa = some c)
    (h : fimPrazo C true a 24 < t.toDays) :
    deserdacaoSubsiste C d s (some a) (some t) = true := by
  simp [deserdacaoSubsiste, impugnacaoATempo, hl, ht, hc]
  right; exact h

inductive FormaTestamento
  | publico | cerrado | internacional
  deriving DecidableEq, Repr

/-- Opening of a will: an act provided only for closed and international wills
(Código do Notariado, DL 207/1995 [anexo] arts. 111.º and 112.º). -/
def abertura (f : FormaTestamento) (instrumento : Date) : Option Date :=
  match f with
  | .publico => none
  | _ => some instrumento

/-- **Finding**: on the literal text of art. 2167.º, the challenge to a disinheritance made in a public will
never lapses, while for the other forms it does. -/
theorem testamento_publico_sem_caducidade (C : Cal) (i t : Date) :
    impugnacaoATempo C (abertura .publico i) t = true ∧
    (fimPrazo C true i 24 < t.toDays → impugnacaoATempo C (abertura .cerrado i) t = false) := by
  refine ⟨rfl, fun h => ?_⟩
  simp [impugnacaoATempo, abertura]; exact h

/-! ## Art. 2046.º: *herança jacente* -/

/-- An estate, with the facts relevant to n.º 2. -/
structure Heranca where
  morte : Date
  aceite : Option Date
  /-- declared vacant in favour of the State -/
  declaradaVaga : Option Date
  /-- consent to post-mortem insemination given under the law -/
  consentimentoPostMortem : Bool
  /-- lawful procedures pending at the end of the three years -/
  procedimentosPendentes : Bool
  /-- complete birth, with life -/
  nascimento : Option Date
  /-- definitive end of the procedures without a live birth -/
  cessacao : Option Date

/-- Source: DL 47344/1966 [anexo] art. 2046 n.º 1 (vigor 2021-11-13). Open, not yet accepted nor declared vacant. -/
def jacente1 (h : Heranca) (t : Date) : Bool :=
  decide (h.morte ≤ t) && !ate h.aceite t && !ate h.declaradaVaga t

/-- Source: DL 47344/1966 [anexo] art. 2046 n.º 2 (vigor 2021-11-13). With consent, three years from the death; if procedures are pending, until the live birth (`enquanto`: or until they end without one). -/
def jacente2 (enquanto : Bool) (h : Heranca) (t : Date) : Bool :=
  h.consentimentoPostMortem && decide (h.morte ≤ t) &&
    (decide (t ≤ addYears h.morte 3) ||
      (h.procedimentosPendentes && !ate h.nascimento t && !(enquanto && ate h.cessacao t)))

/-- Source: DL 47344/1966 [anexo] art. 2046 n.ºs 1, 2 (vigor 2021-11-13). The estate is *jacente* at `t`; acceptance does not end the state of n.º 2 ("mantém-se jacente"). -/
def jacente (enquanto : Bool) (h : Heranca) (t : Date) : Bool := jacente1 h t || jacente2 enquanto h t

/-- **Finding**: if the pending procedures never lead to a live birth, the literal text keeps the estate
*jacente* at every later date, even when the heirs have accepted and the procedures have ended. -/
theorem sem_nascimento_jacente_sem_fim (h : Heranca) (hc : h.consentimentoPostMortem = true)
    (hp : h.procedimentosPendentes = true) (hn : h.nascimento = none) (t : Date) (ht : h.morte ≤ t) :
    jacente false h t = true := by
  simp [jacente, jacente2, hc, hp, hn, ate, ht]

/-- Reading "caso esteja pendente" as "enquanto", the end of the procedures ends the extension. -/
theorem cessacao_termina_jacencia (h : Heranca) (c t : Date) (hc : h.cessacao = some c) (h1 : c ≤ t)
    (h3 : ¬ t ≤ addYears h.morte 3) : jacente2 true h t = false := by
  simp [jacente2, hc, ate, h1, h3]

/-! ## Art. 2049.º: notice to the heirs -/

inductive Requerente
  | ministerioPublico | interessado | outro
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 2049 n.º 1 (vigor 1900-01-01). The court may order the notice: known person, fifteen days from the calling gone without acceptance or repudiation, request by the Public Prosecutor or an interested party. -/
def podeNotificar (C : Cal) (conhecido : Bool) (chamamento : Date) (decisao : Option Date)
    (r : Requerente) (t : Date) : Bool :=
  conhecido && !ate decisao t && decide (ccEnd C chamamento.toDays 15 < t.toDays) && decide (r ≠ .outro)

/-- Reaction of the notified person inside the period fixed by the court; later reactions count as `nada`. -/
inductive Resposta
  | aceita
  | repudia (documentoLegal : Bool)
  | nada
  deriving DecidableEq, Repr

inductive Efeito
  | aceite | repudiada
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 2049 n.º 2 (vigor 1900-01-01). Without a legal document of repudiation in time, the estate is taken as accepted. -/
def efeitoNotificacao : Resposta → Efeito
  | .repudia true => .repudiada
  | _ => .aceite

/-- Source: DL 47344/1966 [anexo] art. 2049 n.º 3 (vigor 1900-01-01). Notices go down the list of those who come before the State; the result is the position of the one who takes, or `none` when only the State is left. -/
def percorrer : List Resposta → Option Nat
  | [] => none
  | r :: rs => match efeitoNotificacao r with
    | .aceite => some 0
    | .repudiada => (percorrer rs).map (· + 1)

/-- The State is reached only if every person before it repudiated by legal document: silence never
sends the estate to the State. -/
theorem estado_so_com_repudio_de_todos (l : List Resposta) :
    percorrer l = none ↔ ∀ r ∈ l, r = .repudia true := by
  induction l with
  | nil => simp [percorrer]
  | cons r rs ih =>
    cases r with
    | aceita => simp [percorrer, efeitoNotificacao]
    | nada => simp [percorrer, efeitoNotificacao]
    | repudia d => cases d <;> simp [percorrer, efeitoNotificacao, ih]

/-! ## Art. 2059.º: lapse of the right to accept -/

/-- How the person was called; each date is that of the person's *knowledge* of the fact. -/
inductive Chamamento
  | simples (chamado : Date)
  | condicaoSuspensiva (verificacao : Date)
  /-- death of the fiduciary, or extinction of the legal person that was the fiduciary -/
  | fideicomisso (morteOuExtincao : Date)

/-- Source: DL 47344/1966 [anexo] art. 2059 n.ºs 1, 2 (vigor 1900-01-01). Date from which the ten years run. -/
def inicio2059 : Chamamento → Date
  | .simples d => d
  | .condicaoSuspensiva d => d
  | .fideicomisso d => d

/-- Source: DL 47344/1966 [anexo] art. 2059 n.ºs 1, 2 (vigor 1900-01-01). The right to accept has lapsed at `t`, ten years after that knowledge. -/
def caducouAceitacao (C : Cal) (emJuizo : Bool) (c : Chamamento) (t : Date) : Bool :=
  decide (fimPrazo C emJuizo (inicio2059 c) 120 < t.toDays)

/-! ## Art. 2067.º: creditors of the person who repudiates -/

/-- Source: DL 47344/1966 [anexo] art. 2067 n.ºs 1, 2 (vigor 1900-01-01). The creditor may accept in the debtor's name: subrogation essential to the claim (art. 606.º n.º 2) and six months from knowledge of the repudiation. -/
def credorPodeAceitar (C : Cal) (emJuizo credorDoRepudiante essencial : Bool) (conhecimento aceitacao : Date) : Bool :=
  credorDoRepudiante && essencial && decide (aceitacao.toDays ≤ fimPrazo C emJuizo conhecimento 6)

structure Destino where
  credores : Cents
  repudiante : Cents
  herdeirosImediatos : Cents

/-- Source: DL 47344/1966 [anexo] art. 2067 n.º 3 (vigor 1900-01-01). Share repudiated (`q`) and debts (`d`): the creditors are paid and the rest goes to the next heirs, not to the one who repudiated. -/
def destinoDoQuinhao (q d : Cents) : Destino := ⟨min q d, 0, q - min q d⟩

/-- The next heirs receive something exactly when the share exceeds the debts; nothing is lost. -/
theorem herdeiros_imediatos_recebem_iff (q d : Cents) :
    (0 < (destinoDoQuinhao q d).herdeirosImediatos ↔ d < q) ∧
    (destinoDoQuinhao q d).credores + (destinoDoQuinhao q d).herdeirosImediatos = q := by
  simp only [destinoDoQuinhao, Cents] at *; omega

/-! ## Art. 2070.º: preferences -/

/-- Charges of the estate in the order of art. 2068.º. -/
structure Encargos where
  funeralESufragios : Cents
  testamentariaAdministracaoLiquidacao : Cents
  dividasDoFalecido : Cents
  legados : Cents

/-- Pays claims in order until the assets are gone. -/
def cascata (a : Cents) : List Cents → List Cents
  | [] => []
  | d :: ds => min a d :: cascata (a - min a d) ds

/-- Source: DL 47344/1966 [anexo] art. 2070 n.ºs 1, 2 (vigor 1900-01-01). While the preferences last, the estate pays its charges in the order of art. 2068.º, legacies last, and then the heir's personal creditors. -/
def pagamentos (activo : Cents) (e : Encargos) (credoresPessoais : Cents) : List Cents :=
  cascata activo [e.funeralESufragios, e.testamentariaAdministracaoLiquidacao, e.dividasDoFalecido,
    e.legados, credoresPessoais]

/-- Source: DL 47344/1966 [anexo] art. 2070 n.º 3 (vigor 1900-01-01). The preferences last five years from the opening of the succession, or from the debt if later; `constituicaoDivida` is the date of the debt, if known. -/
def preferenciaAte (aberturaSucessao : Date) (constituicaoDivida : Option Date) : Date :=
  match constituicaoDivida with
  | some d => if aberturaSucessao < d then addYears d 5 else addYears aberturaSucessao 5
  | none => addYears aberturaSucessao 5

/-- Source: DL 47344/1966 [anexo] art. 2070 n.º 3 (vigor 1900-01-01). The preference holds at `t`; partition and a real security acquired by the passed-over creditor are irrelevant. -/
def preferenciaSubsiste (aberturaSucessao : Date) (constituicaoDivida : Option Date)
    (_partilhada _garantiaRealDoPreterido : Bool) (t : Date) : Bool :=
  decide (t ≤ preferenciaAte aberturaSucessao constituicaoDivida)

/-- The heir's personal creditors receive something only if every charge was covered in full. -/
theorem credor_pessoal_so_com_encargos_pagos (A f a d l p : Cents) (ha : 0 ≤ a) (hd : 0 ≤ d)
    (hl : 0 ≤ l) (h : 0 < (pagamentos A ⟨f, a, d, l⟩ p).getLast!) : f + a + d + l < A := by
  simp only [pagamentos, cascata, List.getLast!, List.getLast, Cents] at *
  omega

/-! ## Art. 2080.º: *cabeça-de-casal* -/

inductive Ligacao
  /-- surviving spouse: judicially separated as to persons and property? share in the couple's property? -/
  | conjuge (separadoJudicialmente meacao : Bool)
  /-- relative, with the degree of kinship -/
  | parente (grau : Nat)
  | outra
  deriving DecidableEq, Repr

structure Candidato where
  ligacao : Ligacao
  herdeiroLegal : Bool
  herdeiroTestamentario : Bool
  testamenteiro : Bool
  /-- lived with the deceased, without break until the death, since this date -/
  viviaDesde : Option Date
  nascimento : Date

/-- Source: DL 47344/1966 [anexo] art. 2080 n.º 1 a), b), c), d) (vigor 1978-04-01). Line in which a person is called, 0 to 3; `afastaTestamenteiro`: the testator excluded the executor. -/
def linha (afastaTestamenteiro : Bool) (c : Candidato) : Option Nat :=
  let a := match c.ligacao with
    | .conjuge sep meacao => !sep && (c.herdeiroLegal || c.herdeiroTestamentario || meacao)
    | _ => false
  let p := match c.ligacao with | .parente _ => true | _ => false
  if a then some 0
  else if c.testamenteiro && !afastaTestamenteiro then some 1
  else if p && c.herdeiroLegal then some 2
  else if c.herdeiroTestamentario then some 3
  else none

/-- Source: DL 47344/1966 [anexo] art. 2080 n.º 3 (vigor 1978-04-01). Lived with the deceased for at least one year at the date of the death. -/
def viviaHaUmAno (morte : Date) (c : Candidato) : Bool :=
  match c.viviaDesde with
  | some d => decide (addYears d 1 ≤ morte)
  | none => false

def grau (c : Candidato) : Nat := match c.ligacao with | .parente g => g | _ => 0

/-- Source: DL 47344/1966 [anexo] art. 2080 n.ºs 3, 4 (vigor 1978-04-01). Between equals, the one who lived with the deceased for a year; then the elder. -/
def prefereEntreIguais (morte : Date) (a b : Candidato) : Bool :=
  if viviaHaUmAno morte a = viviaHaUmAno morte b then decide (a.nascimento < b.nascimento)
  else viviaHaUmAno morte a

/-- Source: DL 47344/1966 [anexo] art. 2080 n.ºs 1, 2, 3, 4 (vigor 1978-04-01). `a` comes before `b`: line, then (relatives) nearer degree, then n.ºs 3 and 4. -/
def prefere (afasta : Bool) (morte : Date) (a b : Candidato) : Bool :=
  match linha afasta a, linha afasta b with
  | some i, some j =>
    if i ≠ j then decide (i < j)
    else if i = 2 then
      if grau a ≠ grau b then decide (grau a < grau b) else prefereEntreIguais morte a b
    else if i = 3 then prefereEntreIguais morte a b
    else false
  | some _, none => true
  | none, _ => false

/-- Between two heirs called in lines c) or d), the rule always designates one of them unless they
were born on the same day. -/
theorem herdeiros_sempre_ordenados (af : Bool) (m : Date) (a b : Candidato) (i j : Nat)
    (ha : linha af a = some i) (hb : linha af b = some j) (hi : 2 ≤ i) (hij : i ≤ 3) (hj : j ≤ 3)
    (hn : a.nascimento.key ≠ b.nascimento.key) :
    prefere af m a b = true ∨ prefere af m b a = true := by
  have key : prefereEntreIguais m a b = true ∨ prefereEntreIguais m b a = true := by
    unfold prefereEntreIguais
    cases viviaHaUmAno m a <;> cases viviaHaUmAno m b <;> simp
    all_goals
      show a.nascimento.key < b.nascimento.key ∨ b.nascimento.key < a.nascimento.key
      omega
  simp only [prefere, ha, hb]
  by_cases e : i = j
  · subst e
    have : i = 2 ∨ i = 3 := by omega
    rcases this with rfl | rfl
    · by_cases g : grau a = grau b
      · simpa [g] using key
      · have g' : ¬ grau b = grau a := fun h => g h.symm
        simp [g, g']; omega
    · simpa using key
  · have e' : ¬ j = i := fun h => e h.symm
    simp [e, e']; omega

/-- The order is never contradictory: two persons cannot each come before the other. -/
theorem prefere_assimetrica (af : Bool) (m : Date) (a b : Candidato)
    (h : prefere af m a b = true) : prefere af m b a = false := by
  have key : prefereEntreIguais m a b = true → prefereEntreIguais m b a = false := by
    unfold prefereEntreIguais
    cases viviaHaUmAno m a <;> cases viviaHaUmAno m b <;> simp
    all_goals
      show a.nascimento.key < b.nascimento.key → ¬ b.nascimento.key < a.nascimento.key
      omega
  unfold prefere at h ⊢
  generalize linha af a = x at h ⊢
  generalize linha af b = y at h ⊢
  match x, y, h with
  | none, none, _ => rfl
  | none, some _, h => simp at h
  | some _, none, _ => rfl
  | some i, some j, h =>
    by_cases e : i = j
    · subst e
      by_cases h2 : i = 2
      · subst h2
        by_cases g : grau a = grau b
        · simp [g] at h ⊢; exact key h
        · have g' : ¬ grau b = grau a := fun h => g h.symm
          simp [g, g'] at h ⊢; omega
      · by_cases h3 : i = 3
        · subst h3; simp at h ⊢; exact key h
        · simp [h2, h3] at h
    · have e' : ¬ j = i := fun h => e h.symm
      simp [e, e'] at h ⊢; omega

/-! ## Art. 2101.º: right to demand partition -/

/-- A convention to keep the estate undivided from `inicio` to `fim`; a renewal is another one. -/
structure Convencao where
  inicio : Date
  fim : Date

/-- Source: DL 47344/1966 [anexo] art. 2101 n.º 2 (vigor 1900-01-01). The period of each convention may not exceed five years. -/
def convencaoLicita (c : Convencao) : Bool := decide (c.fim ≤ addYears c.inicio 5)

/-- Source: DL 47344/1966 [anexo] art. 2101 n.º 2 (vigor 1900-01-01). A convention blocks partition at `t`; one over five years binds for five (`reduz`) or not at all. -/
def obsta (reduz : Bool) (c : Convencao) (t : Date) : Bool :=
  decide (c.inicio ≤ t) && decide (t ≤ c.fim) &&
    (convencaoLicita c || (reduz && decide (t ≤ addYears c.inicio 5)))

inductive Titular
  | coHerdeiro | conjugeMeeiro | outro
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 2101 n.ºs 1, 2 (vigor 1900-01-01). Partition may be demanded at any time unless a convention in force blocks it; a waiver of the right has no effect. -/
def podeExigirPartilha (reduz : Bool) (q : Titular) (_renunciou : Bool) (cs : List Convencao) (t : Date) : Bool :=
  decide (q ≠ .outro) && !cs.any (obsta reduz · t)

/-- Successive five-year conventions from 1 January of year `y`. -/
def renovacoes (y n : Nat) : List Convencao :=
  (List.range n).map fun i => ⟨⟨y + 5 * i, 1, 1⟩, ⟨y + 5 * (i + 1), 1, 1⟩⟩

/-- The limit is per convention, not in total: with renewals, each lawful, partition can be blocked at
any date of the following `5·n` years, for every `n`. -/
theorem renovacoes_sem_limite_global (y n k m d : Nat) (hk : k < 5 * n) (hm : 1 ≤ m ∧ m ≤ 12)
    (hd : 1 ≤ d ∧ d ≤ 31) (r w : Bool) (q : Titular) :
    (∀ c ∈ renovacoes y n, convencaoLicita c = true) ∧
    podeExigirPartilha r q w (renovacoes y n) ⟨y + k, m, d⟩ = false := by
  have lic : ∀ i, convencaoLicita ⟨⟨y + 5 * i, 1, 1⟩, ⟨y + 5 * (i + 1), 1, 1⟩⟩ = true := by
    intro i
    have : addYears ⟨y + 5 * i, 1, 1⟩ 5 = ⟨y + 5 * (i + 1), 1, 1⟩ := by
      have h1 : ((y + 5 * i) * 12 + (1 - 1) + 12 * 5) / 12 = y + 5 * (i + 1) := by omega
      have h2 : ((y + 5 * i) * 12 + (1 - 1) + 12 * 5) % 12 + 1 = 1 := by omega
      simp only [addYears, addMonths, Law.Civil.GeralObrigacoes.monthIndex, h1, h2]
      simp [daysInMonth]
    simp only [convencaoLicita, this]
    exact decide_eq_true (Nat.le_refl _)
  constructor
  · intro c hc
    simp only [renovacoes, List.mem_map] at hc
    obtain ⟨i, _, rfl⟩ := hc
    exact lic i
  · have hb : (renovacoes y n).any (obsta r · ⟨y + k, m, d⟩) = true := by
      rw [List.any_eq_true]
      refine ⟨⟨⟨y + 5 * (k / 5), 1, 1⟩, ⟨y + 5 * (k / 5 + 1), 1, 1⟩⟩, ?_, ?_⟩
      · simp only [renovacoes, List.mem_map, List.mem_range]
        exact ⟨k / 5, by omega, rfl⟩
      · simp only [obsta, lic, Bool.true_or, Bool.and_true, Bool.and_eq_true, decide_eq_true_eq]
        constructor
        · show (_ : Nat) ≤ _
          simp only [key]; omega
        · show (_ : Nat) ≤ _
          simp only [key]; omega
    simp [podeExigirPartilha, hb]

/-! ## Art. 2103.º-A: home of the family -/

/-- Source: DL 47344/1966 [anexo] art. 2103-A n.º 1 (vigor 1978-04-01). Right to be allotted, at the partition, the right of habitation of the home and the use of its contents. -/
def direitoCasaERecheio (conjugeSobrevivo noMomentoDaPartilha : Bool) : Bool :=
  conjugeSobrevivo && noMomentoDaPartilha

/-- Source: DL 47344/1966 [anexo] art. 2103-A n.º 1 (vigor 1978-04-01). Balance owed to the co-heirs: value received over the spouse's share of the estate plus half of the common property, if any. -/
def tornas (valorRecebido parteSucessoria : Cents) (meacao : Option Cents) : Cents :=
  max 0 (valorRecebido - (parteSucessoria + meacao.getD 0))

/-- Grounds that excuse absence, in art. 1072.º n.º 2 (vigor 2015-01-18). -/
structure Ausencia where
  forcaMaiorOuDoenca : Bool
  /-- military or professional duties of the spouse or of the person living with them -/
  deveresMilitaresOuProfissionais : Bool
  /-- use kept by someone entitled to it who had lived there for more than one year -/
  usoMantido : Bool
  /-- degree of incapacity (per cent) of the disabled person receiving continued support, if any -/
  apoioIncapacidade : Option Nat

/-- Target of the words "nos casos previstos no n.º 2 do artigo 1093.º". -/
inductive Remissao
  /-- through DL 321-B/1990 art. 4.º and Lei 6/2006 art. 60.º n.º 2, to art. 1072.º n.º 2 -/
  | lugarEquivalente
  /-- the present art. 1093.º n.º 2, which has no case of absence -/
  | literal
  deriving DecidableEq, Repr

/-- Cases of art. 1072.º n.º 2 a) to d) for an absence that began on `saida`, seen at `t`. -/
def ausenciaJustificada (r : Remissao) (a : Ausencia) (saida t : Date) : Bool :=
  match r with
  | .literal => false
  | .lugarEquivalente =>
    a.forcaMaiorOuDoenca || (a.deveresMilitaresOuProfissionais && decide (t ≤ addYears saida 2)) ||
      a.usoMantido || (match a.apoioIncapacidade with | some g => decide (60 ≤ g) | none => false)

/-- Source: DL 47344/1966 [anexo] art. 2103-A n.º 2 (vigor 1978-04-01). Both rights lapse when the spouse has not lived in the house for more than one year, outside the excused cases. -/
def direitosCaducam (r : Remissao) (a : Ausencia) (saida t : Date) : Bool :=
  decide (addYears saida 1 < t) && !ausenciaJustificada r a saida t

/-- Source: DL 47344/1966 [anexo] art. 2103-A n.º 3 (vigor 1978-04-01). The court may require security only at the owners' request and if it finds it justified. -/
def podeImporCaucao (pedidoDosProprietarios justificado : Bool) : Bool := pedidoDosProprietarios && justificado

/-- The two readings of the reference differ exactly for an excused absence of more than one year. -/
theorem remissao_1093_leituras (a : Ausencia) (s t : Date) :
    direitosCaducam .literal a s t ≠ direitosCaducam .lugarEquivalente a s t ↔
      addYears s 1 < t ∧ ausenciaJustificada .lugarEquivalente a s t = true := by
  have : ausenciaJustificada .literal a s t = false := rfl
  simp only [direitosCaducam, this]
  by_cases h : addYears s 1 < t <;>
    cases ausenciaJustificada .lugarEquivalente a s t <;> simp [h]

/-! ## Art. 2130.º: pre-emption of the co-heirs -/

inductive Alienacao
  | venda | dacaoEmCumprimento | outra
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 2130 n.º 1 (vigor 1900-01-01). The co-heirs have pre-emption when a share of the estate is sold, or given in payment, to strangers. -/
def temPreferencia (x : Alienacao) (aEstranhos : Bool) : Bool := decide (x ≠ .outra) && aEstranhos

/-- How the co-heir learned of the sale. -/
inductive Conhecimento
  /-- notice for pre-emption received -/
  | comunicacao (recebida : Date)
  /-- no notice: knowledge of the essential elements of the sale (art. 1410.º n.º 1) -/
  | semComunicacao (elementosEssenciais : Date)

/-- Source: DL 47344/1966 [anexo] art. 2130 n.ºs 1, 2 (vigor 1900-01-01). Last day to exercise the right: two months from the notice; without notice, the six months of co-owners (art. 1410.º n.º 1), by action. -/
def prazoPreferencia (C : Cal) : Conhecimento → Nat
  | .comunicacao d => fimPrazo C false d 2
  | .semComunicacao d => fimPrazo C true d 6

/-- Source: DL 47344/1966 [anexo] art. 2130 n.ºs 1, 2 (vigor 1900-01-01). Pre-emption validly exercised on `t`; without notice the price must also be deposited within 15 days of the action (art. 1410.º n.º 1). -/
def preferenciaExercida (C : Cal) (x : Alienacao) (aEstranhos : Bool) (k : Conhecimento) (t : Date)
    (depositoPreco : Option Date) : Bool :=
  temPreferencia x aEstranhos && decide (t.toDays ≤ prazoPreferencia C k) &&
    (match k with
      | .comunicacao _ => true
      | .semComunicacao _ => match depositoPreco with
        | some p => decide (p.toDays ≤ Law.Prazos.ccEndJuizo C t.toDays 15)
        | none => false)

/-! ## Art. 2178.º: reduction of excessive gifts -/

/-- Source: DL 47344/1966 [anexo] art. 2178 (vigor 1900-01-01). The action for reduction is in time within two years of the acceptance of the estate by the forced heir. -/
def reducaoATempo (C : Cal) (aceitacaoPeloLegitimario accao : Date) : Bool :=
  decide (accao.toDays ≤ fimPrazo C true aceitacaoPeloLegitimario 24)

/-- With art. 2059.º: if the heir accepts within ten years of knowing of the call, the two years end at
most twelve years after that knowledge, and this bound is reached. -/
theorem reducao_ate_doze_anos (conhecimento aceitacao : Date) (h2 : WF aceitacao)
    (h : aceitacao ≤ addMonths conhecimento 120) :
    addMonths aceitacao 24 ≤ addMonths conhecimento 144 ∧
    addMonths (addMonths ⟨2020, 3, 10⟩ 120) 24 = addMonths ⟨2020, 3, 10⟩ 144 :=
  ⟨le_trans' (addMonths_mono h2 (wf_addMonths _ _) h 24) (addMonths_chain_le conhecimento 120 24),
    by decide⟩

/-! ## Art. 2196.º: gift to the accomplice in adultery -/

structure Disposicao where
  /-- beneficiary is the person with whom the married testator committed adultery -/
  cumpliceDoAdulterio : Bool
  soAlimentos : Bool
  /-- at the opening of the succession the marriage was already dissolved -/
  casamentoDissolvido : Bool
  separadosJudicialmente : Bool
  separadosDeFactoDesde : Option Date

/-- Source: DL 47344/1966 [anexo] art. 2196 n.º 2 a) (vigor 1978-04-01). Separated de facto for more than six years at the opening of the succession. -/
def separadosMaisDeSeisAnos (desde : Option Date) (aberturaSucessao : Date) : Bool :=
  match desde with
  | some d => decide (addYears d 6 < aberturaSucessao)
  | none => false

/-- Source: DL 47344/1966 [anexo] art. 2196 n.ºs 1, 2 a), 2 b) (vigor 1978-04-01). The disposition is void, unless the marriage had ended or the spouses were separated, or it only secures maintenance. -/
def disposicaoNula (x : Disposicao) (aberturaSucessao : Date) : Bool :=
  x.cumpliceDoAdulterio &&
    !(x.casamentoDissolvido || x.separadosJudicialmente ||
        separadosMaisDeSeisAnos x.separadosDeFactoDesde aberturaSucessao) &&
    !x.soAlimentos

/-- Separation de facto of one year is a ground for divorce (art. 1781.º a)), and divorce would save the
gift; a separation of up to six years without divorce does not. -/
theorem separacao_de_facto_ate_seis_anos_nao_salva (x : Disposicao) (s a : Date)
    (hc : x.cumpliceDoAdulterio = true) (hal : x.soAlimentos = false)
    (hj : x.separadosJudicialmente = false) (hs : x.separadosDeFactoDesde = some s)
    (h6 : ¬ addYears s 6 < a) :
    disposicaoNula x a = !x.casamentoDissolvido := by
  simp [disposicaoNula, separadosMaisDeSeisAnos, hc, hal, hj, hs, h6]

/-! ## Art. 2209.º: closed will -/

inductive Guarda
  | testador | terceiro | reparticaoNotarial
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 2209 n.º 1 (vigor 1900-01-01). The testator may keep the closed will, entrust it to a third party or deposit it in any notary's office. -/
def guardaLicita (_g : Guarda) : Bool := true

structure Consequencia where
  respondePelosDanos : Bool
  /-- special penalty of art. 2034.º d) -/
  indignidade : Bool
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 2209 n.º 2 (vigor 1900-01-01). Last day to present the will to the notary of the area where it is: three days from knowledge of the death. -/
def prazoApresentacao (C : Cal) (conhecimentoDaMorte : Date) : Nat := ccEnd C conhecimentoDaMorte.toDays 3

/-- Source: DL 47344/1966 [anexo] art. 2209 n.º 2 (vigor 1900-01-01). The holder who fails to present it in time to that notary answers for the damage caused; `ocultouComDolo` adds the indignity of art. 2034.º d). -/
def consequenciaNaoApresentacao (C : Cal) (conhecimentoDaMorte : Date) (apresentacao : Option Date)
    (notarioDaArea causouDanos ocultouComDolo : Bool) : Consequencia :=
  let cumpriu := match apresentacao with
    | some d => notarioDaArea && decide (d.toDays ≤ prazoApresentacao C conhecimentoDaMorte)
    | none => false
  ⟨!cumpriu && causouDanos, ocultouComDolo⟩

/-! ## Art. 2248.º: resolution for breach of a charge -/

/-- Source: DL 47344/1966 [anexo] art. 2248 n.º 1 (vigor 1900-01-01). Any interested party may ask for resolution if the charge is not performed and the testator so ordered, or the will shows that the disposition would not have been kept without it. -/
def haFundamentoResolucao (interessado incumprimento determinadoPeloTestador resultaDoTestamento : Bool) : Bool :=
  interessado && incumprimento && (determinadoPeloTestador || resultaDoTestamento)

/-- Source: DL 47344/1966 [anexo] art. 2248 n.º 2 (vigor 1900-01-01). After resolution the beneficiary of it must perform the charge on the same terms, unless the will or the nature of the disposition says otherwise. -/
def encargoPassaAoBeneficiario (resolvida outraCoisaResulta : Bool) : Bool := resolvida && !outraCoisaResulta

/-- Source: DL 47344/1966 [anexo] art. 2248 n.º 3 (vigor 1900-01-01). Last day to ask for resolution: five years from default and in any case twenty from the opening of the succession. -/
def prazoResolucao (C : Cal) (mora aberturaSucessao : Date) : Nat :=
  min (fimPrazo C true mora 60) (fimPrazo C true aberturaSucessao 240)

/-- If default starts after the twenty years, no day is left on which resolution can be asked for, although
performance can still be demanded (art. 2247.º). -/
theorem encargo_vencido_apos_vinte_anos (C : Cal) (m a : Date)
    (h : fimPrazo C true a 240 < m.toDays) :
    ¬ ∃ t : Nat, m.toDays ≤ t ∧ t ≤ prazoResolucao C m a := by
  rintro ⟨t, h1, h2⟩
  unfold prazoResolucao at h2; omega

/-! ## Art. 2258.º: legacy of usufruct -/

inductive Beneficiario
  | pessoaSingular | pessoaColectiva
  deriving DecidableEq, Repr

/-- Length of a usufruct. -/
inductive Duracao
  | vitalicio
  /-- at most the life of the holder (art. 1443.º) -/
  | mesesOuVida (k : Nat)
  | meses (k : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 2258 (vigor 1900-01-01). For life if the will says nothing; thirty years for a legal person. An indicated term holds within the limits of art. 1443.º. -/
def duracaoUsufruto (b : Beneficiario) (indicacao : Option Nat) : Duracao :=
  match b, indicacao with
  | .pessoaSingular, none => .vitalicio
  | .pessoaSingular, some k => .mesesOuVida k
  | .pessoaColectiva, none => .meses 360
  | .pessoaColectiva, some k => .meses (min k 360)

/-! ## Art. 2270.º: delivery of a legacy -/

inductive ObjectoLegado
  /-- specific thing, or generic thing that exists in the estate -/
  | coisaDaHeranca
  | dinheiro
  /-- generic thing that does not exist in the estate -/
  | genericaInexistente
  deriving DecidableEq, Repr

inductive Lugar
  /-- where the thing was when the testator died -/
  | ondeEstavaNaMorte
  /-- where the succession opened -/
  | aberturaDaSucessao
  /-- fixed by the testator -/
  | declarado
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 2270 (vigor 1900-01-01). Place of delivery: the testator's declaration, else by the object. -/
def lugarEntrega (o : ObjectoLegado) (declarouLugar : Bool) : Lugar :=
  if declarouLugar then .declarado
  else match o with
    | .coisaDaHeranca => .ondeEstavaNaMorte
    | .dinheiro => .aberturaDaSucessao
    | .genericaInexistente => .aberturaDaSucessao

/-- Source: DL 47344/1966 [anexo] art. 2270 (vigor 1900-01-01). Last day for delivery: the testator's date, else one year from the death; `none` when performance in the year became impossible by a fact not attributable to the person charged. -/
def prazoEntrega (C : Cal) (ressalvaNoGenero : Bool) (o : ObjectoLegado) (morte : Date)
    (declarado : Option Date) (impossivelSemCulpa : Bool) : Option Nat :=
  match declarado with
  | some d => some d.toDays
  | none =>
    if impossivelSemCulpa && (decide (o = .coisaDaHeranca) || ressalvaNoGenero) then none
    else some (fimPrazo C false morte 12)

end Law.Acts.DL_47344_1966.P006
