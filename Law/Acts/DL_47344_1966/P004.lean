import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting
import Law.Civil.ReaisContratos

/-!
# Código Civil (DL 47344/1966): condomínio, usufruto, superfície, casamento, doações, divórcio, maternidade

## Articles formalized
CC 1422-A (joining and dividing units), 1422-B (change of use to housing), 1424-A (condominium charges on a sale),
1428 (destruction of the building), 1443 and 1476 (duration and extinction of usufruct), 1472 (ordinary repairs),
1536 and 1537 (extinction of the surface right, unpaid annual instalments), 1595 (claims after a broken promise of
marriage), 1608 (impediment of guardianship), 1614 (six months to marry), 1626 (ecclesiastical decisions), 1670
(retroactivity of registration), 1681 (administration of property by a spouse), 1687 (acts without consent), 1707-A
(waiver of the status of heir), 1709 and 1716 (prenuptial agreements), 1760 and 1766 (lapse of gifts), 1776-A
(parental agreement in a registry divorce), 1785 (standing for divorce), 1804 (birth less than a year ago).

## Modelling choices and readings
* Periods in months and years end on the corresponding day (`Law.Prazos.addMonths`, CC 279 c)); periods in days are
  nominal (trigger + n). The transfer of an end falling on a closed day (CC 279 e) and 296) is
  applied only to the actions of CC 1595 and 1687, to the year of CC 1709 and to the twenty years
  of CC 1537: for an action it passes from a Sunday, a holiday or the judicial holidays
  (`emMesesEmJuizo`). The other reading: the application may be filed during the judicial
  holidays, so they are not equated to Sundays.
  An act is in time up to and including the last day; a period "has run" from the day after.
* CC 1709: the text says «invocada», which can be done against the other party, outside an action.
  Then the end of the year passes from a Sunday or holiday and not from the judicial holidays; in an
  action it passes from them too (`emJuizo`). The other reading: it is only a period to sue, as in
  CC 287.
* CC 1422-A n.º 2: the text does not say whether all the units joined must be storage rooms or garages, or only the
  one that is not contiguous. Both readings are given; `juncao_leituras` has the exact cases that separate them.
* CC 1422-A n.º 5 and 1422-B n.º 3 do not say when the 10 days start; we count from the deed or document.
* CC 1424-A: a charge falling due on the day of the transfer stays with the seller (n.º 4 says "posterior").
* CC 1472 n.º 2: the two thirds may be tested on each repair or on all the repairs of the year. `reparacoes_leituras`
  shows they differ, and that the test on the total is the one that can only relieve the usufructuary.
* CC 1536 n.º 1 a): the start of the ten years is not stated; it is an input. Where the rules of prescription apply
  (1536 n.º 3, 1537 n.º 2) the extinction must be invoked (CC 303), and the start date given must already be the one
  resulting from any interruption or suspension.
* CC 1536 n.º 1 a), b): the end of the period (ten years, or the one fixed) does not pass from a
  Sunday or holiday: it is the time to finish the work, not to exercise a right against another.
  The other reading: the rules of prescription apply (n.º 3), so that end passes (CC arts. 279 e)
  and 296).
* CC 1537: the end of the twenty years passes from a Sunday or holiday (CC 279 e) and 296,
  `passaFim`), because the instalments are claimed by an act. The other reading: a prescription is
  a duration, and its end does not pass.
* CC 1595 names two starting dates, the breaking of the promise and the death. When the marriage fails because of an
  incapacity (CC 1592 n.º 1, 1594 n.º 2) neither need have happened; the start is then that of CC 329.
* CC 1608: "enquanto não tiver decorrido um ano … e não estiverem aprovadas as respectivas contas" may mean that the
  impediment lasts until both facts have happened (cumulative reading), or that either one ends it (literal reading).
  CC 1609 n.º 1 b) allows this impediment to be waived only once the accounts are approved, which has no object under
  the literal reading (`dispensa_sem_objeto`); the cumulative one is therefore the sensible one. "Curatela" is read
  as the regime of the adult under accompaniment (Lei 49/2018, decreto, art. 23).
* CC 1681 does not cover the spouse who administers with no mandate and without the knowledge of the other; this is
  marked `foraDoArtigo` and left to the general law.
* CC 1687: n.º 1 yields to n.ºs 3 and 4, so disposing of property of the other spouse always follows n.º 4.
* CC 1707-A n.º 3: the five years are counted from the opening of the succession. N.º 10 replaces only the term: the
  bar of n.º 6 and the lapse of n.º 5 still apply to the lifelong right.
* CC 1716 and 1760 n.º 1 a): "dentro de um ano" is counted from the agreement or the gift.
* CC 1760 n.º 2 is applied as written: if the goods entered the common property, the share of the spouse declared
  guilty lapses, whichever of the two was the donee.
* CC 1785 n.º 2: the judicial authorisation is required of the accompanying person, not of the spouse acting alone.

## Findings
* CC 1760 n.º 1 b) and 1766 n.º 1 c) make a gift lapse on divorce only if the donee is "considerado único ou principal
  culpado", but the article under which the judgment declared guilt (CC 1787) was revoked by Lei 61/2008, art. 8. In actions
  brought since then neither can apply (`culpa_revogada_sem_caducidade`), while CC 1791 n.º 1 takes from each spouse,
  guilty or not, the benefits received in view of the marriage or of the married state (`culpa_conflito_1791`). Depends
  on reading "considerado" as a declaration in the divorce judgment and on treating these gifts as benefits of 1791.
* CC 1424 n.º 1 puts the expenses on whoever owned the unit "no momento das respetivas deliberações"; CC 1424-A n.º 4
  puts on the new owner all amounts falling due after the transfer. They name different debtors exactly when the
  expense was approved up to the transfer and falls due after it (`encargos_conflito_1424`). Depends on not
  reading 1424-A n.º 4 (specific to transfers, "independentemente da sua natureza") as the "disposição em contrário" that
  1424 n.º 1 allows; on that reading 1424-A prevails and there is no conflict.

## Left out
The power of the assembly to choose the form of sale (1428 n.º 1), the rules on the sale of another's property (1687
n.º 4), the rules of mandate (1681 n.º 2), the procedure for review of foreign decisions (1626 n.º 1), the revalidation
of the marriage process (Código do Registo Civil, art. 145) and the content of CC 1805.
-/

namespace Law.Acts.DL_47344_1966.P004

open Law.Prazos (addMonths ateFimEmJuizo passaFim)

/-! ## Periods -/

/-- `t` is not later than the last day of a period of `n` months started on `s`. -/
def emMeses (s : Date) (n : Nat) (t : Date) : Bool := decide (t ≤ addMonths s n)

/-- An action brought on `t` is not later than the end of a period of `n` months started on `s`,
passed from a Sunday, a holiday or the judicial holidays.
Source: DL 47344/1966 [anexo] art. 279 c), e) (vigor 1900-01-01). -/
def emMesesEmJuizo (s : Date) (n : Nat) (t : Date) : Bool := ateFimEmJuizo (addMonths s n) t

/-- On day `t` the whole period of `n` months started on `s` has already run. -/
def decorridos (s : Date) (n : Nat) (t : Date) : Bool := decide (addMonths s n < t)

/-- `t` is not earlier than `s` and not later than `n` days after it. -/
def emDias (s : Date) (n : Nat) (t : Date) : Bool := decide (s.toDays ≤ t.toDays && t.toDays ≤ s.toDays + n)

theorem decorridos_eq (s : Date) (n : Nat) (t : Date) : decorridos s n t = !emMeses s n t := by
  unfold decorridos emMeses
  by_cases h : t ≤ addMonths s n
  · have h' : ¬ addMonths s n < t := fun k => Nat.not_lt.mpr h k
    simp [h, h']
  · have h' : addMonths s n < t := Nat.not_le.mp h
    simp [h, h']

/-! ## CC 1422-A and 1422-B — horizontal property -/

/-- Form of the act that changes the constitutive title. -/
inductive Forma
  | escrituraPublica | documentoParticularAutenticado | outra
  deriving DecidableEq

def Forma.admitida : Forma → Bool
  | .escrituraPublica | .documentoParticularAutenticado => true
  | .outra => false

/-- The two readings of "quando se trate de fracções correspondentes a arrecadações e garagens". -/
inductive LeituraContiguidade
  /-- every unit joined is a storage room or a garage. -/
  | todas
  /-- storage rooms and garages need not be contiguous; the other units still must be. -/
  | soAsArrecadacoes

/-- A joining of units. `arrecadacaoOuGaragem` has one entry per unit. -/
structure Juncao where
  arrecadacaoOuGaragem : List Bool
  mesmoEdificio : Bool
  /-- all the units are contiguous. -/
  contiguas : Bool
  /-- the units other than storage rooms and garages are contiguous among themselves (true if there is at most one). -/
  restantesContiguas : Bool

/-- Source: DL 47344/1966 [anexo] art. 1422-A n.º 2 (vigor 2008-07-21). When contiguity is dispensed with. -/
def contiguidadeDispensada (l : LeituraContiguidade) (j : Juncao) : Bool :=
  match l with
  | .todas => j.arrecadacaoOuGaragem.all id
  | .soAsArrecadacoes => j.arrecadacaoOuGaragem.any id && j.restantesContiguas

/-- Source: DL 47344/1966 [anexo] art. 1422-A n.ºs 1 and 2 (vigor 2008-07-21). Joining two or more units of the same
building into one needs no authorisation from the other owners if they are contiguous or contiguity is waived. -/
def juncaoSemAutorizacao (l : LeituraContiguidade) (j : Juncao) : Bool :=
  decide (2 ≤ j.arrecadacaoOuGaragem.length) && j.mesmoEdificio && (j.contiguas || contiguidadeDispensada l j)

/-- The readings differ exactly for non-contiguous units of one building, some but not all of them storage rooms or
garages, the others being contiguous: typically a flat and a garage on another floor. -/
theorem juncao_leituras (j : Juncao)
    (h : j.arrecadacaoOuGaragem.all id = true → j.restantesContiguas = true) :
    juncaoSemAutorizacao .todas j ≠ juncaoSemAutorizacao .soAsArrecadacoes j ↔
      2 ≤ j.arrecadacaoOuGaragem.length ∧ j.mesmoEdificio = true ∧ j.contiguas = false ∧
      j.arrecadacaoOuGaragem.any id = true ∧ j.arrecadacaoOuGaragem.all id = false ∧ j.restantesContiguas = true := by
  obtain ⟨fs, m, c, r⟩ := j
  match fs with
  | [] => simp [juncaoSemAutorizacao]
  | [a] => simp [juncaoSemAutorizacao]
  | a :: b :: tl =>
    have hany : (a :: b :: tl).all id = true → (a :: b :: tl).any id = true := by
      cases a <;> simp
    simp only [juncaoSemAutorizacao, contiguidadeDispensada] at *
    have hl : 2 ≤ (a :: b :: tl).length := by simp
    generalize (a :: b :: tl).all id = x at *
    generalize (a :: b :: tl).any id = y at *
    generalize (a :: b :: tl).length = n at *
    cases m <;> cases c <;> cases r <;> cases x <;> cases y <;> simp_all

/-- A vote of the assembly. `aprovada`: it reached the majority required to pass (CC 1432). -/
structure Deliberacao where
  aprovada : Bool
  votosContra : Nat

/-- Source: DL 47344/1966 [anexo] art. 1422-A n.º 3 (vigor 2008-07-21). Dividing a unit into new autonomous units is
forbidden unless the constitutive title authorises it or the assembly does, with no vote against. -/
def divisaoPermitida (tituloAutoriza : Bool) (assembleia : Option Deliberacao) : Bool :=
  tituloAutoriza || match assembleia with
    | some d => d.aprovada && d.votosContra == 0
    | none => false

/-- Source: DL 47344/1966 [anexo] art. 1422-A n.º 4 (vigor 2008-07-21). The owners who lawfully joined or divided the
units may change the title by a unilateral act, in a public deed or authenticated private document. `leiEspecialObsta`:
special legislation provides otherwise. -/
def alteracaoTituloJuncaoDivisao (operacaoPermitida praticadaPorQuemJuntouOuCindiu leiEspecialObsta : Bool)
    (f : Forma) : Bool :=
  operacaoPermitida && praticadaPorQuemJuntouOuCindiu && !leiEspecialObsta && f.admitida

/-- Source: DL 47344/1966 [anexo] art. 1422-A n.º 5 (vigor 2008-07-21). The deed or document is communicated to the
administrator within 10 days. -/
def comunicacao1422A (documento comunicacao : Date) : Bool := emDias documento 10 comunicacao

/-- What a change of the use of a unit needs from the other owners. -/
inductive AutorizacaoUso
  | nenhuma
  /-- assembly, two thirds of the value of the building (CC 1422 n.º 4). -/
  | doisTercosDoValor
  /-- change of the title itself, by agreement of all the owners (CC 1422 n.º 2 c) and 1419 n.º 1). -/
  | alteracaoDoTitulo
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1422-B n.º 1 (vigor 2024-01-01). A change of purpose or use to housing needs no
authorisation from the other owners, whether or not the title fixes the purpose; other changes follow CC 1422. -/
def autorizacaoUso (paraHabitacao tituloFixaFim : Bool) : AutorizacaoUso :=
  if paraHabitacao then .nenhuma
  else if tituloFixaFim then .alteracaoDoTitulo
  else .doisTercosDoValor

/-- Source: DL 47344/1966 [anexo] art. 1422-B n.º 2 (vigor 2024-01-01). The owners who change the use to housing at the
town hall may alter the title by a unilateral act, in a public deed or authenticated private document. -/
def alteracaoTituloHabitacao (paraHabitacao alteradaNaCamaraPeloProprio : Bool) (f : Forma) : Bool :=
  paraHabitacao && alteradaNaCamaraPeloProprio && f.admitida

/-- Source: DL 47344/1966 [anexo] art. 1422-B n.º 3 (vigor 2024-01-01). The deed or document is communicated to the
administrator within 10 days. -/
def comunicacao1422B (documento comunicacao : Date) : Bool := emDias documento 10 comunicacao

/-! ## CC 1424-A — charges and debts when a unit is sold -/

/-- What the administrator's declaration states. -/
structure Declaracao where
  montanteTodosEncargos : Bool
  naturezaMontantesEPrazosDosEncargos : Bool
  dividasComNaturezaEMontantes : Bool
  datasConstituicaoEVencimentoDasDividas : Bool

/-- Source: DL 47344/1966 [anexo] art. 1424-A n.º 1 (vigor 1900-01-01). The declaration is complete: all charges in
force on the unit, with nature, amounts and payment dates, and, if there are debts, their nature, amounts and dates. -/
def declaracaoCompleta (haDividas : Bool) (d : Declaracao) : Bool :=
  d.montanteTodosEncargos && d.naturezaMontantesEPrazosDosEncargos &&
  (!haDividas || (d.dividasComNaturezaEMontantes && d.datasConstituicaoEVencimentoDasDividas))

/-- Source: DL 47344/1966 [anexo] art. 1424-A n.º 2 (vigor 1900-01-01). The administrator issues the declaration within
10 days of the owner's request. -/
def declaracaoEmPrazo (requerimento emissao : Date) : Bool := emDias requerimento 10 emissao

/-- Source: DL 47344/1966 [anexo] art. 1424-A n.ºs 2 and 3 (vigor 1900-01-01). The declaration is a mandatory document
of the deed of sale, unless the buyer expressly does without it in the deed. -/
def alienacaoInstruida (declaracaoJunta adquirentePrescinde : Bool) : Bool :=
  declaracaoJunta || adquirentePrescinde

inductive Parte
  | alienante | adquirente
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1424-A n.ºs 3 and 4 (vigor 1900-01-01). Who answers for a charge due on
`vencimento`: after the transfer, the new owner; up to it, the seller, unless the buyer did without the declaration and
so accepted the seller's debts. -/
def responsavel (transmissao vencimento : Date) (adquirentePrescinde : Bool) : Parte :=
  if transmissao < vencimento then .adquirente
  else if adquirentePrescinde then .adquirente
  else .alienante

/-- Total charged to the buyer, for a list of charges (due date, amount). -/
def totalAdquirente (transmissao : Date) (prescinde : Bool) : List (Date × Cents) → Cents
  | [] => 0
  | (v, x) :: l => (if responsavel transmissao v prescinde = .adquirente then x else 0) + totalAdquirente transmissao prescinde l

/-- Total of the charges due up to the transfer. -/
def atrasados (transmissao : Date) : List (Date × Cents) → Cents
  | [] => 0
  | (v, x) :: l => (if transmissao < v then 0 else x) + atrasados transmissao l

/-- Doing without the declaration costs the buyer exactly the seller's arrears, whatever their amount. -/
theorem custo_de_prescindir (t : Date) (l : List (Date × Cents)) :
    totalAdquirente t true l = totalAdquirente t false l + atrasados t l := by
  induction l with
  | nil => rfl
  | cons p l ih =>
    obtain ⟨v, x⟩ := p
    have e1 : ∀ a b : Cents, x + (a + b) = x + a + b := fun a b => (Int.add_assoc x a b).symm
    have e2 : ∀ a b : Cents, x + (a + b) = a + (x + b) := fun a b => Int.add_left_comm x a b
    by_cases h : t < v
    · simp [totalAdquirente, atrasados, responsavel, h, ih, e1]
    · simp [totalAdquirente, atrasados, responsavel, h, ih, e2]

/-- Debtor of an expense under CC 1424 n.º 1: the owner "no momento das respetivas deliberações" (on the
day of the transfer, still the seller). -/
def responsavel1424 (transmissao deliberacao : Date) : Parte :=
  if deliberacao ≤ transmissao then .alienante else .adquirente

/-- FINDING. With no waiver, CC 1424 n.º 1 and CC 1424-A name different debtors exactly for the expenses approved up to
the transfer and falling due after it. -/
theorem encargos_conflito_1424 (t d v : Date) (h : d ≤ v) :
    responsavel1424 t d ≠ responsavel t v false ↔ d ≤ t ∧ t < v := by
  unfold responsavel1424 responsavel
  by_cases h1 : d ≤ t <;> by_cases h2 : t < v <;> simp [h1, h2]
  exact h1 (Nat.le_trans h (Nat.not_lt.mp h2))

/-! ## CC 1428 — destruction of the building -/

/-- A vote on reconstruction: values of the building, number of owners and votes in favour. -/
structure Reconstrucao where
  valorTotal : Nat
  valorDestruido : Nat
  condominos : Nat
  aFavor : Nat
  capitalAFavor : Nat

/-- Source: DL 47344/1966 [anexo] art. 1428 n.º 1 (vigor 1900-01-01). Any owner may demand the sale of the land and
materials when the building, or a part worth at least three quarters of it, is destroyed. -/
def podeExigirVenda (r : Reconstrucao) : Prop := Law.Civil.ReaisContratos.sale1428 r.valorTotal r.valorDestruido

/-- Source: DL 47344/1966 [anexo] art. 1428 n.º 2 (vigor 1900-01-01). If a smaller part is destroyed, the assembly may
decide to rebuild by a majority both of the number of owners and of the capital invested. -/
def reconstrucaoAprovada (r : Reconstrucao) : Prop :=
  ¬ podeExigirVenda r ∧ r.condominos < 2 * r.aFavor ∧ r.valorTotal < 2 * r.capitalAFavor

/-- Source: DL 47344/1966 [anexo] art. 1428 n.º 3 (vigor 1900-01-01). After that vote, an owner who does not want to
share the cost may be obliged to transfer the rights to other owners. -/
def podeSerObrigadoAAlienar (r : Reconstrucao) (querParticipar : Bool) : Prop :=
  reconstrucaoAprovada r ∧ querParticipar = false

/-- Source: DL 47344/1966 [anexo] art. 1428 n.º 3 (vigor 1900-01-01). Price: the value agreed between them or, failing
agreement, the one fixed by the court. -/
def valorAlienacao (acordado : Option Cents) (fixadoJudicialmente : Cents) : Cents :=
  acordado.getD fixadoJudicialmente

/-- Source: DL 47344/1966 [anexo] art. 1428 n.º 4 (vigor 1900-01-01). The transfer goes to the owner or owners chosen by
the one who leaves; `outros` are the other owners. -/
def transmissariosValidos (outros escolhidosPeloAlienante transmissarios : List Nat) : Prop :=
  transmissarios = escolhidosPeloAlienante ∧ transmissarios ≠ [] ∧ ∀ c ∈ transmissarios, c ∈ outros

/-- One owner, however large the share, cannot impose reconstruction in a building with two or more owners. -/
theorem reconstrucao_nunca_por_um_so (r : Reconstrucao) (h : 2 ≤ r.condominos) (h1 : r.aFavor = 1) :
    ¬ reconstrucaoAprovada r := by
  rintro ⟨_, h2, _⟩; omega

/-! ## CC 1443, 1472, 1476 — usufruct -/

/-- Holder of a usufruct. For an individual, the date of death, if it has happened (with several joint holders, that of
the last survivor, CC 1442). -/
inductive Usufrutuario
  | singular (morte : Option Date)
  | pessoaColetiva

/-- The earlier of two dates. -/
def maisCedo (a b : Date) : Date := if a ≤ b then a else b

/-- Source: DL 47344/1966 [anexo] art. 1443 (vigor 1900-01-01). Last day of the term of a usufruct: the one agreed, if
any; for a legal person, public or private, never more than thirty years. `none`: no term (for life). -/
def termoUsufruto (u : Usufrutuario) (constituicao : Date) (convencionado : Option Date) : Option Date :=
  match u, convencionado with
  | .singular _, c => c
  | .pessoaColetiva, none => some (addMonths constituicao 360)
  | .pessoaColetiva, some c => some (maisCedo c (addMonths constituicao 360))

/-- Source: DL 47344/1966 [anexo] art. 1443 (vigor 1900-01-01). Usufruct cannot outlive the holder, whatever the term
agreed. -/
def ultrapassaVida (u : Usufrutuario) (t : Date) : Bool :=
  match u with
  | .singular (some m) => decide (m ≤ t)
  | _ => false

/-- Facts relevant to the extinction of a usufruct. -/
structure Usufruto where
  titular : Usufrutuario
  constituicao : Date
  termoConvencionado : Option Date
  reuniaoComPropriedade : Bool
  /-- day since which the right has not been exercised, whatever the reason. -/
  naoExercidoDesde : Option Date
  perdaTotalDaCoisa : Bool
  /-- `some a` if the holder renounced; `a` says whether the owner accepted. -/
  renuncia : Option Bool

/-- Source: DL 47344/1966 [anexo] art. 1476 n.º 1 a), b), c), d), e) and n.º 2 (vigor 1900-01-01). Whether the usufruct
is extinct on day `t`: death or end of the term, union with ownership, twenty years without exercise for whatever
reason, total loss of the thing, renunciation (which needs no acceptance). -/
def usufrutoExtinto (u : Usufruto) (t : Date) : Bool :=
  ultrapassaVida u.titular t
  || (match termoUsufruto u.titular u.constituicao u.termoConvencionado with
      | some f => decide (f < t)
      | none => false)
  || u.reuniaoComPropriedade
  || (match u.naoExercidoDesde with
      | some s => decorridos s 240 t
      | none => false)
  || u.perdaTotalDaCoisa
  || u.renuncia.isSome

/-- The usufruct of a legal person is always extinct once thirty years have run, whatever was agreed. -/
theorem usufruto_coletiva_30_anos (u : Usufruto) (t : Date) (hc : u.titular = .pessoaColetiva)
    (h : addMonths u.constituicao 360 < t) : usufrutoExtinto u t = true := by
  have key : ∀ c : Option Date, (match termoUsufruto .pessoaColetiva u.constituicao c with
      | some f => decide (f < t) | none => false) = true := by
    intro c
    cases c with
    | none => simpa [termoUsufruto] using h
    | some c =>
      simp only [termoUsufruto, maisCedo, decide_eq_true_eq]
      split
      · rename_i hle; exact Nat.lt_of_le_of_lt hle h
      · exact h
  simp [usufrutoExtinto, hc, key]

/-- How the two thirds of CC 1472 n.º 2 are tested. -/
inductive LeituraReparacoes
  | cadaReparacao | totalDoAno

/-- Source: DL 47344/1966 [anexo] art. 1472 n.º 2 (vigor 1900-01-01). Whether a repair is ordinary: the repairs needed in
the year do not exceed two thirds of the net income of that year. `outras`: cost of the other repairs of that year. -/
def reparacaoOrdinaria (l : LeituraReparacoes) (custo outras rendimentoLiquido : Cents) : Bool :=
  match l with
  | .cadaReparacao => decide (3 * custo ≤ 2 * rendimentoLiquido)
  | .totalDoAno => decide (3 * (custo + outras) ≤ 2 * rendimentoLiquido)

/-- An expense with the thing held in usufruct. -/
inductive Despesa
  | administracao
  | reparacao (custo outrasDoAno : Cents) (indispensavelAConservacao : Bool)

/-- Source: DL 47344/1966 [anexo] art. 1472 n.ºs 1 and 3 (vigor 1900-01-01). The usufructuary bears the expenses of
administration and the ordinary repairs indispensable to conservation, unless he renounces the usufruct. -/
def aCargoDoUsufrutuario (l : LeituraReparacoes) (rendimentoLiquido : Cents) (renunciou : Bool) : Despesa → Bool
  | .administracao => !renunciou
  | .reparacao c o ind => !renunciou && ind && reparacaoOrdinaria l c o rendimentoLiquido

/-- Testing the total never puts on the usufructuary a repair that the test on each repair leaves out, and the
readings do differ: two repairs of half the net income each. -/
theorem reparacoes_leituras :
    (∀ (c o r : Cents), 0 ≤ o → reparacaoOrdinaria .totalDoAno c o r = true →
      reparacaoOrdinaria .cadaReparacao c o r = true) ∧
    (∀ r : Cents, 0 < r → reparacaoOrdinaria .cadaReparacao r r (2 * r) = true ∧
      reparacaoOrdinaria .totalDoAno r r (2 * r) = false) := by
  constructor
  · intro c o r ho h
    simp only [reparacaoOrdinaria, decide_eq_true_eq] at *
    simp only [Cents] at *
    omega
  · intro r hr
    simp only [reparacaoOrdinaria, decide_eq_true_eq, decide_eq_false_iff_not]
    simp only [Cents] at *
    omega

/-! ## CC 1536, 1537 — surface right -/

/-- Period for finishing (or redoing) the work or plantation, in months: the one fixed or, failing that, ten years. -/
def prazoObra (fixado : Option Nat) : Nat := fixado.getD 120

/-- A work or plantation counted from `inicio` was not finished in time, seen on day `t`. -/
def foraDePrazo (inicio : Date) (fixado : Option Nat) (conclusao : Option Date) (t : Date) : Bool :=
  decorridos inicio (prazoObra fixado) t && match conclusao with
    | some c => decorridos inicio (prazoObra fixado) c
    | none => true

/-- Facts relevant to the extinction of a surface right. -/
structure Superficie where
  inicioPrazoObra : Date
  /-- period fixed for the work or plantation, in months. -/
  prazoFixado : Option Nat
  conclusao : Option Date
  destruicao : Option Date
  reconstrucao : Option Date
  /-- the extinction by a) or b) was invoked by whoever benefits from it (rules of prescription, n.º 3). -/
  invocada : Bool
  termo : Option Date
  reuniaoComPropriedade : Bool
  soloDesaparecidoOuInutilizado : Bool
  expropriacao : Bool
  /-- the title provides for extinction if the work or trees are destroyed. -/
  clausulaDestruicao : Bool
  /-- a resolutive condition stipulated in the title has been fulfilled. -/
  condicaoResolutivaVerificada : Bool

/-- Source: DL 47344/1966 [anexo] art. 1536 n.º 1 a), b) and n.º 3 (vigor 1900-01-01). Extinction because the work or
plantation was not finished in the period fixed or in ten years, or not redone within the same period counted from its
destruction. The rules of prescription apply, so it must be invoked. -/
def extincaoPorInacao (s : Superficie) (t : Date) : Bool :=
  s.invocada &&
  (foraDePrazo s.inicioPrazoObra s.prazoFixado s.conclusao t
   || match s.destruicao with
      | some d => foraDePrazo d s.prazoFixado s.reconstrucao t
      | none => false)

/-- Source: DL 47344/1966 [anexo] art. 1536 n.º 1 a), b), c), d), e), f) and n.º 2 (vigor 1900-01-01). Whether the surface
right is extinct on day `t`, including the causes stipulated in the title. -/
def superficieExtinta (s : Superficie) (t : Date) : Bool :=
  extincaoPorInacao s t
  || (match s.termo with
      | some f => decide (f < t)
      | none => false)
  || s.reuniaoComPropriedade
  || s.soloDesaparecidoOuInutilizado
  || s.expropriacao
  || (s.clausulaDestruicao && match s.destruicao with
      | some d => decide (d ≤ t)
      | none => false)
  || s.condicaoResolutivaVerificada

/-- Source: DL 47344/1966 [anexo] art. 1537 n.ºs 1 and 2 (vigor 1900-01-01). Twenty years without paying the annual
instalments extinguish the obligation to pay them; the rules of prescription apply, so it must be
invoked, and the end is passed from a Sunday or holiday. -/
def prestacoesExtintas (semPagamentoDesde : Date) (invocada : Bool) (t : Date) : Bool :=
  invocada && decide (passaFim (addMonths semPagamentoDesde 240) < t)

/-- The twenty years from 9 March 2005 end on Sunday, 9 March 2025. -/
example : prestacoesExtintas ⟨2005, 3, 9⟩ true ⟨2025, 3, 10⟩ = false ∧
    prestacoesExtintas ⟨2005, 3, 9⟩ true ⟨2025, 3, 11⟩ = true := by
  decide +kernel

/-- Source: DL 47344/1966 [anexo] art. 1537 n.º 1 (vigor 1900-01-01). Not paying does not give the holder ownership of the
land; only usucaption in his favour does. -/
def adquireSolo (usucapiaoEmSeuBeneficio : Bool) : Bool := usucapiaoEmSeuBeneficio

/-! ## CC 1595 — claims after a promise of marriage fails -/

/-- Why the marriage did not take place. -/
inductive FimDaPromessa
  | rompimento (data : Date)
  | mortePromitente (data : Date)
  /-- incapacity of a promisor; `exercivel` is the day the right could first be exercised (CC 329). -/
  | incapacidade (exercivel : Date)

/-- Source: DL 47344/1966 [anexo] art. 1595 (vigor 1900-01-01). Start of the year: the breaking of the promise or the
death of the promisor. The article names no date for incapacity, where the general rule of CC 329 is used. -/
def inicio1595 : FimDaPromessa → Date
  | .rompimento d | .mortePromitente d | .incapacidade d => d

/-- Source: DL 47344/1966 [anexo] art. 1595 (vigor 1900-01-01). The right to claim back the gifts, or compensation, can
be exercised on day `t` only within one year. -/
def podeExigirRestituicaoOuIndemnizacao (f : FimDaPromessa) (t : Date) : Bool :=
  decide (inicio1595 f ≤ t) && emMesesEmJuizo (inicio1595 f) 12 t

/-- The year ends on 5 August 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map
    (podeExigirRestituicaoOuIndemnizacao (.rompimento ⟨2024, 8, 5⟩)) = [true, false] := by
  decide +kernel

/-! ## CC 1608, 1614 — impediment of guardianship; period to marry -/

/-- Relation of the other fiancé to the guardian, curator or legal administrator of the person under the bond. -/
inductive Ligacao
  | oProprio | parenteLinhaReta | afimLinhaReta | irmao | cunhado | sobrinho | nenhuma
  deriving DecidableEq

/-- The two readings of "enquanto não tiver decorrido um ano … e não estiverem aprovadas as respectivas contas". -/
inductive LeituraTutela
  /-- the impediment lasts until the year has passed and the accounts are approved. -/
  | cumulativa
  /-- the impediment ends as soon as one of the two happens. -/
  | literal

/-- Source: DL 47344/1966 [anexo] art. 1608 (vigor 1900-01-01). Whether the bond of guardianship, curatorship or legal
administration prevents the marriage on day `t`. `fimIncapacidade = none`: the incapacity continues. `contas = none`:
no accounts are due; `some a`: accounts are due and `a` says whether they are approved. -/
def impedimentoTutela (l : LeituraTutela) (lig : Ligacao) (fimIncapacidade : Option Date) (contas : Option Bool)
    (t : Date) : Bool :=
  let umAno := match fimIncapacidade with
    | some f => decorridos f 12 t
    | none => false
  decide (lig ≠ .nenhuma) && match l, contas with
    | _, none => !umAno
    | .cumulativa, some a => !umAno || !a
    | .literal, some a => !umAno && !a

/-- CC 1609 n.º 1 b): this impediment can be waived "se as respectivas contas estiverem já aprovadas". -/
def dispensaPossivel (contas : Option Bool) : Bool := contas == some true

/-- Under the literal reading the waiver of CC 1609 n.º 1 b) has no object: whenever it is available there is no
impediment. Under the cumulative one it serves exactly during the first year. -/
theorem dispensa_sem_objeto (lig : Ligacao) (f : Option Date) (contas : Option Bool) (t : Date)
    (h : dispensaPossivel contas = true) :
    impedimentoTutela .literal lig f contas t = false ∧
    (impedimentoTutela .cumulativa lig f contas t = true ↔
      lig ≠ .nenhuma ∧ ∀ d, f = some d → decorridos d 12 t = false) := by
  have hc : contas = some true := by simpa [dispensaPossivel] using h
  subst hc
  constructor
  · simp [impedimentoTutela]
  · cases f <;> simp [impedimentoTutela]

/-- Source: DL 47344/1966 [anexo] art. 1614 (vigor 2007-09-29). Once authorised, the marriage must be celebrated within
the following six months. -/
def casamentoEmPrazo (autorizacao celebracao : Date) : Bool :=
  decide (autorizacao ≤ celebracao) && emMeses autorizacao 6 celebracao

/-! ## CC 1626, 1670 — ecclesiastical decisions and registration -/

/-- Path of a decision on the nullity of a Catholic marriage or a papal dispensation from a marriage not consummated. -/
structure DecisaoEclesiastica where
  daAutoridadeCompetente : Bool
  verificadaPeloOrgaoSuperior : Bool
  requeridaPorUmaDasPartes : Bool
  revistaEConfirmadaPeloTribunal : Bool

/-- Source: DL 47344/1966 [anexo] art. 1626 n.º 1 (vigor 2009-05-31). The decision has civil effects, and is recorded in the
civil register, at the request of either party and after review and confirmation by the State court. -/
def produzEfeitosCivis (d : DecisaoEclesiastica) : Bool :=
  d.daAutoridadeCompetente && d.verificadaPeloOrgaoSuperior && d.requeridaPorUmaDasPartes &&
  d.revistaEConfirmadaPeloTribunal

/-- Source: DL 47344/1966 [anexo] art. 1626 n.º 2 (vigor 2009-05-31). The ecclesiastical authority that received the request
sends it, by registered letter with acknowledgement of receipt, to the court chosen by the applicant, within 20 days. -/
def remessaRegular (recebimento remessa : Date) (cartaRegistadaComAviso tribunalIndicadoPelaParte : Bool) : Bool :=
  emDias recebimento 20 remessa && cartaRegistadaComAviso && tribunalIndicadoPelaParte

/-- Source: DL 47344/1966 [anexo] art. 1626 n.º 2 (vigor 2009-05-31). The applicant is then told of the return of the
acknowledgement of receipt within 10 days. -/
def notificacaoDaDevolucaoEmPrazo (devolucaoDoAviso notificacao : Date) : Bool :=
  emDias devolucaoDoAviso 10 notificacao

/-- Source: DL 47344/1966 [anexo] art. 1626 n.º 3 (vigor 2009-05-31). A court may refuse a request of an ecclesiastical
court for service or evidence only on a ground that would justify refusing a letter rogatory. -/
def recusaLegitima (fundamentoDeRecusaDeCartaRogatoria : Bool) : Bool := fundamentoDeRecusaDeCartaRogatoria

inductive ModoRegisto
  | inscricao | transcricao
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1670 n.º 1 (vigor 2001-06-27). Once the marriage is registered, even if the record is
later lost, its civil effects go back to the day of the celebration. `registo = none`: not registered. -/
def efeitosCivisDesde (celebracao : Date) (registo : Option Date) : Option Date := registo.map fun _ => celebracao

/-- Source: DL 47344/1966 [anexo] art. 1670 n.º 2 (vigor 2001-06-27). A third party's right is preserved against the
retroactivity if compatible with the personal rights and duties of the spouses and children, unless the registration
was by transcription made within seven days of the celebration. -/
def direitoDeTerceiroRessalvado (compativelComDireitosPessoais : Bool) (modo : ModoRegisto)
    (celebracao registo : Date) : Bool :=
  compativelComDireitosPessoais && !(decide (modo = .transcricao) && emDias celebracao 7 registo)

/-! ## CC 1681, 1687 — administration and acts without consent -/

/-- On what basis a spouse administers common property or property of the other. -/
inductive TituloAdministracao
  /-- CC 1678 n.º 2 a) to f). -/
  | legal
  | mandato
  /-- no written mandate and no right to administer. -/
  | semMandatoEscrito (conhecimentoDoOutro oposicaoExpressa : Bool)

inductive RegimeAdministracao
  /-- no accounts; liable only for acts done intentionally to harm the couple or the other spouse. -/
  | semContas
  /-- rules of mandate, with accounts limited to the last five years. -/
  | mandatoContasCincoAnos
  | possuidorDeMaFe
  /-- not covered by the article. -/
  | foraDoArtigo
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1681 n.ºs 1, 2 and 3 (vigor 1978-04-01). Regime of the spouse who administers,
according to the basis of the administration. -/
def regimeAdministracao : TituloAdministracao → RegimeAdministracao
  | .legal => .semContas
  | .mandato => .mandatoContasCincoAnos
  | .semMandatoEscrito _ true => .possuidorDeMaFe
  | .semMandatoEscrito true false => .mandatoContasCincoAnos
  | .semMandatoEscrito false false => .foraDoArtigo

/-- Source: DL 47344/1966 [anexo] art. 1681 n.ºs 1, 2 and 3 (vigor 1978-04-01). Whether accounts, and the balance, are due on
day `t` for an act of day `acto`: never under n.º 1; under mandate, for acts of the last five years unless otherwise
stipulated (`estipulado`). `none`: the article does not say. -/
def contasDevidas (r : RegimeAdministracao) (estipulado : Option Bool) (acto t : Date) : Option Bool :=
  match r with
  | .semContas => some false
  | .mandatoContasCincoAnos => some (estipulado.getD (emMeses acto 60 t))
  | .possuidorDeMaFe | .foraDoArtigo => none

/-- Source: DL 47344/1966 [anexo] art. 1681 n.º 1 (vigor 1978-04-01). A spouse administering under CC 1678 n.º 2 a) to f)
answers for acts done intentionally to the detriment of the couple or the other spouse. -/
def respondePorActo1681 (intencional emPrejuizoDoCasalOuDoOutro : Bool) : Bool :=
  intencional && emPrejuizoDoCasalOuDoOutro

/-- Acts done by one spouse without the consent of the other when it was required. `proprioDoOutro`: the thing belongs
only to the spouse who did not consent. -/
inductive ActoSemConsentimento
  /-- CC 1682 n.º 1. -/
  | movelComumDeAdministracaoConjunta
  /-- CC 1682 n.º 3 a). -/
  | movelUsadoPorAmbos (proprioDoOutro : Bool)
  /-- CC 1682 n.º 3 b): movable belonging only to the spouse who does not administer it. -/
  | movelDoConjugeNaoAdministrador
  /-- CC 1682-A; `alienaOuOnera` is false for leases and other personal rights of enjoyment. -/
  | imovelOuEstabelecimento (alienaOuOnera proprioDoOutro : Bool)
  /-- CC 1682-B. -/
  | arrendamentoDaCasaDeMorada
  /-- CC 1683 n.º 2. -/
  | repudioDeHerancaOuLegado
  deriving DecidableEq

inductive Sancao
  | anulavel | regrasDaAlienacaoDeCoisaAlheia
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1687 n.ºs 1 and 4 (vigor 1978-04-01). Sanction: voidable, except when property of the
other spouse was disposed of or encumbered, which follows the rules on the sale of another's property. -/
def sancao1687 : ActoSemConsentimento → Sancao
  | .movelUsadoPorAmbos true | .movelDoConjugeNaoAdministrador | .imovelOuEstabelecimento true true =>
      .regrasDaAlienacaoDeCoisaAlheia
  | _ => .anulavel

inductive Requerente
  | conjugeQueNaoConsentiu | herdeiroDesse | outro
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1687 n.ºs 1 and 2 (vigor 1978-04-01). The annulment may be sought on day `t` by the
spouse who did not consent or by the heirs, within six months of the applicant learning of the act and never more than
three years after it. -/
def podeAnular1687 (a : ActoSemConsentimento) (r : Requerente) (conhecimento celebracao t : Date) : Bool :=
  decide (sancao1687 a = .anulavel) && decide (r ≠ .outro) && decide (conhecimento ≤ t) &&
  emMesesEmJuizo conhecimento 6 t && emMesesEmJuizo celebracao 36 t

/-- Both limits pass: the six months that end on 10 August 2025, and the three years that end on
1 August 2025. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (podeAnular1687 .arrendamentoDaCasaDeMorada
      .conjugeQueNaoConsentiu ⟨2025, 2, 10⟩ ⟨2025, 1, 10⟩) = [true, false] ∧
    [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (podeAnular1687 .arrendamentoDaCasaDeMorada
      .conjugeQueNaoConsentiu ⟨2025, 7, 1⟩ ⟨2022, 8, 1⟩) = [true, false] := by decide +kernel

/-- Acts of disposal or encumbrance of a movable. -/
def ActoSemConsentimento.sobreMovel : ActoSemConsentimento → Bool
  | .movelComumDeAdministracaoConjunta | .movelUsadoPorAmbos _ | .movelDoConjugeNaoAdministrador => true
  | _ => false

/-- Source: DL 47344/1966 [anexo] art. 1687 n.º 3 (vigor 1978-04-01). The voidability, where there is one, cannot be raised against a purchaser in
good faith of a movable not subject to registration. -/
def anulabilidadeOponivel (a : ActoSemConsentimento) (sujeitoARegisto adquirenteDeBoaFe : Bool) : Bool :=
  decide (sancao1687 a = .anulavel) && !(a.sobreMovel && !sujeitoARegisto && adquirenteDeBoaFe)

/-- A spouse who learns of the act only after the end of the three years never has any day on which
to seek the annulment. -/
theorem anulacao_conhecimento_tardio (a : ActoSemConsentimento) (r : Requerente) (con cel t : Date)
    (h : emMesesEmJuizo cel 36 con = false) (ht : con.toDays ≤ t.toDays) :
    podeAnular1687 a r con cel t = false := by
  have : emMesesEmJuizo cel 36 t = false := by
    simp only [emMesesEmJuizo, ateFimEmJuizo, decide_eq_false_iff_not] at h ⊢
    omega
  simp [podeAnular1687, this]

/-! ## CC 1707-A — waiver of the status of heir -/

/-- What the surviving spouse may claim. -/
inductive DireitoPorMorte
  | posicaoSucessoria | alimentos2018 | prestacoesSociais

/-- Source: DL 47344/1966 [anexo] art. 1707-A n.º 1 (vigor 2018-09-01). The waiver may depend on the survival or not of
heirs of any class or of other people, and the condition need not be reciprocal: each spouse's waiver operates if it is
unconditional or its own condition is met. -/
def renunciaOpera (condicaoPropria : Option Bool) : Bool := condicaoPropria.getD true

/-- Source: DL 47344/1966 [anexo] art. 1707-A n.º 2 (vigor 2018-09-01). The waiver affects only the succession position, not
the maintenance of CC 2018 nor social benefits on death. -/
def afetadoPelaRenuncia : DireitoPorMorte → Bool
  | .posicaoSucessoria => true
  | .alimentos2018 | .prestacoesSociais => false

/-- The surviving spouse who waived the status of heir, and the family home. Municipalities are numbered. -/
structure Sobrevivo where
  casaPropriedadeDoFalecido : Bool
  concelhoDaCasa : Nat
  /-- the family home is in the municipality of Lisbon or Porto. -/
  lisboaOuPorto : Bool
  /-- municipalities bordering that of the family home. -/
  concelhosLimitrofes : List Nat
  /-- municipalities where the surviving spouse has a home of his or her own. -/
  casasPropriasEm : List Nat
  aberturaDaSucessao : Date
  idadeNaAbertura : Nat
  /-- extension granted exceptionally by the court, for reasons of fairness, in months (n.º 4). -/
  prorrogacao : Option Nat
  /-- day since which the spouse has not lived in the house, and whether the absence is his or her fault. -/
  ausencia : Option (Date × Bool)

/-- Source: DL 47344/1966 [anexo] art. 1707-A n.º 6 (vigor 2018-09-01). The rights are not given to a spouse with a home of
his or her own in the same municipality or, if it is Lisbon or Porto, also in a bordering one. -/
def excluidoPorCasaPropria (s : Sobrevivo) : Bool :=
  s.casasPropriasEm.any fun c => c == s.concelhoDaCasa || (s.lisboaOuPorto && s.concelhosLimitrofes.contains c)

/-- Source: DL 47344/1966 [anexo] art. 1707-A n.ºs 3, 4 and 10 (vigor 2018-09-01). Last day of the right to live in the
house: five years, plus any extension by the court; none (for life) if the spouse had completed 65 years at the opening
of the succession. -/
def fimHabitacao (s : Sobrevivo) : Option Date :=
  if 65 ≤ s.idadeNaAbertura then none
  else some (addMonths s.aberturaDaSucessao (60 + s.prorrogacao.getD 0))

/-- Source: DL 47344/1966 [anexo] art. 1707-A n.º 5 (vigor 2018-09-01). The rights lapse after more than one year without
living in the house, unless the absence is not attributable to the spouse. -/
def caducouPorAusencia (s : Sobrevivo) (t : Date) : Bool :=
  match s.ausencia with
  | some (desde, imputavel) => imputavel && decorridos desde 12 t
  | none => false

/-- Source: DL 47344/1966 [anexo] art. 1707-A n.ºs 3, 4, 5, 6 and 10 (vigor 2018-09-01). Whether on day `t` the surviving
spouse has the real right to live in the family home and the right to use its contents. -/
def direitoDeHabitacao (s : Sobrevivo) (t : Date) : Bool :=
  s.casaPropriedadeDoFalecido && !excluidoPorCasaPropria s && !caducouPorAusencia s t &&
  match fimHabitacao s with
  | some f => decide (t ≤ f)
  | none => true

/-- Source: DL 47344/1966 [anexo] art. 1707-A n.º 7 (vigor 2018-09-01). Once the period has run, the spouse may stay as a
tenant on market terms, and stay until the lease is signed, unless the owners meet the legal requirements for the
landlord's termination of a housing lease. -/
def direitoDeArrendamento (s : Sobrevivo) (proprietariosPodemDenunciar : Bool) (t : Date) : Bool :=
  s.casaPropriedadeDoFalecido && !excluidoPorCasaPropria s && !proprietariosPodemDenunciar &&
  match fimHabitacao s with
  | some f => decide (f < t) && !caducouPorAusencia s f
  | none => false

/-- Source: DL 47344/1966 [anexo] art. 1707-A n.º 8 (vigor 2018-09-01). Terms of that lease: those agreed or, failing
agreement, those the court may fix after hearing the parties (`none`: it has not fixed any). -/
def condicoesDoContrato {α : Type} (acordo fixadasPeloTribunal : Option α) : Option α :=
  acordo.or fixadasPeloTribunal

/-- Source: DL 47344/1966 [anexo] art. 1707-A n.º 9 (vigor 2018-09-01). The spouse has a right of first refusal if the
property is sold while he or she lives there, on whatever basis. -/
def direitoDePreferencia (alienacaoDoImovel habitaAQualquerTitulo : Bool) : Bool :=
  alienacaoDoImovel && habitaAQualquerTitulo

/-- The house is never held both under the right of habitation and as a tenant of n.º 7, and the spouse aged 65 or more
never reaches n.º 7: if the lifelong right lapses by absence, the article gives nothing in its place. -/
theorem habitacao_e_arrendamento (s : Sobrevivo) (den : Bool) (t : Date) :
    (direitoDeHabitacao s t && direitoDeArrendamento s den t) = false ∧
    (65 ≤ s.idadeNaAbertura → direitoDeArrendamento s den t = false) := by
  constructor
  · unfold direitoDeHabitacao direitoDeArrendamento
    cases fimHabitacao s with
    | none => simp
    | some f =>
      by_cases h : t ≤ f
      · have : ¬ f < t := Nat.not_lt.mpr h
        simp [this]
      · simp [h]
  · intro h; simp [direitoDeArrendamento, fimHabitacao, h]

/-! ## CC 1709, 1716 — prenuptial agreements -/

inductive QuemInvoca
  | oIncapaz | herdeiroDoIncapaz | quemDeviaAutorizar | outro
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1709 (vigor 1900-01-01); art. 279 e) (vigor 1900-01-01).
Whether the voidability of a prenuptial agreement for want of authorisation can be raised on day
`t`: only by the incapable person, the heirs or whoever could authorise, up to one year after the
marriage, and not if the marriage took place after the incapacity ended. `emJuizo`: in an action. -/
def anulabilidadeConvencaoInvocavel (emJuizo : Bool) (q : QuemInvoca)
    (casamento fimIncapacidade : Option Date) (t : Date) : Bool :=
  decide (q ≠ .outro) && match casamento with
    | none => true
    | some c =>
      (if emJuizo then emMesesEmJuizo c 12 t else decide (t ≤ passaFim (addMonths c 12))) &&
      match fimIncapacidade with
      | some f => !decide (f < c)
      | none => true

/-- The year from a marriage of 9 August 2025 ends on Sunday, 9 August 2026, in the judicial
holidays: it can be raised against the other party on 10 August, and in an action on 1 September. -/
example : [(false, 8, 10), (false, 8, 11), (true, 9, 1), (true, 9, 2)].map (fun x =>
    anulabilidadeConvencaoInvocavel x.1 .oIncapaz (some ⟨2025, 8, 9⟩) none ⟨2026, x.2.1, x.2.2⟩) =
    [true, false, true, false] := by
  decide +kernel

/-- The marriage did not take place within one year of `base`, or was declared void or annulled (subject to the rules on
putative marriage), as seen on day `t`. -/
def caducaPeloCasamento (base : Date) (casamento : Option Date) (nuloOuAnulado ressalvaCasamentoPutativo : Bool)
    (t : Date) : Bool :=
  (decorridos base 12 t && match casamento with
    | some c => decorridos base 12 c
    | none => true)
  || (casamento.isSome && nuloOuAnulado && !ressalvaCasamentoPutativo)

/-- Source: DL 47344/1966 [anexo] art. 1716 (vigor 1900-01-01). The prenuptial agreement lapses if the marriage is not
celebrated within one year or is later declared void or annulled, subject to the rules on putative marriage. -/
def convencaoCaduca (convencao : Date) (casamento : Option Date) (nuloOuAnulado ressalvaCasamentoPutativo : Bool)
    (t : Date) : Bool :=
  caducaPeloCasamento convencao casamento nuloOuAnulado ressalvaCasamentoPutativo t

/-! ## CC 1760, 1766 — lapse of gifts -/

inductive Conjuge
  | a | b
  deriving DecidableEq

/-- A gift made in view of a marriage (CC 1754). Reciprocal gifts are two gifts. -/
inductive DoacaoParaCasamento
  | entreEsposados (donatario : Conjuge)
  | deTerceiroAUm (donatario : Conjuge)
  | deTerceiroAAmbos

inductive Alcance
  | nada | tudo | soAParteDe (c : Conjuge)
  deriving DecidableEq

def DoacaoParaCasamento.beneficia : DoacaoParaCasamento → Conjuge → Bool
  | .entreEsposados d, c | .deTerceiroAUm d, c => decide (d = c)
  | .deTerceiroAAmbos, _ => true

/-- Source: DL 47344/1966 [anexo] art. 1760 n.º 1 a) (vigor 1978-04-01). A gift for marriage lapses if the marriage is not
celebrated within one year or is later declared void or annulled, subject to the rules on putative marriage. -/
def doacaoCaducaPeloCasamento (doacao : Date) (casamento : Option Date)
    (nuloOuAnulado ressalvaCasamentoPutativo : Bool) (t : Date) : Bool :=
  caducaPeloCasamento doacao casamento nuloOuAnulado ressalvaCasamentoPutativo t

/-- Source: DL 47344/1966 [anexo] art. 1760 n.º 1 b) and n.º 2 (vigor 1978-04-01). Lapse on divorce or judicial separation.
`culpado`: the spouse the judgment declared only or mainly guilty. The gift lapses if that is the donee; if a third
party gave to both, or the goods entered the common property, only the share of the guilty spouse does. -/
def caducidade1760 (d : DoacaoParaCasamento) (entrouNaComunhao divorcioOuSeparacao : Bool) (culpado : Option Conjuge) :
    Alcance :=
  match divorcioOuSeparacao, culpado with
  | true, some c =>
    let soAParte := entrouNaComunhao || match d with
      | .deTerceiroAAmbos => true
      | _ => false
    if soAParte then .soAParteDe c else if d.beneficia c then .tudo else .nada
  | _, _ => .nada

/-- The donor's confirmation of the gift after the donee's death. -/
structure Confirmacao where
  data : Date
  comAFormaDaDoacao : Bool

/-- Source: DL 47344/1966 [anexo] art. 1766 n.º 1 a) and n.º 2 (vigor 1978-04-01). A gift between spouses lapses if the donee
dies before the donor, unless the donor confirms it, in the form required for the gift, within three months of the
death. `mortePrimeiro`: date of the donee's death, if it came before the donor's. -/
def caducaPorPremorte (mortePrimeiro : Option Date) (conf : Option Confirmacao) : Bool :=
  match mortePrimeiro, conf with
  | none, _ => false
  | some _, none => true
  | some m, some c => !(decide (m ≤ c.data) && emMeses m 3 c.data && c.comAFormaDaDoacao)

/-- Source: DL 47344/1966 [anexo] art. 1766 n.º 1 a), b) and c) (vigor 1978-04-01). Lapse of a gift between spouses:
predecease without confirmation; marriage declared void or annulled, subject to the rules on putative marriage; divorce
or separation with the donee declared only or mainly guilty. -/
def caducidade1766 (donatario : Conjuge) (mortePrimeiro : Option Date) (conf : Option Confirmacao)
    (nuloOuAnulado ressalvaCasamentoPutativo divorcioOuSeparacao : Bool) (culpado : Option Conjuge) : Bool :=
  caducaPorPremorte mortePrimeiro conf
  || (nuloOuAnulado && !ressalvaCasamentoPutativo)
  || (divorcioOuSeparacao && decide (culpado = some donatario))

/-- CC 1791 n.º 1: on divorce each spouse loses every benefit received from the other or from a third party in view of the
marriage or of the married state. -/
def perde1791 (divorcioOuSeparacao emVistaDoCasamentoOuDoEstado : Bool) : Bool :=
  divorcioOuSeparacao && emVistaDoCasamentoOuDoEstado

/-- FINDING. With CC 1787 revoked, no judgment in an action brought since names a guilty spouse (`culpado = none`), so divorce or separation never
makes a gift lapse under CC 1760 n.º 1 b) or 1766 n.º 1 c). -/
theorem culpa_revogada_sem_caducidade (d : DoacaoParaCasamento) (don : Conjuge) (com div : Bool) :
    caducidade1760 d com div none = .nada ∧
    caducidade1766 don none none false false div none = false := by
  cases div <;> simp [caducidade1760, caducidade1766, caducaPorPremorte]

/-- FINDING, second part. In the same divorce CC 1791 n.º 1 takes the gift away, so the two regimes give opposite results
whenever no guilt is declared and the gift is a benefit within CC 1791. -/
theorem culpa_conflito_1791 (d : DoacaoParaCasamento) (don : Conjuge) (com : Bool) :
    (caducidade1760 d com true none = .nada ∧ perde1791 true true = true) ∧
    (caducidade1766 don none none false false true none = false ∧ perde1791 true true = true) :=
  ⟨⟨(culpa_revogada_sem_caducidade d don com true).1, rfl⟩, ⟨(culpa_revogada_sem_caducidade d don com true).2, rfl⟩⟩

/-! ## CC 1776-A — parental agreement in a registry divorce -/

/-- Opinion of the Ministério Público on whether the agreement duly protects the interests of the children. -/
inductive Parecer
  | acautela | naoAcautela

/-- What the applicants do after an unfavourable opinion. -/
inductive Reacao
  | alteramConformeIndicado
  | novoAcordo
  | naoSeConformam (mantemPropositoDeDivorcio : Bool)

inductive Seguimento
  /-- final part of CC 1776 n.º 1: the registrar decrees the divorce. -/
  | decretaDivorcio
  | novaVistaAoMP
  /-- CC 1778: homologation refused, file sent to court. -/
  | remessaAoTribunal
  /-- the applicants no longer want the divorce; the article says nothing more. -/
  | semSeguimentoPrevisto
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1776-A n.º 1 (vigor 2008-11-30). The file goes to the Ministério Público when an
agreement on parental responsibilities for minor children is presented. -/
def enviadoAoMP (acordoParental filhosMenores : Bool) : Bool := acordoParental && filhosMenores

/-- Source: DL 47344/1966 [anexo] art. 1776-A n.º 1 (vigor 2008-11-30). The Ministério Público gives its opinion within 30
days of receiving the file. -/
def parecerEmPrazo (recebido parecer : Date) : Bool := emDias recebido 30 parecer

/-- Source: DL 47344/1966 [anexo] art. 1776-A n.ºs 2, 3 and 4 (vigor 2008-11-30). What follows the opinion. -/
def seguimento (p : Parecer) (r : Reacao) : Seguimento :=
  match p, r with
  | .acautela, _ => .decretaDivorcio
  | .naoAcautela, .alteramConformeIndicado => .decretaDivorcio
  | .naoAcautela, .novoAcordo => .novaVistaAoMP
  | .naoAcautela, .naoSeConformam true => .remessaAoTribunal
  | .naoAcautela, .naoSeConformam false => .semSeguimentoPrevisto

/-! ## CC 1785 — standing for divorce -/

/-- Grounds of CC 1781. -/
inductive Fundamento
  | separacaoDeFacto | alteracaoFaculdadesMentais | ausencia | rupturaDefinitiva
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1785 n.º 1 (vigor 2019-02-10). Whether a spouse may ask for the divorce: either one on
the grounds of CC 1781 a) and d); on b) and c) only the one who invokes the mental alteration or the absence of the
other. `factoDoOutro`: the alteration or absence is that of the other spouse. -/
def conjugePodeRequerer (f : Fundamento) (factoDoOutro : Bool) : Bool :=
  match f with
  | .separacaoDeFacto | .rupturaDefinitiva => true
  | .alteracaoFaculdadesMentais | .ausencia => factoDoOutro

/-- Who brings the action when the spouse entitled to it is an adult under accompaniment. -/
inductive AutorPeloAcompanhado
  | oProprio
  | acompanhante (poderesDeRepresentacao autorizacaoJudicial : Bool)
  | parenteLinhaReta
  | parenteColateral (grau : Nat)
  | ministerioPublico
  | outro

/-- Source: DL 47344/1966 [anexo] art. 1785 n.º 2 (vigor 2019-02-10). The action may be brought by the accompanied spouse; by
the accompanying person with powers of representation and judicial authorisation; or, when that person is the other
spouse, by any relative of the holder in the direct line or up to the 3rd degree collaterally, or by the Ministério
Público. -/
def podeIntentarPeloAcompanhado (acompanhanteEOOutroConjuge : Bool) : AutorPeloAcompanhado → Bool
  | .oProprio => true
  | .acompanhante poderes aut => !acompanhanteEOOutroConjuge && poderes && aut
  | .parenteLinhaReta | .ministerioPublico => acompanhanteEOOutroConjuge
  | .parenteColateral g => acompanhanteEOOutroConjuge && decide (g ≤ 3)
  | .outro => false

inductive MorteNoDivorcio
  /-- the spouse died before bringing any action. -/
  | antesDaAccao
  | autorNaPendencia
  | reuNaPendencia

/-- Source: DL 47344/1966 [anexo] art. 1785 n.º 3 (vigor 2019-02-10). The right to divorce does not pass on death; a pending
action may be continued by the heirs of the claimant, or against those of the defendant, only for property effects. -/
def accaoPodeProsseguir (m : MorteNoDivorcio) (paraEfeitosPatrimoniais : Bool) : Bool :=
  match m with
  | .antesDaAccao => false
  | .autorNaPendencia | .reuNaPendencia => paraEfeitosPatrimoniais

/-! ## CC 1804 — birth less than one year ago -/

inductive Declarante
  | mae | maridoDaMae | outro
  deriving DecidableEq

/-- Source: DL 47344/1966 [anexo] art. 1804 n.º 1 (vigor 1978-04-01). The mother named in the declaration is taken as
established if the birth took place less than one year before. From the first anniversary on, CC 1805 applies. -/
def maternidadeEstabelecida1804 (nascimento declaracao : Date) (maeIndicada : Bool) : Bool :=
  maeIndicada && decide (declaracao < addMonths nascimento 12)

/-- Source: DL 47344/1966 [anexo] art. 1804 n.º 2 (vigor 1978-04-01). The content of the record is notified to the mother in
person whenever possible, unless she or her husband made the declaration. -/
def comunicacaoAMaeDevida (d : Declarante) (possivel : Bool) : Bool :=
  possivel && decide (d = .outro)

end Law.Acts.DL_47344_1966.P004
