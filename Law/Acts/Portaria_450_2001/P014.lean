import Law.Common

/-!
# Portaria 450/2001 (Regulamento do sistema de incentivos associado ao PITER), batch 014

## Articles formalized
Anexo arts. 38 (capital de risco discount: up to 40 %, at most 500 000 € per operation), 40 (procedure and deadlines
for projects of art. 17 a) and b)), 44 (documents: 3 business days after an Internet submission; documents that may
join the dossier only up to the contract), 45 (15 business days for clarifications, silence = withdrawal, suspension
of the art. 46 n.º 1 period), 46 (decision procedure for projects of art. 17 c) and d): 60 / 30 / 15 / 6 / 6
business days), 47 (contract within 20 business days, one extension of 20, caducidade), 55 c) and d) (de minimis
ceiling of 100 000 € over three years; equivalente de subvenção bruta), 56 (transitional access of PITER candidates
and of anchor projects).

## Modelling choices and readings
* All periods in this batch are in "dias úteis". Days are business-day indices (`Nat`): day `n + k` is k business
  days after day `n`. The calendar of holidays is not modelled. "No prazo de n dias a contar de s" is `d ≤ s + n`.
* Money in cents (`Int`, = `Law.Cents`), rates in milli-percent (`Law.Rate`). Art. 38 "até 40 %" is kept exact in
  units of 10⁻⁵ cent (`Law.scaled`) and compared to the cap scaled by `100000`.
* Art. 38 n.º 1 / art. 39 n.º 1: access to the discount needs a project of art. 17 d), approved, and a favourable
  decision of a legal market operator (art. 39 n.º 1, read in the DB and defined locally).
* Art. 40 n.º 3 "Atento o n.º 2": the 30-day analysis is counted from the day the DRE has the validation and the
  pareceres (an input `inicioAnalise`). Art. 40 n.ºs 5 and 6 carry no deadline.
* Art. 45 n.º 2: each request for clarifications suspends the art. 46 n.º 1 period for the days from the request to
  the answer; an answer is on time only within 15 business days (n.º 1), otherwise the application is withdrawn.
* Art. 47 n.º 3 counts from "a notificação a que se refere o n.º 6 do artigo anterior" (art. 46 n.º 6, the sending of
  the draft contract). That day exists only for projects of art. 17 c) and d) (art. 46 is in Secção II, "Projectos das
  alíneas c) e d)"; art. 41 n.º 1). `inicioArt47` returns `none` for a) and b). n.º 4 "prorrogado por igual período"
  is read as one extension of 20 days, granted on "motivos atendíveis" (a `Bool` input).
* Art. 55 c): the three-year window is "same calendar day three years earlier" up to the grant date, inclusive.
  The prior de minimis grants to the same firm are a list of (date, amount). The ceiling is read as inclusive
  ("não pode ultrapassar").
* Art. 55 d): the discounted interest and charges follow a Commission methodology outside the text; they are an input.
* Art. 56: the publication date 2001-05-05 is from the DB header; the entry into force is not in the DB, so its
  business-day index is a parameter. Judgment conditions (pressupostos mantidos, "fundamentais", "não afecte os
  limites") are `Bool` inputs. "Tenham tido início depois de 1 de Julho de 1999" is strict.

## Findings
* `art47_sem_caducidade_ab`: depends on the reading. Art. 47 n.º 3 makes the decision lapse when the
  contract is not signed «no prazo de 20 dias úteis contados da data da notificação a que se refere
  o n.º 6 do artigo anterior». Art. 46 applies only to projects of art. 17 c) and d); for projects
  of a) and b) the draft contract is sent under art. 40 n.º 8, which art. 47 n.º 1 cites but n.º 3
  does not.
  - literal: projects of a) and b) (with the joint projects of n.º 2) have no deadline to sign and
    their decision never lapses;
  - the 20 days run from the sending of the draft in both cases, because n.º 3 speaks of the
    contract of n.º 1, for every project, and art. 40 n.º 8 has the same words as art. 46 n.º 6. No
    defect.
  The incentive scheme is of 2000-2006.

## Notes (not findings)
* Art. 47 n.º 3 calls art. 46 n.º 6 a "notificação"; the notification is n.º 5, n.º 6 is the sending of the draft.
  Both trigger the same chain; the day of n.º 6 is used.
* Art. 46 n.º 2 counts the 30 days for pareceres from receipt of the elements, independently of the 60 days of n.º 1:
  `parecer_pode_exceder_proposta` shows the parecer may be due after the single proposal.
* Art. 45 sets no limit on the number of clarification requests, each of which suspends the 60 days
  (`prazo46_limites`); the deadline grows by at most 15 days per request.
* Arts. 40 vs 46: the bounded steps up to the decision proposal take at most 75 business days for a/b projects against
  60 for c/d (`art40_mais_longo_que_art46`); a/b steps n.ºs 5-6 have no deadline at all.
* Art. 47 n.º 1 has the contract signed by the "organismo coordenador", which art. 41 defines only for c)/d)
  projects; n.º 2 gives the IFT for b) projects; for a) projects the counterparty is the one art. 40 n.º 8 names.
* Art. 56 n.º 2 counts its 60 days from publication, n.º 4 from entry into force.

## Left out
Art. 39 n.º 2 (discount fund); art. 40 n.º 1 (competent office), n.ºs 5-6 (no deadline); art. 44 n.º 2 (list of
documents, kept only as the two items n.º 3 names); art. 55 a), b), e), f), g) (definitions without a computable
rule, or by reference to an annex or EU regulation).
-/

namespace Law.Acts.Portaria_450_2001.P014

open Law

/-- `d` is on time for a period of `n` business days counted from `s`. -/
def onTime (s n d : Nat) : Bool := d ≤ s + n

/-- The four project types of art. 17. -/
inductive Alinea where
  | a | b | c | d
  deriving DecidableEq, Repr

/-! ## Art. 38 / 39 — capital de risco -/

/-- Source: Portaria 450/2001 [anexo] art. 39 n.º 1 (vigor 1900-01-01). The promoter of an art. 17 d) project must
present a favourable decision of venture-capital intervention by a legal market operator. -/
def condicaoArt39 (decisaoFavoravelOperador : Bool) : Bool := decisaoFavoravelOperador

/-- Source: Portaria 450/2001 [anexo] art. 38 n.º 1 (vigor 1900-01-01). Access to the venture-capital co-intervention:
project of art. 17 d), approved, under the conditions of art. 39. -/
def acessoCapitalRisco (k : Alinea) (aprovado decisaoFavoravelOperador : Bool) : Bool :=
  k == .d && aprovado && condicaoArt39 decisaoFavoravelOperador

/-- Source: Portaria 450/2001 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Discount rate ceiling: 40 %. -/
def taxaMaxDesconto : Rate := 40000

/-- Source: Portaria 450/2001 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Cap per operation: 500 000 €. -/
def limiteOperacao : Int := 50000000

/-- Source: Portaria 450/2001 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Maximum discount of an operation of value `v`
cents, in units of 10⁻⁵ cent: min(40 % · v, 500 000 €). -/
def descontoMax (v : Int) : Int := min (scaled v taxaMaxDesconto) (limiteOperacao * 100000)

/-- Source: Portaria 450/2001 [anexo] art. 38 n.º 2 (vigor 1900-01-01). A discount `x` (10⁻⁵ cent) is admissible. -/
def descontoAdmissivel (v x : Int) : Bool := 0 ≤ x && x ≤ descontoMax v

/-- The 500 000 € cap binds exactly from operations of 1 250 000 €. -/
theorem desconto_cap_binds (v : Int) :
    descontoMax v = limiteOperacao * 100000 ↔ 125000000 ≤ v := by
  unfold descontoMax scaled taxaMaxDesconto limiteOperacao
  constructor
  · intro h; have := Int.min_le_left (v * 40000) (50000000 * 100000); omega
  · intro h; rw [Int.min_eq_right (by omega)]

/-- Below the threshold the discount is exactly 40 % of the operation. -/
theorem desconto_40pct (v : Int) (h : v ≤ 125000000) :
    descontoMax v = scaled v taxaMaxDesconto := by
  unfold descontoMax scaled taxaMaxDesconto limiteOperacao
  rw [Int.min_eq_left (by omega)]

/-! ## Art. 40 — projects of art. 17 a) and b) -/

/-- Source: Portaria 450/2001 [anexo] art. 40 n.º 1 (vigor 1900-01-01). The application may be delivered: a) after
approval of the pre-application (art. 8 n.º 6); b) after approval of the PITER application (art. 13 n.º 5). -/
def entregaAdmissivel40 (k : Alinea) (preCandAprovada candPiterAprovada : Bool) : Bool :=
  match k with
  | .a => preCandAprovada
  | .b => candPiterAprovada
  | _ => false

/-- Deadlines of art. 40 (business days). -/
structure Prazos40 where
  validacao : Nat
  parecerEspecializado : Nat
  analise : Nat
  remessaIFT : Nat
  parecerIFT : Nat
  notificacao : Nat
  minuta : Nat

/-- Source: Portaria 450/2001 [anexo] art. 40 n.ºs 2, 3, 4, 7, 8 (vigor 1900-01-01). Validation 5, specialised
pareceres 20, analysis 30, sending to IFT 5, IFT parecer 15, notification 6, draft contract 6 business days. -/
def prazos40 : Prazos40 := ⟨5, 20, 30, 5, 15, 6, 6⟩

/-- Dates of the art. 40 procedure (business-day indices). -/
structure Proc40 where
  rececao : Nat
  validacao : Nat
  envioEspecializados : Nat
  parecerEspecializado : Nat
  inicioAnalise : Nat
  fimAnalise : Nat
  remessaIFT : Nat
  parecerIFT : Nat
  rececaoDecisao : Nat
  notificacao : Nat
  minuta : Nat

/-- Source: Portaria 450/2001 [anexo] art. 40 n.ºs 2, 3, 4, 7, 8 (vigor 1900-01-01). Every bounded step of the art. 40
procedure is on time (n.ºs 5 and 6 carry no deadline). `especializados` says whether pareceres are applicable. -/
def proc40EmPrazo (p : Proc40) (especializados : Bool) : Bool :=
  onTime p.rececao prazos40.validacao p.validacao &&
  (!especializados || onTime p.envioEspecializados prazos40.parecerEspecializado p.parecerEspecializado) &&
  onTime p.inicioAnalise prazos40.analise p.fimAnalise &&
  onTime p.fimAnalise prazos40.remessaIFT p.remessaIFT &&
  onTime p.remessaIFT prazos40.parecerIFT p.parecerIFT &&
  onTime p.rececaoDecisao prazos40.notificacao p.notificacao &&
  onTime p.notificacao prazos40.minuta p.minuta

/-! ## Art. 44 — documents -/

/-- Source: Portaria 450/2001 [anexo] art. 44 n.º 1 (vigor 1900-01-01). The architecture project (or memória
descritiva) and its parecer go with the application, or within 3 business days of an Internet submission. -/
def arquitecturaEmPrazo (viaInternet : Bool) (candidatura juncao : Nat) : Bool :=
  if viaInternet then onTime candidatura 3 juncao else juncao ≤ candidatura

/-- Dossier documents for art. 44 n.º 3. -/
inductive Doc44 where
  /-- documents proving the eligibility conditions of art. 20 n.º 2 -/
  | elegibilidade20n2
  /-- n.º 2 a): Serviço Nacional de Bombeiros parecer -/
  | bombeiros
  /-- n.º 2 h): minutes of the general meeting -/
  | actaAG
  /-- any other document of n.º 2 -/
  | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 450/2001 [anexo] art. 44 n.ºs 2 e 3 (vigor 1900-01-01). Latest day a document may enter the
dossier: the eligibility documents of art. 20 n.º 2 and items a) and h) up to the contract; the rest must already be
held at the application. -/
def limiteDossier (doc : Doc44) (candidatura contrato : Nat) : Nat :=
  match doc with
  | .elegibilidade20n2 | .bombeiros | .actaAG => contrato
  | .outro => candidatura

/-! ## Art. 45 / 46 — clarifications and decision for projects of art. 17 c) and d) -/

/-- Source: Portaria 450/2001 [anexo] art. 45 n.º 1 (vigor 1900-01-01). Clarifications must be given within 15 business
days of the request. -/
def prazoEsclarecimentos : Nat := 15

/-- A request for clarifications: day requested and day answered (`none` = no answer). -/
structure Pedido45 where
  pedido : Nat
  resposta : Option Nat

/-- Source: Portaria 450/2001 [anexo] art. 45 n.º 1 (vigor 1900-01-01). Without an answer within 15 business days the
application is deemed withdrawn. -/
def desistencia (p : Pedido45) : Bool :=
  match p.resposta with
  | none => true
  | some r => !onTime p.pedido prazoEsclarecimentos r

/-- Source: Portaria 450/2001 [anexo] art. 45 n.º 2 (vigor 1900-01-01). Days by which a request suspends the
art. 46 n.º 1 period: from request to answer, at most the 15 days of n.º 1. -/
def suspensao (p : Pedido45) : Nat :=
  match p.resposta with
  | none => prazoEsclarecimentos
  | some r => min (r - p.pedido) prazoEsclarecimentos

/-- Source: Portaria 450/2001 [anexo] art. 46 n.º 1 (vigor 1900-01-01). Start of the 60 days: the application date, or
for anchor projects the date of the declaration of the programme as PITER. -/
def inicio46 (ancora : Bool) (candidatura declaracaoPiter : Nat) : Nat :=
  if ancora then declaracaoPiter else candidatura

/-- Source: Portaria 450/2001 [anexo] art. 46 n.º 1 (vigor 1900-01-01) and art. 45 n.º 2. Deadline for the single
decision proposal: 60 business days from the start, plus the days suspended by clarification requests. -/
def prazoProposta (ancora : Bool) (candidatura declaracaoPiter : Nat) (pedidos : List Pedido45) : Nat :=
  inicio46 ancora candidatura declaracaoPiter + 60 + (pedidos.map suspensao).foldr (· + ·) 0

/-- Source: Portaria 450/2001 [anexo] art. 46 n.º 2 (vigor 1900-01-01). Pareceres of the specialised bodies: 30
business days from receipt of the essential elements. -/
def prazoParecer46 (rececaoElementos : Nat) : Nat := rececaoElementos + 30

/-- Source: Portaria 450/2001 [anexo] art. 46 n.ºs 4, 5, 6 (vigor 1900-01-01). Management unit 15 business days from
receipt of the proposal; notification 6 from receipt of the decision; draft contract 6 after that information. -/
def passos46EmPrazo (rececaoProposta propostaUG rececaoDecisao notificacao minuta : Nat) : Bool :=
  onTime rececaoProposta 15 propostaUG && onTime rececaoDecisao 6 notificacao && onTime notificacao 6 minuta

theorem suspensao_le (p : Pedido45) : suspensao p ≤ 15 := by
  unfold suspensao prazoEsclarecimentos; cases p.resposta <;> simp [Nat.min_le_right]

theorem sum_suspensao_le (ps : List Pedido45) :
    (ps.map suspensao).foldr (· + ·) 0 ≤ 15 * ps.length := by
  induction ps with
  | nil => simp
  | cons p ps ih => simp only [List.map, List.foldr, List.length]; have := suspensao_le p; omega

/-- The proposal deadline lies between 60 and 60 + 15·k business days after the start, for k requests; nothing limits
k (art. 45 n.º 1 "pode solicitar", without a number). -/
theorem prazo46_limites (anc : Bool) (c dp : Nat) (ps : List Pedido45) :
    inicio46 anc c dp + 60 ≤ prazoProposta anc c dp ps ∧
    prazoProposta anc c dp ps ≤ inicio46 anc c dp + 60 + 15 * ps.length := by
  unfold prazoProposta
  have := sum_suspensao_le ps
  generalize inicio46 anc c dp = i at *
  generalize (ps.map suspensao).foldr (· + ·) 0 = t at *
  omega

/-- Art. 46 n.º 2 vs n.º 1: elements received after the 30th business day give a parecer due after the proposal. -/
theorem parecer_pode_exceder_proposta (c r : Nat) (h : c + 30 < r) :
    prazoProposta false c 0 [] < prazoParecer46 r := by
  simp only [prazoProposta, inicio46, prazoParecer46, List.map, List.foldr]
  simp; omega

/-- Arts. 40 vs 46: the bounded steps of art. 40 up to the IFT parecer (5 + 20 + 30 + 5 + 15 = 75) exceed the 60 days
of art. 46 n.º 1. -/
theorem art40_mais_longo_que_art46 :
    prazos40.validacao + prazos40.parecerEspecializado + prazos40.analise + prazos40.remessaIFT
      + prazos40.parecerIFT = 60 + 15 := by decide

/-! ## Art. 47 — contract -/

/-- Counterparty of the promoter(s) in the incentive contract. -/
inductive Contraparte where
  | organismoCoordenador | iftSolidario
  deriving DecidableEq, Repr

/-- Source: Portaria 450/2001 [anexo] art. 47 n.ºs 1 e 2 (vigor 1900-01-01). Who signs for the State. -/
def contraparte (k : Alinea) : Contraparte :=
  if k == .b then .iftSolidario else .organismoCoordenador

/-- Source: Portaria 450/2001 [anexo] art. 47 n.º 3 (vigor 1900-01-01). Start of the 20 days: the day of art. 46 n.º 6,
which exists only for projects of art. 17 c) and d). -/
def inicioArt47 (k : Alinea) (dia46n6 : Nat) : Option Nat :=
  match k with
  | .c | .d => some dia46n6
  | _ => none

/-- Source: Portaria 450/2001 [anexo] art. 47 n.ºs 3 e 4 (vigor 1900-01-01). Deadline to sign: 20 business days,
extended once by 20 on "motivos atendíveis" granted by the organismo coordenador. -/
def prazoContrato (inicio : Nat) (prorrogado : Bool) : Nat :=
  inicio + 20 + (if prorrogado then 20 else 0)

/-- Source: Portaria 450/2001 [anexo] art. 47 n.ºs 3 e 4 (vigor 1900-01-01). The decision lapses when the contract is
not signed by the deadline for reasons imputable to the beneficiaries. `assinatura = none`: never signed. -/
def caducaDecisao (k : Alinea) (dia46n6 : Nat) (prorrogado imputavel : Bool) (assinatura : Option Nat) : Bool :=
  match inicioArt47 k dia46n6 with
  | none => false
  | some s =>
    imputavel &&
      match assinatura with
      | none => true
      | some d => prazoContrato s prorrogado < d

/-- Finding that depends on the reading: if art. 47 n.º 3 is read literally, a decision on an
art. 17 a) or b) project never lapses. If the 20 days also run from the sending of the draft of
art. 40 n.º 8, it does. -/
theorem art47_sem_caducidade_ab (k : Alinea) (hk : k = .a ∨ k = .b) (n : Nat) (pr imp : Bool)
    (ass : Option Nat) : caducaDecisao k n pr imp ass = false := by
  rcases hk with rfl | rfl <;> rfl

/-- For c)/d) projects, an unsigned contract for imputable reasons lapses; at most 40 business days of grace. -/
theorem art47_cd_caduca (k : Alinea) (hk : k = .c ∨ k = .d) (n d : Nat) (pr : Bool) (h : n + 40 < d) :
    caducaDecisao k n pr true (some d) = true := by
  rcases hk with rfl | rfl <;> cases pr <;>
    simp only [caducaDecisao, inicioArt47, prazoContrato, Bool.true_and, decide_eq_true_eq] <;> simp <;> omega

/-! ## Art. 55 — de minimis and gross grant equivalent -/

/-- Source: Portaria 450/2001 [anexo] art. 55 c) (vigor 1900-01-01). De minimis ceiling: 100 000 €. -/
def tetoDeMinimis : Int := 10000000

/-- The calendar date three years earlier. -/
def tresAnosAntes (t : Date) : Date := ⟨t.y - 3, t.m, t.d⟩

/-- Source: Portaria 450/2001 [anexo] art. 55 c) (vigor 1900-01-01). De minimis incentives to the same firm counted in
the three-year period ending on `t`. -/
def acumulado (t : Date) (anteriores : List (Date × Int)) : Int :=
  ((anteriores.filter (fun g => decide (tresAnosAntes t ≤ g.1) && decide (g.1 ≤ t))).map Prod.snd).foldr (· + ·) 0

/-- Source: Portaria 450/2001 [anexo] art. 55 c) (vigor 1900-01-01). The new incentive `x` is admissible under the
de minimis regime when, with the same-firm grants of the last three years, it does not exceed 100 000 €. -/
def deMinimisAdmissivel (t : Date) (anteriores : List (Date × Int)) (x : Int) : Bool :=
  decide (acumulado t anteriores + x ≤ tetoDeMinimis)

/-- Admissibility is exactly the headroom left by the three-year accumulation. -/
theorem deMinimis_folga (t : Date) (ant : List (Date × Int)) (x : Int) :
    deMinimisAdmissivel t ant x = true ↔ x ≤ tetoDeMinimis - acumulado t ant := by
  simp [deMinimisAdmissivel]; omega

/-- Source: Portaria 450/2001 [anexo] art. 55 d) (vigor 1900-01-01). Equivalente de subvenção bruta: non-reimbursable
incentive plus the discounted interest and charges (Commission methodology, an input). -/
def equivalenteSubvencaoBruta (naoReembolsavel jurosEncargosActualizados : Int) : Int :=
  naoReembolsavel + jurosEncargosActualizados

/-! ## Art. 56 — transitional provisions -/

/-- Source: Portaria 450/2001 [anexo] art. 56 n.º 2 b) (vigor 1900-01-01). Publication date of the Regulamento
(DR n.º 104/2001, Série I-B, of 2001-05-05). -/
def publicacao : Date := ⟨2001, 5, 5⟩

/-- Source: Portaria 450/2001 [anexo] art. 56 n.º 1 (vigor 1900-01-01). Programmes that applied for PITER under
Despacho Normativo 35/98 without a final decision have access. -/
def acesso56n1 (candidatoDN35_98 decisaoDefinitiva : Bool) : Bool := candidatoDN35_98 && !decisaoDefinitiva

/-- Source: Portaria 450/2001 [anexo] art. 56 n.º 2 (vigor 1900-01-01). PITER approved under DN 35/98 whose approval
lapsed for failure of the execution period: access if the premises remain and the application is filed within 60
business days of publication (`pubBD` = business-day index of 2001-05-05). -/
def acesso56n2 (aprovadoDN35_98 caducouPorPrazoExecucao pressupostosMantidos : Bool) (pubBD candidatura : Nat) :
    Bool :=
  aprovadoDN35_98 && caducouPorPrazoExecucao && pressupostosMantidos && onTime pubBD 60 candidatura

/-- Source: Portaria 450/2001 [anexo] art. 56 n.º 3 (vigor 1900-01-01). These programmes must meet every condition of
the Regulamento except art. 3 n.º 1 e). -/
def condicoes56n3 (outrasCondicoes : Bool) (cond3n1e : Bool) (transitorio : Bool) : Bool :=
  outrasCondicoes && (transitorio || cond3n1e)

/-- Source: Portaria 450/2001 [anexo] art. 56 n.º 4 (vigor 1900-01-01). Private anchor projects of a PITER approved
under DN 35/98, fundamental for its strategy, may be supported under art. 17 d) when, cumulatively: a) all eligibility
conditions except art. 21 n.º 1 d) are met, the application is filed within 60 business days of entry into force
(`vigorBD`) and works began after 1999-07-01; b) the investment does not affect the art. 11 n.º 1 b) limits;
c) the execution period fits in that of the PITER. -/
def acesso56n4 (privadoAprovadoDN35_98 fundamental elegibilidadeSem21n1d naoAfectaLimites11 : Bool)
    (vigorBD candidatura : Nat) (inicioObras : Date)
    (inicioProj fimProj inicioPiter fimPiter : Date) : Bool :=
  privadoAprovadoDN35_98 && fundamental && elegibilidadeSem21n1d && onTime vigorBD 60 candidatura &&
    decide ((⟨1999, 7, 1⟩ : Date) < inicioObras) && naoAfectaLimites11 &&
    decide (inicioPiter ≤ inicioProj) && decide (fimProj ≤ fimPiter)

end Law.Acts.Portaria_450_2001.P014
