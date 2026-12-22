import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1834: DL 269/98 (summary action and injunção), DL 184/2004 (non-teaching school staff),
# DL 210/2004 (EUROMILHÕES), DL 170/2005 (fuel price panels), DL 70/2007 (sales with price reduction)

## Articles formalized
* DL 269/1998 [anexo] art. 1 (15 / 20 days to contest), art. 3 (hearing within 30 days; 3 / 5 witnesses,
  at most 3 per fact), art. 4 (no adjournment for absence; 30 days; single expert; who questions witnesses),
  art. 12 (notification of the injunção: 5 / 15 days, amount, route after a failed postal notification),
  art. 13 (content of the notification: 5 % interest from the executory formula, multa of twice the taxa),
  art. 19 (multa of half a UC for non-electronic filing by a lawyer).
* DL 184/2004 [decreto] art. 26 (substitution of the chefe de serviços), art. 33 (grade 0–20; certificate barred
  below 10 or below 80 % attendance), art. 44 (labour regime; three-year restricted recruitment), art. 46
  (transitional period of at most three years), art. 49 (remuneratory effects of the transition, 2000–2004).
* DL 210/2004 [corpo] art. 8 (50 % to prizes, two 1 % funds with ceilings), art. 11 (offences), art. 12 (coimas),
  art. 13 (accessory sanctions).
* DL 170/2005 [corpo] art. 10 (despacho within 90 days of publication), art. 13 (coimas, halved for negligence).
* DL 70/2007 [corpo] art. 3 (definitions), art. 5 (reference price), art. 5-A (real comparison), art. 8
  (substitution of the product), art. 10 (saldos), art. 13 (liquidação), art. 19 (entry into force).

## Modelling choices and readings
* Money in cents. The alçada of the 1.ª instância, the UC, the taxa de justiça and the escalão-1 pay are
  parameters. "não exceder a alçada" is `valor ≤ alcada` throughout DL 269/98.
* Day periods whose counting regime is not given in the batch (DL 269/98 art. 3, 4, 12) take an abstract
  `endOf start n` function, so any regime (CPC 138.º, calendar days) can be plugged in; days are day numbers
  (`Date.toDays`). Years are calendar months (`Law.Prazos.addMonths`).
* DL 184/2004 has no entry-into-force article in the DB; its entry date `entry` is a parameter.
* DL 210/2004 art. 12 frames are kept in thirds of a cent (n.º 5 divides by three), DL 170/2005 art. 13 in halves.
  Art. 12 n.º 1: "nem superior ao triplo …, quando mais elevado que aquele limite, até ao máximo de …" is read as
  maximum = min(cap, max(minimum, 3 × value)); n.º 2, which lacks the proviso, as min(cap, 3 × value).
* DL 210/2004 art. 8 n.º 3: a deduction of 1 % runs while the fund is below its ceiling and is capped by what is
  missing; a) "montante máximo" and b) "montante permanente" are both modelled as a ceiling that is refilled.
* DL 70/2007: price histories are lists, newest first, `none` for a day the product was not on sale.
  art. 5 n.º 6 "últimos 15 dias consecutivos em que o produto esteve à venda": reading A = the last 15 days on which
  it was on sale (`refPerishableA`), reading B = the last 15 calendar days (`refPerishableB`).
  "a quatro semanas da expiração" = at most 28 days to expiry. Advance notices in working days (art. 10 n.º 5,
  art. 13 n.º 2) are counted with the declaration day (reading A) or without it (reading B), start day excluded.
  art. 8 c) "pelo menos nos primeiros cinco dias úteis" is read as a minimum window the merchant's offer must cover
  (`substitutionOk`); the strict 5-day reading is `substitutionOkStrict`.
* art. 10 n.º 2 "adquiridos e recepcionados … pela primeira vez ou no mês anterior": reading A = first received
  in the previous month; reading B = first received at all, or received in the previous month.

## Findings
* `g3_empty_iff`, `g3_negl_empty`: depends on the reading. DL 210/2004 art. 12 n.º 3 punishes the
  participation offences (art. 11 n.º 1 e), f)) with a «coima não inferior a (euro) 75 ou ao dobro
  do valor da aposta, quando mais elevado do que aquele valor, até ao limite máximo de (euro) 250».
  - If the 250 € ceiling applies only to the maximum, for a bet above 125 € the minimum exceeds the
    maximum and no coima fits. Negligence (n.º 5) divides both ends by three and keeps the frame
    empty (`g3_negl_empty`).
  - If the 250 € ceiling applies also to double the bet, the coima for a bet above 125 € is 250 €,
    or a third of that for negligence. No defect. No theorem encodes this reading.
* `g2_empty_iff`: depends on the reading. Art. 12 n.º 2 (offences c), d)) sets a fixed minimum
  (1 000 € / 2 500 €) and a maximum «até ao triplo do presumível valor total das operações
  referidas», without the proviso «quando mais elevado que aquele limite» used in n.º 1.
  - If the triple is the maximum in every case (the contrast with n.º 1 supports it), when the value
    of the operations is below one third of the minimum the frame is empty.
  - If the fixed minimum always holds, the coima in that case is the minimum. No defect. No theorem
    encodes this reading.

## Observations (not claimed as errors)
* `n5_idle_small`: DL 269/98 art. 3 n.º 5 (at most 3 witnesses per fact) never binds in actions up to the alçada,
  where n.º 4 already caps the witnesses at 3.
* `perishable_window_longer`: under reading A of DL 70/2007 art. 5 n.º 6, the "shorter" 15-day window for
  perishables can reach further back than the general 30-day window when the product is sold intermittently,
  and pick up a lower price.
* `stacked_interest`: DL 269/98 art. 13 n.º 1 d) announces late-payment interest from the filing and 5 % a year from
  the executory formula; after that date both accrue.
* DL 184/2004 art. 49 b) defers "o direito à totalidade da remuneração" to 2001-01-01 for raises above 10 points but
  does not say what is due during 2000. Art. 26: ties in "mais elevada categoria" are not resolved (first wins).
* DL 184/2004 art. 44 n.º 2 covers staff admitted from the entry into force and funcionários at that date; other
  staff in service before then are not mentioned.
* DL 269/98 art. 13 n.º 1 e) ends with a stray accent («acção declarativa.´»): DB/source artefact.

## Left out
* DL 269/98 art. 1 n.ºs 1, 3, 4; art. 3 n.ºs 1, 3; art. 4 n.ºs 1, 6, 7; art. 12 n.ºs 2, 6, 10; art. 13 n.º 1 a)–c),
  n.º 2 (contents of documents and references to the CPC / Código Civil).
* DL 184/2004 art. 26 n.º 4 and art. 44 n.ºs 3–6 (references and competence).
* DL 210/2004 art. 8 n.º 4, art. 12 n.º 4 (the measure of the coima within the frame).
* DL 70/2007 art. 5 n.º 5 (burden of proof); art. 10 n.º 5 a)–d), art. 13 n.º 2 a)–e) (contents of declarations).
-/

namespace Law.Acts.Varios.P1834
open Law Law.Date
open Law.Prazos (Cal addC addMonths addC_mono_k)

/-! ## DL 269/98, annex: summary action -/

/-- Source: DL 269/1998 [anexo] art. 1 n.º 2 (vigor 2005-09-15): days to contest, 15 if the value does not exceed
the alçada of the 1.ª instância, 20 otherwise. -/
def prazoContestar (valor alcada : Cents) : Nat := if valor ≤ alcada then 15 else 20

/-- Source: DL 269/1998 [anexo] art. 3 n.º 2 (vigor 2005-09-15): the hearing takes place within 30 days of `ini`
(the end of the pleadings, an input), under the counting regime `endOf`. -/
def audienciaNoPrazo (endOf : Nat → Nat → Nat) (ini dia : Nat) : Bool :=
  decide (ini ≤ dia) && decide (dia ≤ endOf ini 30)

/-- Source: DL 269/1998 [anexo] art. 3 n.º 2 (vigor 2005-09-15): CPC 155.º n.ºs 1–3 (scheduling of hearings)
does not apply to actions up to the alçada. -/
def cpc155Aplica (valor alcada : Cents) : Bool := decide (alcada < valor)

/-- Source: DL 269/1998 [anexo] art. 3 n.º 4 (vigor 2005-09-15): witnesses each party may present: 3 up to the
alçada, 5 above. -/
def maxTestemunhas (valor alcada : Cents) : Nat := if valor ≤ alcada then 3 else 5

/-- Source: DL 269/1998 [anexo] art. 3 n.ºs 4–5 (vigor 2005-09-15): a party's witnesses are admissible when the
total does not exceed the n.º 4 ceiling and, on each fact, at most 3 are produced not counting those who declared
knowing nothing. `perFact` lists, per fact, (produced, declared knowing nothing). -/
def testemunhasOk (valor alcada : Cents) (total : Nat) (perFact : List (Nat × Nat)) : Bool :=
  decide (total ≤ maxTestemunhas valor alcada) && perFact.all (fun p => p.1 - p.2 ≤ 3)

/-- When at most 3 witnesses are presented (actions up to the alçada), the per-fact limit of n.º 5 never bites. -/
theorem n5_idle_small (valor alcada : Cents) (h : valor ≤ alcada) (total : Nat)
    (perFact : List (Nat × Nat)) (hf : ∀ p ∈ perFact, p.1 ≤ total) :
    testemunhasOk valor alcada total perFact = decide (total ≤ 3) := by
  unfold testemunhasOk maxTestemunhas
  simp only [h, if_true]
  by_cases ht : total ≤ 3
  · simp only [ht, decide_true, Bool.true_and, List.all_eq_true, decide_eq_true_eq]
    intro p hp; have := hf p hp; omega
  · simp [ht]

/-- Who is absent from the hearing. -/
inductive Faltoso | parte | mandatario
  deriving DecidableEq, Repr

/-- Source: DL 269/1998 [anexo] art. 4 n.ºs 2–3 (vigor 2005-09-15): may the absence (even justified) lead to an
adjournment? Never for a party; for a mandatário only above the alçada, and never a second time. -/
def adiamentoPorFalta (valor alcada : Cents) (quem : Faltoso) (jaAdiada : Bool) : Bool :=
  match quem with
  | .parte => false
  | .mandatario => decide (alcada < valor) && !jaAdiada

/-- Source: DL 269/1998 [anexo] art. 4 n.º 3 (vigor 2005-09-15): above the alçada, an adjourned hearing takes place
in one of the 30 following days (`endOf` = counting regime). -/
def adiadaNoPrazo (endOf : Nat → Nat → Nat) (adiamento dia : Nat) : Bool :=
  decide (adiamento < dia) && decide (dia ≤ endOf adiamento 30)

/-- Source: DL 269/1998 [anexo] art. 4 n.º 4 (vigor 2005-09-15): up to the alçada, the judge questions the
witnesses when no mandatário was appointed or the mandatário is absent. -/
def juizInquire (valor alcada : Cents) (mandatarioConstituido mandatarioPresente : Bool) : Bool :=
  decide (valor ≤ alcada) && (!mandatarioConstituido || !mandatarioPresente)

/-- Source: DL 269/1998 [anexo] art. 4 n.º 5 (vigor 2005-09-15): after a suspension for an indispensable diligence
the trial ends within 30 days of the suspension; expert evidence by one expert only. -/
def diligenciaOk (endOf : Nat → Nat → Nat) (suspensao fim peritos : Nat) : Bool :=
  decide (fim ≤ endOf suspensao 30) && decide (peritos ≤ 1)

/-- Up to the alçada no absence ever adjourns the hearing. -/
theorem sem_adiamento_pequenas (valor alcada : Cents) (h : valor ≤ alcada) (q : Faltoso) (j : Bool) :
    adiamentoPorFalta valor alcada q j = false := by
  unfold Cents at *
  have h' : ¬ alcada < valor := by omega
  cases q <;> simp [adiamentoPorFalta, h']

/-! ## DL 269/98, annex: injunção -/

/-- Source: DL 269/1998 [anexo] art. 12 n.º 1 (vigor 2005-09-15): amount the requerido is notified to pay — the sum
claimed plus the taxa de justiça paid by the requerente. -/
def quantiaNotificada (pedido taxa : Cents) : Cents := pedido + taxa

/-- Source: DL 269/1998 [anexo] art. 12 n.º 1 (vigor 2005-09-15): the secretary notifies within 5 days of `ini`;
the requerido pays or opposes within 15 days of the notification (`endOf` = counting regime). -/
def notificacaoNoPrazo (endOf : Nat → Nat → Nat) (ini notif : Nat) : Bool :=
  decide (ini ≤ notif) && decide (notif ≤ endOf ini 5)
/-- Source: DL 269/1998 [anexo] art. 12 n.º 1 (vigor 2005-09-15): payment or opposition is timely when done within
15 days of the notification. -/
def respostaTempestiva (endOf : Nat → Nat → Nat) (notif dia : Nat) : Bool :=
  decide (notif ≤ dia) && decide (dia ≤ endOf notif 15)

/-- Steps of the notification. Addresses are abstract numbers. -/
inductive Passo
  | cartaRegistada                 -- n.º 1
  | agente                         -- n.º 8 solicitador de execução / mandatário
  | postalSimples (locais : List Nat)  -- n.ºs 4–5
  | secretariaDecide               -- n.º 7
  deriving DecidableEq, Repr

/-- Source: DL 269/1998 [anexo] art. 12 n.ºs 1 and 8 (vigor 2005-09-15): first route — registered letter, unless the
requerente asks for a solicitador de execução or mandatário. -/
def primeiroPasso (pedeAgente : Bool) : Passo := if pedeAgente then .agente else .cartaRegistada

/-- Source: DL 269/1998 [anexo] art. 12 n.ºs 3–5, 7 and 9 (vigor 2005-09-15): after a failed first route the
secretariat queries the four databases (`bd`: one optional address each). If every one gives the address used,
simple post there (n.º 4); otherwise simple post to each address found (n.º 5); none found: n.º 7. A failed agent
notification goes the same way (n.º 9). -/
def aposFalha (usado : Nat) (bd : List (Option Nat)) : Passo :=
  if bd.all (· == some usado) && !bd.isEmpty then .postalSimples [usado]
  else
    let found := (bd.filterMap id).eraseDups
    if found.isEmpty then .secretariaDecide else .postalSimples found

/-- Source: DL 269/1998 [anexo] art. 13 n.º 1 d) (vigor 2020-01-01): annual interest of 5 % running from the date of
the executory formula, in units of 10⁻⁵ cent per year. -/
def juros5Anual (divida : Cents) : Int := scaled divida 5000

/-- Source: DL 269/1998 [anexo] art. 13 n.º 1 d) (vigor 2020-01-01): which interest runs on day `dia` — late-payment
interest from the filing, and 5 % from the executory formula (both literal, cumulative). -/
def jurosEmCurso (apresentacao formula dia : Nat) : Bool × Bool :=
  (decide (apresentacao ≤ dia), decide (formula ≤ dia))

theorem stacked_interest (a f d : Nat) (h1 : a ≤ f) (h2 : f ≤ d) : jurosEmCurso a f d = (true, true) := by
  simp [jurosEmCurso]; omega

/-- Source: DL 269/1998 [anexo] art. 13 n.º 1 e) (vigor 2020-01-01): multa for an opposition whose lack of ground the
requerido could not ignore: twice the taxa de justiça of the declarative action. -/
def multaOposicao (naoDeviaIgnorar : Bool) (taxaDeclarativa : Cents) : Cents :=
  if naoDeviaIgnorar then 2 * taxaDeclarativa else 0

/-- Source: DL 269/1998 [anexo] art. 19 n.ºs 1–2 (vigor 1900-01-01): a requerente represented by a lawyer or
solicitor who files other than electronically pays half a UC at once, unless justo impedimento is alleged and proved.
Returned doubled (= UC) to stay exact. -/
def multaEntrega2x (representado electronico justoImpedimento : Bool) (uc : Cents) : Cents :=
  if representado && !electronico && !justoImpedimento then uc else 0

/-! ## DL 184/2004: non-teaching staff -/

/-- Source: DL 184/2004 [decreto] art. 26 n.º 1 (vigor 2007-07-20): substitution opens when no chefe de serviços is
assigned, or the assigned one is foreseen absent or impeded for more than 30 days. -/
def substituicaoAbre (afecto : Bool) (ausenciaPrevista : Nat) : Bool :=
  !afecto || decide (30 < ausenciaPrevista)

/-- Source: DL 184/2004 [decreto] art. 26 n.º 1 (vigor 2007-07-20): the substitute is the assistente de
administração escolar of the highest category in functions (`(id, category)`, higher = more elevated; first on ties). -/
def substituto : List (Nat × Nat) → Option (Nat × Nat)
  | [] => none
  | c :: cs => match substituto cs with
    | none => some c
    | some b => if b.2 > c.2 then some b else some c

/-- Source: DL 184/2004 [decreto] art. 26 n.ºs 2–3 (vigor 2007-07-20): on vacancy, substitution runs in successive
six-month periods; the end of period `k` (from 1) counted from `ini`; two periods signal the need for a concurso. -/
def fimPeriodo (ini : Date) (k : Nat) : Date := addMonths ini (6 * k)
/-- Source: DL 184/2004 [decreto] art. 26 n.º 3 (vigor 2007-07-20): indicator of the need to open a concurso. -/
def indicadorConcurso (periodos : Nat) : Bool := decide (2 ≤ periodos)

/-- Source: DL 184/2004 [decreto] art. 26 n.ºs 5–6 (vigor 2007-07-20): pay in substitution — escalão 1 of the
category of the substituted; for the encarregado de coordenação, the art. 16 n.º 3 supplement (parameter). -/
def vencimentoSubstituicao (encarregado : Bool) (escalao1 adicional : Cents) : Cents :=
  if encarregado then adicional else escalao1

/-- Training actions of art. 33 n.º 1. -/
inductive Formacao | chefeServicos | assistenteInicial | auxiliarNivel2 | continua | outra
  deriving DecidableEq, Repr

/-- Source: DL 184/2004 [decreto] art. 33 n.º 1 (vigor 1900-01-01): actions with compulsory tests (for continuous
training, `organizadaN5` = organised under art. 30 n.º 5). -/
def comProvas (f : Formacao) (organizadaN5 : Bool) : Bool :=
  match f with
  | .continua => organizadaN5
  | .outra => false
  | _ => true

/-- Source: DL 184/2004 [decreto] art. 33 n.ºs 2, 5–6 (vigor 1900-01-01): a certificate may be issued when the
frequency/aproveitamento conditions are met, the grade (0–20) is at least 10 for tested actions, and attendance is at
least 80 % of the hours. -/
def certificadoPossivel (provas condicoes : Bool) (nota horasFreq horasTotal : Nat) : Bool :=
  condicoes && decide (nota ≤ 20) && (!provas || decide (10 ≤ nota)) && decide (80 * horasTotal ≤ 100 * horasFreq)

/-- Labour regime of non-teaching staff. -/
inductive Regime | contratoTermo | contratoIndividual | funcaoPublica
  deriving DecidableEq, Repr

/-- Source: DL 184/2004 [decreto] art. 44 n.ºs 1–2 (vigor 1900-01-01): temporary needs → fixed-term contract;
definitive admission from the entry into force → contrato individual de trabalho; funcionário at that date →
função pública. `none` = not covered. -/
def regime44 (entry admissao : Date) (temporario funcionarioNaEntrada : Bool) : Option Regime :=
  if temporario then some .contratoTermo
  else if funcionarioNaEntrada then some .funcaoPublica
  else if entry ≤ admissao then some .contratoIndividual
  else none

/-- Source: DL 184/2004 [decreto] art. 44 n.º 7 (vigor 1900-01-01): during three years from the entry into force,
selection procedures opened under n.º 5 admit only DL 344/99 agents in functions at the opening with at least four
years (48 months) of service under contrato administrativo de provimento; curricular evaluation only. -/
def admissivel44 (entry abertura : Date) (agente344 emFuncoes : Bool) (mesesCAP : Nat) : Bool :=
  if entry ≤ abertura && abertura < addMonths entry 36 then agente344 && emFuncoes && decide (48 ≤ mesesCAP)
  else true

/-- Source: DL 184/2004 [decreto] art. 44 n.º 8 (vigor 1900-01-01): service under CAP counts for seniority in the
category when the contract is in an identical category. -/
def antiguidadeCategoria (mesesCAP mesesContrato : Nat) (mesmaCategoria : Bool) : Nat :=
  mesesContrato + if mesmaCategoria then mesesCAP else 0

/-- Source: DL 184/2004 [decreto] art. 46 n.ºs 1–2 (vigor 1900-01-01): the first provimento in the concelho staff
plans is at the end of a transitional period of at most three years from the entry into force. -/
def fimTransitorioOk (entry fim : Date) : Bool := decide (entry ≤ fim) && decide (fim ≤ addMonths entry 36)

/-- Source: DL 184/2004 [decreto] art. 49 a)–b) (vigor 1900-01-01): remuneratory effects from 2000-01-01; when the
transition gives a raise of more than 10 index points, full pay is due only from 2001-01-01. -/
def totalidadeDesde (impulso : Nat) : Date := if 10 < impulso then ⟨2001, 1, 1⟩ else ⟨2000, 1, 1⟩

/-- Source: DL 184/2004 [decreto] art. 49 c)–d) (vigor 1900-01-01): index scale of the cozinheiro career in force on
a date: annex V (2000), the yearly amendments of DL 77/2001, 23/2002, 54/2003 (2001–2003), annex I from 2004. -/
def escalaCozinheiro (d : Date) : String :=
  if d.y ≥ 2004 then "anexo I" else if d.y ≥ 2001 then "alteracoes anuais" else if d.y = 2000 then "anexo V"
  else "anterior"

/-! ## DL 210/2004: EUROMILHÕES -/

/-- Source: DL 210/2004 [corpo] art. 8 n.º 2 (vigor 2025-08-14): 50 % of the revenue to prizes (10⁻⁵ cent). -/
def premios (receita : Cents) : Int := scaled receita 50000

/-- Source: DL 210/2004 [corpo] art. 8 n.º 3 a) (vigor 2025-08-14): ceiling of the fund for prizes on upheld claims,
75 000 000 €. -/
def tetoReclamacoes : Cents := 7500000000
/-- Source: DL 210/2004 [corpo] art. 8 n.º 3 b) (vigor 2025-08-14): permanent amount of the equipment fund,
20 000 000 €. -/
def tetoEquipamento : Cents := 2000000000

/-- Source: DL 210/2004 [corpo] art. 8 n.º 3 a)–b) (vigor 2025-08-14): deduction of 1 % of the revenue to a fund,
until it reaches its ceiling (10⁻⁵ cent). -/
def deducaoFundo (receita fundo teto : Cents) : Int :=
  if teto ≤ fundo then 0 else min (scaled receita 1000) ((teto - fundo) * 100000)

/-- Prizes and the two funds never take more than 52 % of the revenue. -/
theorem afetacao_max (r f1 f2 : Cents) (hr : 0 ≤ r) :
    premios r + deducaoFundo r f1 tetoReclamacoes + deducaoFundo r f2 tetoEquipamento ≤ scaled r 52000 := by
  unfold Cents at *
  unfold premios deducaoFundo scaled
  split <;> split <;> omega

/-- Offences of art. 11 n.º 1. -/
inductive Infracao | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: DL 210/2004 [corpo] art. 11 n.º 1 b) (vigor 2011-03-25): a promotional draw on the EUROMILHÕES results is an
offence only if the prize exceeds 25 € (cents). -/
def sorteioPromocionalPunivel (premio : Cents) (sobreEuromilhoes : Bool) : Bool :=
  sobreEuromilhoes && decide (2500 < premio)

/-- Source: DL 210/2004 [corpo] art. 11 n.ºs 1–2 (vigor 2011-03-25): an act of type `i` is punishable when consummated
or attempted, intentional or negligent (negligence lowers the frame, art. 12 n.º 5). -/
def punivel (_i : Infracao) (consumada tentativa : Bool) (_negligente : Bool) : Bool := consumada || tentativa

/-- A coima frame (units given at each use). -/
structure Frame where
  lo : Int
  hi : Int
  deriving DecidableEq, Repr

/-- Empty frame: no lawful amount. -/
def Frame.vazio (fr : Frame) : Prop := fr.hi < fr.lo

/-- Source: DL 210/2004 [corpo] art. 12 n.ºs 1–3 (vigor 2011-03-25): frame in cents for offence `i`, legal person
`coletiva`, presumed value `v` (amount raised, or total of operations) and bet `aposta`. -/
def frame12 (i : Infracao) (coletiva : Bool) (v aposta : Cents) : Frame :=
  match i with
  | .a | .b =>
    let lo := if coletiva then 200000 else 50000
    let cap := if coletiva then 4489000 else 374000
    ⟨lo, min cap (max lo (3 * v))⟩
  | .c | .d =>
    let lo := if coletiva then 250000 else 100000
    let cap := if coletiva then 4489000 else 374000
    ⟨lo, min cap (3 * v)⟩
  | .e | .f => ⟨max 7500 (2 * aposta), 25000⟩

/-- Source: DL 210/2004 [corpo] art. 12 n.º 5 (vigor 2011-03-25): frame in thirds of a cent; negligence divides both
ends by three. -/
def frame12Tercos (i : Infracao) (coletiva negligente : Bool) (v aposta : Cents) : Frame :=
  let fr := frame12 i coletiva v aposta
  if negligente then fr else ⟨3 * fr.lo, 3 * fr.hi⟩

theorem g1_nonempty (i : Infracao) (hi : i = .a ∨ i = .b) (col : Bool) (v ap : Cents) :
    ¬ (frame12 i col v ap).vazio := by
  unfold Cents at *
  rcases hi with rfl | rfl <;> cases col <;> simp [frame12, Frame.vazio] <;> omega

/-- Finding that depends on the reading: offences c), d). If the triple of art. 12 n.º 2 is the
maximum in every case, the frame is empty exactly when three times the value is below the minimum.
If the minimum always holds, there is no defect. -/
theorem g2_empty_iff (i : Infracao) (hi : i = .c ∨ i = .d) (col : Bool) (v ap : Cents) :
    (frame12 i col v ap).vazio ↔ 3 * v < (if col then 250000 else 100000) := by
  unfold Cents at *
  rcases hi with rfl | rfl <;> cases col <;> simp [frame12, Frame.vazio] <;> omega

/-- Finding that depends on the reading: offences e), f). If the 250 € ceiling of art. 12 n.º 3
applies only to the maximum, the frame is empty exactly for bets above 125 €. If it applies also to
double the bet, there is no defect. -/
theorem g3_empty_iff (i : Infracao) (hi : i = .e ∨ i = .f) (col : Bool) (v ap : Cents) :
    (frame12 i col v ap).vazio ↔ 12500 < ap := by
  unfold Cents at *
  rcases hi with rfl | rfl <;> simp [frame12, Frame.vazio] <;> omega

theorem g3_negl_empty (col negl : Bool) (v ap : Cents) (h : 12500 < ap) :
    (frame12Tercos .e col negl v ap).vazio := by
  unfold Cents at *
  cases negl <;> simp [frame12Tercos, frame12, Frame.vazio] <;> omega

/-- Accessory sanctions of art. 13 n.º 1. -/
inductive Acessoria
  | perda
  | encerramento (sujeitoLicenca : Bool)
  | interdicao (meses : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 210/2004 [corpo] art. 13 n.º 1 (vigor 2011-03-25): an accessory sanction is admissible — closure only
of an establishment subject to authorisation or licensing; interdiction for at most two years (24 months). -/
def acessoriaValida : Acessoria → Bool
  | .perda => true
  | .encerramento s => s
  | .interdicao m => decide (m ≤ 24)

/-- Source: DL 210/2004 [corpo] art. 13 n.ºs 1 a), 2 (vigor 2011-03-25): value forfeited — seized goods plus the
prizes of seized winning tickets, which are collected. -/
def valorPerdido (bens premiosTitulos : Cents) : Cents := bens + premiosTitulos

/-! ## DL 170/2005: fuel price panels -/

/-- Source: DL 170/2005 [corpo] art. 10 (vigor 1900-01-01): the despacho approving the panel model is due within 90
days of publication (2005-10-10, DB header). -/
def prazoDespacho : Date := addDays ⟨2005, 10, 10⟩ 90

theorem prazoDespacho_eq : prazoDespacho = ⟨2006, 1, 8⟩ := by decide

/-- Source: DL 170/2005 [corpo] art. 13 n.ºs 1–2 (vigor 2008-11-07): coima frame in half-cents; 250–3 000 € for a
natural person, 2 500–30 000 € for a legal person; negligence halves both ends. -/
def frame170 (coletiva negligente : Bool) : Frame :=
  let fr : Frame := if coletiva then ⟨250000, 3000000⟩ else ⟨25000, 300000⟩
  if negligente then fr else ⟨2 * fr.lo, 2 * fr.hi⟩

/-! ## DL 70/2007: sales with price reduction -/

/-- Minimum of a list. -/
def minOpt : List Nat → Option Nat
  | [] => none
  | x :: xs => some (match minOpt xs with | none => x | some m => min x m)

/-- Source: DL 70/2007 [corpo] art. 3 n.º 2 a) (vigor 2022-05-28): lowest price practised in the 30 consecutive days
before the reduction (`h` newest first, `none` = not sold). -/
def precoMaisBaixo30 (h : List (Option Nat)) : Option Nat := minOpt ((h.take 30).filterMap id)

/-- Source: DL 70/2007 [corpo] art. 3 n.º 2 c) (vigor 2022-05-28): perishable agricultural / food product — may become
unfit for sale within 30 days of harvest, production or processing. -/
def perecivel (alimentar : Bool) (diasAteImproprio : Nat) : Bool := alimentar && decide (diasAteImproprio ≤ 30)

/-- Modalities of art. 3 n.º 1. -/
inductive Modalidade | saldos | promocao | liquidacao
  deriving DecidableEq, Repr

/-- Source: DL 70/2007 [corpo] art. 3 n.º 1 (vigor 2022-05-28): does a sale fall in modality `m`? `ref` = lowest
price previously practised, `futuro` = price after the reduction (new products), `vantagem` = better conditions,
`escoamento` = aim of clearing stock, `excecional`/`interrupcao` = exceptional sale due to interruption. -/
def enquadra (m : Modalidade) (preco ref futuro : Nat) (novo vantagem escoamento excecional interrupcao : Bool) :
    Bool :=
  match m with
  | .saldos => decide (preco < ref) && escoamento
  | .promocao => if novo then decide (preco < futuro) || vantagem else decide (preco < ref) || vantagem
  | .liquidacao => excecional && interrupcao && escoamento

/-- Source: DL 70/2007 [corpo] art. 3 n.ºs 3–4 (vigor 2022-05-28): a price-reduction practice is lawful only in one of
the three modalities. -/
def reducaoPermitida (preco ref futuro : Nat) (novo vantagem escoamento excecional interrupcao : Bool) : Bool :=
  [Modalidade.saldos, .promocao, .liquidacao].any
    (fun m => enquadra m preco ref futuro novo vantagem escoamento excecional interrupcao)

/-- Source: DL 70/2007 [corpo] art. 5 n.º 6 (vigor 2022-05-28), reading A: lowest price over the last 15 days on which
the product was on sale (or all of them, if fewer). -/
def refPerecivelA (h : List (Option Nat)) : Option Nat := minOpt ((h.filterMap id).take 15)
/-- Source: DL 70/2007 [corpo] art. 5 n.º 6 (vigor 2022-05-28), reading B: lowest price over the last 15 calendar
days. -/
def refPerecivelB (h : List (Option Nat)) : Option Nat := minOpt ((h.take 15).filterMap id)

/-- Source: DL 70/2007 [corpo] art. 5 n.ºs 1 and 6 (vigor 2022-05-28): reference price — the 15-day rule for
perishables or products at most four weeks (28 days) from expiry, the 30-day rule otherwise (reading A of n.º 6). -/
def precoReferencia (perec : Bool) (diasAteValidade : Nat) (h : List (Option Nat)) : Option Nat :=
  if perec || decide (diasAteValidade ≤ 28) then refPerecivelA h else precoMaisBaixo30 h

/-- Source: DL 70/2007 [corpo] art. 5 n.º 1 and art. 3 n.º 2 b) (vigor 2022-05-28): the announced reduction
(`pct`, milli-percent) is real: the price is below the reference and the announced percentage does not exceed the
actual reduction relative to the reference. -/
def reducaoReal (ref preco pct : Nat) : Bool :=
  decide (preco < ref) && decide (pct * ref ≤ (ref - preco) * 100000)

/-- Source: DL 70/2007 [corpo] art. 5 n.ºs 3–4 (vigor 2022-05-28): the ban on sales at a loss (DL 166/2013) binds
promotions, not saldos or liquidações. -/
def vendaComPrejuizoAplica (m : Modalidade) : Bool := m == .promocao

/-- Intermittent sales: under reading A, the perishable window reaches back beyond 30 days and finds a lower price. -/
theorem perishable_window_longer :
    let h : List (Option Nat) := (List.replicate 15 [some 100, none, none]).flatten ++ [some 50]
    refPerecivelA h = some 100 ∧ precoMaisBaixo30 h = some 100 ∧
    refPerecivelA ((List.replicate 13 [some 100, none, none]).flatten ++ [some 50]) = some 50 ∧
    precoMaisBaixo30 ((List.replicate 13 [some 100, none, none]).flatten ++ [some 50]) = some 100 := by
  decide

/-- Source: DL 70/2007 [corpo] art. 5-A n.º 1 (vigor 2022-05-28): the comparison uses the same unit of measure and
products in the same condition (no pack vs unit comparison). -/
def comparacaoClara (unidadeVenda unidadeRef : Nat) (mesmaCondicao : Bool) : Bool :=
  decide (unidadeVenda = unidadeRef) && mesmaCondicao

/-- Source: DL 70/2007 [corpo] art. 5-A n.º 2 (vigor 2022-05-28): for a product new on the market whose later price
was announced, the operator must show it was practised for a reasonable period (judgment) within the three months
following the promotion. -/
def precoFuturoDemonstrado (novo anunciado : Bool) (fimPromo : Date) (diasPraticados : List Date)
    (periodoRazoavel : Bool) : Bool :=
  !(novo && anunciado) ||
    (periodoRazoavel && diasPraticados.all (fun d => decide (fimPromo < d) && decide (d ≤ addMonths fimPromo 3)))

/-- Source: DL 70/2007 [corpo] art. 8 (vigor 2022-05-28): substitution by agreement, whatever the reason, if the product
is in its purchase condition, the receipt states that substitution is possible, and the request falls within the
merchant's window of `k` working days from purchase, `k` at least five (day numbers, calendar `C`). -/
def substitutionOk (C : Cal) (acordo conservado comprovativo : Bool) (k compra pedido : Nat) : Bool :=
  acordo && conservado && comprovativo && decide (5 ≤ k) && decide (pedido ≤ addC C.biz compra k)

/-- Strict reading of art. 8 c): exactly the first five working days. -/
def substitutionOkStrict (C : Cal) (acordo conservado comprovativo : Bool) (compra pedido : Nat) : Bool :=
  acordo && conservado && comprovativo && decide (pedido ≤ addC C.biz compra 5)

theorem strict_within_minimum (C : Cal) (a c p : Bool) (compra pedido k : Nat) (hk : 5 ≤ k)
    (h : substitutionOkStrict C a c p compra pedido = true) : substitutionOk C a c p k compra pedido = true := by
  simp only [substitutionOkStrict, substitutionOk, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨⟨h.1, hk⟩, Nat.le_trans h.2 (addC_mono_k C.biz compra hk)⟩

/-- Working days of calendar `C` in `[a, b)`. -/
def countBiz (C : Cal) (a b : Nat) : Nat := ((List.range (b - a)).filter (fun i => C.biz (a + i))).length

/-- Source: DL 70/2007 [corpo] art. 10 n.º 1 (vigor 1900-01-01): saldo periods of a year (inclusive day numbers) total
at most 124 days. -/
def saldosDiasOk (periodos : List (Nat × Nat)) : Bool :=
  decide ((periodos.map (fun p => p.2 + 1 - p.1)).sum ≤ 124)

/-- Source: DL 70/2007 [corpo] art. 10 n.º 2 (vigor 1900-01-01): goods presumed bought for the saldos, reading A
(first received in the month before the period). -/
def presumidoA (primeiraRececaoNoMesAnterior : Bool) (_rececaoNoMesAnterior : Bool) : Bool :=
  primeiraRececaoNoMesAnterior
/-- Source: DL 70/2007 [corpo] art. 10 n.º 2 (vigor 1900-01-01): reading B (first received at all, or received in
the month before). -/
def presumidoB (primeiraRececao rececaoNoMesAnterior : Bool) : Bool := primeiraRececao || rececaoNoMesAnterior

/-- Source: DL 70/2007 [corpo] art. 10 n.º 5 (vigor 1900-01-01): declaration to ASAE at least five working days before
the saldos start (`incluiDecl` = the declaration day counts; the start day never does). -/
def declSaldosOk (C : Cal) (incluiDecl : Bool) (decl inicio : Nat) : Bool :=
  decide (5 ≤ countBiz C (if incluiDecl then decl else decl + 1) inicio)

/-- Source: DL 70/2007 [corpo] art. 13 n.º 2 (vigor 1900-01-01): liquidation declaration at least 15 working days
before the start; the liquidation lasts at most 90 days (inclusive). -/
def liquidacaoOk (C : Cal) (incluiDecl : Bool) (decl inicio fim : Nat) : Bool :=
  decide (15 ≤ countBiz C (if incluiDecl then decl else decl + 1) inicio) && decide (inicio ≤ fim) &&
    decide (fim + 1 - inicio ≤ 90)

/-- Source: DL 70/2007 [corpo] art. 13 n.ºs 3–4 (vigor 1900-01-01): the liquidation takes place in the usual
establishment unless impossible (works, loss of possession, other practical or legal reason), in which case the
reasons are communicated to ASAE. -/
def localLiquidacaoOk (noHabitual impossivel comunicou : Bool) : Bool :=
  noHabitual || (impossivel && comunicou)

/-- A weekdays-only calendar for examples. -/
def semFeriados : Cal := ⟨fun _ => false, fun _ => false, fun _ => false⟩

/-- The two counts of the notice differ: declared on Monday 2027-03-01 for saldos on Monday 2027-03-08. -/
theorem decl_readings_differ :
    declSaldosOk semFeriados true (toDays ⟨2027, 3, 1⟩) (toDays ⟨2027, 3, 8⟩) = true ∧
    declSaldosOk semFeriados false (toDays ⟨2027, 3, 1⟩) (toDays ⟨2027, 3, 8⟩) = false := by
  decide

/-- Source: DL 70/2007 [corpo] art. 19 (vigor 1900-01-01): entry into force 30 days after publication (2007-03-26,
DB header). -/
def entradaVigor70 : Date := addDays ⟨2007, 3, 26⟩ 30

theorem entradaVigor70_eq : entradaVigor70 = ⟨2007, 4, 25⟩ := by decide

end Law.Acts.Varios.P1834
