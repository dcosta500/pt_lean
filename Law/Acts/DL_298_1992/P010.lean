import Law.Common
import Law.Prazos.Counting

/-!
# RGICSF (DL 298/1992), Título XI: defence, decision, costs, publication and judicial appeal in coima proceedings

## Articles formalized
219-A (accusation, defence period, witness limits), 222 (content of the decision and of its notification, payment
period), 224 (costs), 227-B (publication on the Banco de Portugal site), 228 (time limit of the appeal, remittal to the
Ministério Público), 228-A (suspensive effect and guarantee).

## Modelling choices and readings
* A day is a day number (`Date.toDays`). "Dias úteis" are Monday to Friday except holidays, counted from the day after
  the trigger (`Law.Prazos.addC C.biz`); theorems hold for every calendar `C` unless they say otherwise.
* For the appeal (228 n.º 1) an end on a day when the petition cannot be handed in moves to the next working day:
  that is art. 60 n.º 2 of DL 433/82, applicable through RGICSF 232. The other periods are not given a transfer rule.
* 219-A n.º 1 does not say what starts the period; it is counted from the notification that fixes it.
* 219-A n.º 3: the witnesses who speak only about the economic situation and conduct are read as part of the total of
  12, and as outside the limit of 3 per infraction because they do not speak about any infraction. A witness may speak
  about several infractions and then counts for each. The list is taken to contain distinct persons.
* 222 n.º 2 is the content of a warning; its alínea a) is also used as the payment rule itself.
* 224 n.º 4: "metade de 1 UC nas primeiras 100 folhas ou fração" is a flat amount for 1 to 100 sheets. Amounts are in
  tenths of UC (the UC is not in the text). There are no costs in the processo sumaríssimo (227-A n.º 9).
  The heads of costs of DL 433/82, 92 to 94, are not included.
* 227-B n.º 5: `fimDivulgacao` follows the letter ("duração superior" = the sanction itself lasts more than five years);
  `fimDivulgacaoMax` is the purposive reading (the later of the two dates).
* 228-A: "não a pode prestar, no todo ou em parte" is read as reducing the guarantee to the part that the appellant can
  give. `efeitoSuspensivoDispensa` is the other reading (any proved inability releases from the whole guarantee).
* 228-A gives a period of "20 dias" with neither its start nor its kind of day, so the last day is an input of
  `efeitoSuspensivo` and the readings are compared in `garantia_corridos_acaba_antes` and the theorems next to it.

## Findings
* 227-B n.º 5: the exception for long accessory sanctions, which can only be meant to keep the information online for
  longer, shortens the period when the sanction began to run before the decision became final
  (`sancao_longa_encurta_divulgacao`, `exemplo_inibicao_seis_anos`). That happens because the inibição of 212 n.º 1 d)
  is "imediatamente exequível" (227 n.º 2: its enforceability ends only with a court decision that
  definitively revokes it), so it can run while the appeal is pending, and the five years only start at finality. Depends on reading "duração
  superior" as the length of the sanction; `leituras_divulgacao` gives the exact cases in which the readings differ.
* 228-A: the period for the guarantee has no starting point. If it were 20 consecutive days from knowledge of the
  decision, it would never end after the 15 working days for appealing when the decision is known on a weekday
  (`garantia_corridos_nunca_depois`), and would end before them in an ordinary week from Tuesday to Friday
  (`garantia_corridos_acaba_antes`). Counted in working days it ends after them (`garantia_uteis_acaba_depois`).
  Depends on the start being the knowledge of the decision; a start at the filing of the appeal avoids the problem.
  Neither 232 nor DL 433/82 supplies a start: 60 n.º 1 of DL 433/82 (suspension on weekends and holidays) speaks only
  of the period for impugnation, and 59 n.º 3 (20 days from knowledge) is the period for the appeal itself.

## Left out
How the notifications are made (217), the place of the court (229), what "extrato" and the form of the petition look
like, and the search-engine technicalities of 227-B n.º 5 beyond the prohibition itself. 222 n.º 1 g) is revoked.
-/

namespace Law.Acts.DL_298_1992.P010

open Law.Prazos

/-- Last day of a period of `n` working days triggered on day `s` (`s` itself excluded). -/
def fimUteis (C : Cal) (s n : Nat) : Nat := addC C.biz s n

/-! ## Art. 219-A — accusation and defence -/

/-- Source: DL 298/1992 [corpo] art. 219-A n.º 1 (vigor 1900-01-01). The accusation is notified when there is
sufficient indication both of the infraction and of who committed it; the result lists who is notified: the arguido
always, and the defensor when there is one. `none` = no accusation is notified. -/
def notificados (indiciosInfracao indiciosAgentes temDefensor : Bool) : Option (List String) :=
  if indiciosInfracao && indiciosAgentes then
    some (if temDefensor then ["arguido", "defensor"] else ["arguido"])
  else none

/-- Source: DL 298/1992 [corpo] art. 219-A n.º 1 (vigor 1900-01-01). "um prazo entre 10 e 30 dias úteis": whether the
number of working days fixed by the Banco de Portugal is lawful. -/
def prazoDefesaLegal (diasUteis : Nat) : Bool := 10 ≤ diasUteis && diasUteis ≤ 30

/-- Source: DL 298/1992 [corpo] art. 219-A n.º 1 (vigor 1900-01-01). Whether a defence presented on day `entrega` is in
time: in writing, and within the period fixed, counted from the notification. -/
def defesaAtempada (C : Cal) (notificacao diasFixados entrega : Nat) (porEscrito : Bool) : Bool :=
  porEscrito && entrega ≤ fimUteis C notificacao diasFixados

/-- Source: DL 298/1992 [corpo] art. 219-A n.º 2 (vigor 1900-01-01). What the act of accusation states. -/
structure Imputacao where
  infrator : Bool
  factosImputados : Bool
  circunstanciasDeTempo : Bool
  circunstanciasDeLugar : Bool
  leiQueProibe : Bool
  leiQuePune : Bool

/-- Source: DL 298/1992 [corpo] art. 219-A n.º 2 (vigor 1900-01-01). Every element is compulsory. -/
def Imputacao.completa (i : Imputacao) : Bool :=
  i.infrator && i.factosImputados && i.circunstanciasDeTempo && i.circunstanciasDeLugar && i.leiQueProibe &&
    i.leiQuePune

/-- A witness named by the arguido: the infractions (by number) on which the witness is to speak, and whether the
arguido singled the witness out as speaking only about economic situation and conduct. -/
structure Testemunha where
  infracoes : List Nat
  discriminada : Bool

/-- Witness who is to speak only about the arguido's "situação económica" and "conduta anterior e posterior". -/
def Testemunha.soConduta (t : Testemunha) : Bool := t.infracoes.isEmpty

/-- Number of witnesses named for infraction `i`. -/
def porInfracao (rol : List Testemunha) (i : Nat) : Nat := rol.countP (fun t => t.infracoes.contains i)

/-- Source: DL 298/1992 [corpo] art. 219-A n.º 3 (vigor 1900-01-01). The three numerical limits: 3 per infraction, 12
in total, 2 speaking only about economic situation and conduct. `infracoes` lists the infractions charged. -/
def dentroDosLimites (infracoes : List Nat) (rol : List Testemunha) : Bool :=
  infracoes.all (fun i => porInfracao rol i ≤ 3) && rol.length ≤ 12 && rol.countP Testemunha.soConduta ≤ 2

/-- The facts on which art. 219-A n.º 4 makes the limits yield. `essencialVerdade` is a judgment ("se afigure essencial
à descoberta da verdade"); exceptional complexity is only an example of it. -/
structure PedidoExcesso where
  requerido : Bool
  fundamentado : Bool
  essencialVerdade : Bool

/-- Source: DL 298/1992 [corpo] art. 219-A n.ºs 3 e 4 (vigor 1900-01-01). Whether the list of witnesses is admissible:
the witnesses on economic situation and conduct must be singled out, and the limits respected unless n.º 4 applies. -/
def rolAdmissivel (infracoes : List Nat) (rol : List Testemunha) (p : PedidoExcesso) : Bool :=
  rol.all (fun t => !t.soConduta || t.discriminada) &&
    (dentroDosLimites infracoes rol || (p.requerido && p.fundamentado && p.essencialVerdade))

/-- Source: DL 298/1992 [corpo] art. 219-A n.º 5 (vigor 1900-01-01). Whether the Banco de Portugal respected the right
to be heard on a further measure of evidence: if taken on its own initiative after the defence was presented, it must
be communicated to the arguido or the defensor with a period to comment. The law fixes no minimum for that period. -/
def diligenciaAdicionalRegular (iniciativaBdP aposDefesa comunicada prazoConcedido : Bool) : Bool :=
  !(iniciativaBdP && aposDefesa) || (comunicada && prazoConcedido)

theorem countP_le_sum (rol : List Testemunha) (infracoes : List Nat)
    (h : ∀ t ∈ rol, t.soConduta = false → ∃ i ∈ infracoes, i ∈ t.infracoes) :
    rol.length ≤ rol.countP Testemunha.soConduta + (infracoes.map (porInfracao rol)).sum := by
  induction rol with
  | nil => simp
  | cons t rol ih =>
    have ih := ih (fun u hu => h u (List.mem_cons_of_mem _ hu))
    have key : ∀ l : List Nat, (l.map (porInfracao (t :: rol))).sum =
        (l.map (porInfracao rol)).sum + l.countP (fun i => t.infracoes.contains i) := by
      intro l
      induction l with
      | nil => simp
      | cons i l il =>
        simp only [List.map_cons, List.sum_cons, List.countP_cons, il]
        simp only [porInfracao, List.countP_cons]
        omega
    rw [key, List.countP_cons, List.length_cons]
    cases hc : t.soConduta with
    | true => simp; omega
    | false =>
      obtain ⟨i, hi, hit⟩ := h t List.mem_cons_self hc
      have : 0 < infracoes.countP (fun i => t.infracoes.contains i) :=
        List.countP_pos_iff.2 ⟨i, hi, by simpa using hit⟩
      simp only [Bool.false_eq_true, if_false]; omega

theorem sum_le_three (rol : List Testemunha) (l : List Nat)
    (h : ∀ i ∈ l, porInfracao rol i ≤ 3) : (l.map (porInfracao rol)).sum ≤ 3 * l.length := by
  induction l with
  | nil => simp
  | cons i l ih =>
    have h1 := h i List.mem_cons_self
    have h2 := ih (fun j hj => h j (List.mem_cons_of_mem _ hj))
    simp only [List.map_cons, List.sum_cons, List.length_cons]; omega

/-- With `n` infractions charged, a list that respects the limits has at most `3 n + 2` witnesses, so the ceiling of 12
only matters from the fourth infraction on. -/
theorem rol_maximo (infracoes : List Nat) (rol : List Testemunha)
    (h : ∀ t ∈ rol, t.soConduta = false → ∃ i ∈ infracoes, i ∈ t.infracoes)
    (hl : dentroDosLimites infracoes rol = true) : rol.length ≤ min 12 (3 * infracoes.length + 2) := by
  simp only [dentroDosLimites, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hl
  obtain ⟨⟨h1, h2⟩, h3⟩ := hl
  have a := countP_le_sum rol infracoes h
  have b := sum_le_three rol infracoes h1
  omega

/-! ## Art. 222 — content of the decision and of its notification -/

/-- Source: DL 298/1992 [corpo] art. 222 n.º 1 (vigor 1900-01-01). What a decision that applies a coima states,
alíneas a) to f) (g) is revoked). -/
structure Decisao where
  /-- a) -/
  identificacaoArguidos : Bool
  /-- b) -/
  descricaoFactos : Bool
  /-- c) -/
  elementosDeProva : Bool
  /-- d) -/
  normasVioladas : Bool
  /-- d) -/
  normasSancionatorias : Bool
  /-- e) -/
  sancoesAplicadas : Bool
  /-- e) the elements that contributed to fixing the sanction. -/
  elementosDeterminacao : Bool
  /-- f) -/
  condenacaoEmCustas : Bool
  /-- f) the person or persons who must pay them. -/
  obrigadosAsCustas : Bool

/-- Source: DL 298/1992 [corpo] art. 222 n.º 1 (vigor 1900-01-01). All the elements are required. -/
def Decisao.completa (d : Decisao) : Bool :=
  d.identificacaoArguidos && d.descricaoFactos && d.elementosDeProva && d.normasVioladas && d.normasSancionatorias &&
    d.sancoesAplicadas && d.elementosDeterminacao && d.condenacaoEmCustas && d.obrigadosAsCustas

/-- Source: DL 298/1992 [corpo] art. 222 n.º 2 (vigor 1900-01-01). What the notification of the decision states. -/
structure NotificacaoDecisao where
  /-- a) payment of the coima in 10 working days after finality, under penalty of coercive collection. -/
  prazoPagamentoCoima : Bool
  /-- a) the same for the costs, "quando for o caso". -/
  prazoPagamentoCustas : Bool
  /-- b) how the conviction can be challenged in court and become enforceable. -/
  termosImpugnacaoEExequibilidade : Bool
  /-- c) the court may decide by hearing or, without opposition of arguido, Ministério Público and Banco de Portugal,
  by simple order. -/
  audienciaOuDespacho : Bool
  /-- d) the prohibition of reformatio in pejus does not apply. -/
  semProibicaoReformatio : Bool

/-- Source: DL 298/1992 [corpo] art. 222 n.º 2 (vigor 1900-01-01). All the warnings are required, the one on costs only
when there are costs to pay. -/
def NotificacaoDecisao.completa (n : NotificacaoDecisao) (haCustas : Bool) : Bool :=
  n.prazoPagamentoCoima && (!haCustas || n.prazoPagamentoCustas) && n.termosImpugnacaoEExequibilidade &&
    n.audienciaOuDespacho && n.semProibicaoReformatio

/-- Source: DL 298/1992 [corpo] art. 222 n.º 2 c) (vigor 1900-01-01). When the court may decide an appeal by simple
order instead of a hearing: nobody among the three objects. -/
def despachoPossivel (opoeArguido opoeMP opoeBdP : Bool) : Bool := !opoeArguido && !opoeMP && !opoeBdP

/-- Source: DL 298/1992 [corpo] art. 222 n.º 2 a) (vigor 1900-01-01). Last day to pay the coima and the costs: 10
working days after the decision became definitive or res judicata (day `definitiva`). -/
def fimPagamento (C : Cal) (definitiva : Nat) : Nat := fimUteis C definitiva 10

/-- Source: DL 298/1992 [corpo] art. 222 n.º 2 a) (vigor 1900-01-01). Whether coercive collection may start on day
`hoje`: the period is over and payment was not made in it (`pago` = day of full payment, if any). `definitiva = none`
means that the decision is not yet final, so nothing is due. -/
def cobrancaCoerciva (C : Cal) (definitiva pago : Option Nat) (hoje : Nat) : Bool :=
  match definitiva with
  | none => false
  | some d => fimPagamento C d < hoje && (match pago with | none => true | some p => hoje < p)

/-! ## Art. 224 — costs -/

/-- Source: DL 298/1992 [corpo] art. 224 n.º 4 (vigor 1900-01-01). Reimbursement of the expenses, in tenths of UC, for a
file of `folhas` sheets: 1/2 UC for the first 100 or part of them, then 1/10 UC for each further set of 25 or part. -/
def custasDecimosUC (folhas : Nat) : Nat :=
  if folhas = 0 then 0 else 5 + (folhas - 100 + 24) / 25

/-- Source: DL 298/1992 [corpo] art. 224 n.ºs 1 e 2 (vigor 1900-01-01). Share owed by one arguido, as a fraction
(numerator, denominator) of a tenth of UC: an equal part among **all** the `numArguidos`, owed only if convicted. -/
def quotaCustas (folhas numArguidos : Nat) (condenado : Bool) : Nat × Nat :=
  (if condenado then custasDecimosUC folhas else 0, numArguidos)

/-- Source: DL 298/1992 [corpo] art. 224 n.º 2 (vigor 1900-01-01). Sum of the shares of all the arguidos (`true` =
convicted): numerator over the common denominator `arguidos.length`. -/
def totalCobradoNum (folhas : Nat) (arguidos : List Bool) : Nat :=
  (arguidos.map (fun c => (quotaCustas folhas arguidos.length c).1)).sum

theorem totalCobradoNum_eq (folhas : Nat) (arguidos : List Bool) :
    totalCobradoNum folhas arguidos = arguidos.countP id * custasDecimosUC folhas := by
  simp only [totalCobradoNum, quotaCustas]
  induction arguidos with
  | nil => simp
  | cons c l ih => cases c <;> simp [ih, Nat.add_mul] <;> omega

/-- The whole of the costs is recovered exactly when every arguido is convicted: the share of an acquitted arguido is
charged to nobody. -/
theorem custas_integrais_sse_todos_condenados (folhas : Nat) (arguidos : List Bool) (hf : 0 < folhas) :
    totalCobradoNum folhas arguidos = arguidos.length * custasDecimosUC folhas ↔ ∀ c ∈ arguidos, c = true := by
  have hp : 0 < custasDecimosUC folhas := by unfold custasDecimosUC; split <;> omega
  rw [totalCobradoNum_eq, Nat.mul_right_cancel_iff hp, List.countP_eq_length]
  simp

/-- Costs never decrease with the size of the file. -/
theorem custas_mono {a b : Nat} (h : a ≤ b) : custasDecimosUC a ≤ custasDecimosUC b := by
  unfold custasDecimosUC; split <;> split <;> omega

/-! ## Art. 228 — appeal -/

/-- Source: DL 298/1992 [corpo] art. 228 n.º 1 (vigor 2014-11-23). Last day to appeal: 15 working days from the day the
arguido learnt of the decision, moved to the next open day if the petition cannot be handed in (DL 433/82, 60 n.º 2). -/
def fimRecurso (C : Cal) (conhecimento : Nat) : Nat := roll C.opn (fimUteis C conhecimento 15)

/-- Source: DL 298/1992 [corpo] art. 228 n.º 1 (vigor 2014-11-23). Whether the appeal was validly lodged: against a
decision that applied a sanction, in time, at the head office of the Banco de Portugal. -/
def recursoAtempado (C : Cal) (aplicouSancao naSedeBdP : Bool) (conhecimento apresentacao : Nat) : Bool :=
  aplicouSancao && naSedeBdP && apresentacao ≤ fimRecurso C conhecimento

/-- Latest of the appeal periods of the arguidos (given by the day each one learnt of the decision). -/
def ultimoFimRecurso (C : Cal) (conhecimentos : List Nat) : Nat :=
  conhecimentos.foldr (fun s m => max (fimRecurso C s) m) 0

/-- Source: DL 298/1992 [corpo] art. 228 n.ºs 2 e 3 (vigor 2014-11-23). Last day for the Banco de Portugal to send the
file to the Ministério Público: 15 working days from receipt of the petition or, with several arguidos, from the end of
the appeal period that ends last. It may add allegations, information and evidence. -/
def fimRemessa (C : Cal) (rececaoPeticao : Nat) (conhecimentos : List Nat) : Nat :=
  fimUteis C (if 1 < conhecimentos.length then ultimoFimRecurso C conhecimentos else rececaoPeticao) 15

theorem fimRecurso_le_ultimo (C : Cal) (l : List Nat) (s : Nat) (h : s ∈ l) :
    fimRecurso C s ≤ ultimoFimRecurso C l := by
  induction l with
  | nil => simp at h
  | cons x l ih =>
    simp only [ultimoFimRecurso, List.foldr_cons]
    rcases List.mem_cons.1 h with rfl | h
    · omega
    · have := ih h; simp only [ultimoFimRecurso] at this; omega

/-- n.º 3 can only give the Banco de Portugal more time than n.º 2: for a petition lodged in time by one of the
arguidos, the period never ends before 15 working days from its receipt. -/
theorem remessa_varios_nunca_encurta (C : Cal) (l : List Nat) (s rececao : Nat) (hs : s ∈ l)
    (ht : rececao ≤ fimRecurso C s) : fimUteis C rececao 15 ≤ fimRemessa C rececao l := by
  unfold fimRemessa fimUteis
  apply addC_mono_s
  split
  · exact Nat.le_trans ht (fimRecurso_le_ultimo C l s hs)
  · exact Nat.le_refl _

theorem biz_sem_feriados (C : Cal) (h : ∀ z, C.hol z = false) : C.biz = bizW := by
  funext z; simp [Cal.biz, bizW, h]

theorem opn_sem_feriados (C : Cal) (h : ∀ z, C.hol z = false) (ht : ∀ z, C.tol z = false) : C.opn = bizW := by
  funext z; simp [Cal.opn, Cal.biz, bizW, h, ht]

theorem bizW_quinze (s : Nat) (hs : bizW s = true) : addC bizW s 15 = s + 21 := by
  have := bizW_mul s 2 4; have h5 := bizW_five s hs
  simp only [Nat.reduceAdd, Nat.reduceMul] at this; omega

theorem bizW_dez (s : Nat) (hs : bizW s = true) : addC bizW s 10 = s + 14 := by
  have := bizW_mul s 1 4; have h5 := bizW_five s hs
  simp only [Nat.reduceAdd, Nat.reduceMul] at this; omega

/-- For a decision known on a weekday the appeal period lasts at least three calendar weeks, in every calendar. -/
theorem recurso_tres_semanas (C : Cal) (s : Nat) (hs : bizW s = true) : s + 21 ≤ fimRecurso C s := by
  have h1 := addC_sub C.biz bizW (biz_sub_bizW C) s 15
  have h2 := bizW_quinze s hs
  have h3 := roll_ge C.opn (addC C.biz s 15)
  unfold fimRecurso fimUteis; omega

/-- With no holidays or closures it lasts exactly three. -/
theorem recurso_tres_semanas_exato (C : Cal) (s : Nat) (hs : bizW s = true) (h : ∀ z, C.hol z = false)
    (ht : ∀ z, C.tol z = false) : fimRecurso C s = s + 21 := by
  unfold fimRecurso fimUteis
  rw [biz_sem_feriados C h, opn_sem_feriados C h ht, bizW_quinze s hs]
  exact roll_self _ _ (by rw [show s + 21 = s + 7 * 3 from rfl, bizW_shift]; exact hs)

/-- Arts. 228 n.º 1 and 222 n.º 2 a) together: if nobody appeals and the decision becomes definitive on the last day
for appealing, the coima is not overdue until at least five weeks after a decision known on a weekday. -/
theorem pagamento_sem_recurso (C : Cal) (s : Nat) (hs : bizW s = true) :
    s + 35 ≤ fimPagamento C (fimRecurso C s) := by
  have h21 : bizW (s + 21) = true := by rw [show s + 21 = s + 7 * 3 from rfl, bizW_shift]; exact hs
  have h1 := addC_mono_s C.biz (recurso_tres_semanas C s hs) 10
  have h2 := addC_sub C.biz bizW (biz_sub_bizW C) (s + 21) 10
  have h3 := bizW_dez (s + 21) h21
  unfold fimPagamento fimUteis; omega

/-! ## Art. 228-A — effect of the appeal -/

/-- What the appellant did about the guarantee. -/
structure Garantia where
  /-- Day and amount of the guarantee given, if any. -/
  prestada : Option (Nat × Nat)
  /-- Day on which lack of means was proved, with the largest guarantee the appellant can give (0 = none). -/
  insuficiencia : Option (Nat × Nat)

/-- Source: DL 298/1992 [corpo] art. 228-A (vigor 1900-01-01). **Twice** the guarantee required, so that "metade da
coima" is exact in cents: the whole coima or, if lack of means was proved by the last day `fim`, twice what the
appellant can give when that is less. -/
def dobroGarantiaExigida (coima fim : Nat) (g : Garantia) : Nat :=
  match g.insuficiencia with
  | some (dia, capacidade) => if dia ≤ fim then min coima (2 * capacidade) else coima
  | none => coima

/-- Twice the value of the guarantee given by the last day `fim`. -/
def dobroGarantiaPrestada (fim : Nat) (g : Garantia) : Nat :=
  match g.prestada with
  | some (dia, valor) => if dia ≤ fim then 2 * valor else 0
  | none => 0

/-- Source: DL 298/1992 [corpo] art. 228-A (vigor 1900-01-01). Whether the appeal has suspensive effect: only if the
guarantee required was given by `fim`, the last day of the period of 20 days. -/
def efeitoSuspensivo (coima fim : Nat) (g : Garantia) : Bool :=
  dobroGarantiaExigida coima fim g ≤ dobroGarantiaPrestada fim g

/-- Source: DL 298/1992 [corpo] art. 228-A (vigor 1900-01-01). Other reading of "salvo se demonstrar … que não a pode
prestar, no todo ou em parte": proof in time of any inability to give half the coima releases from the guarantee. -/
def efeitoSuspensivoDispensa (coima fim : Nat) (g : Garantia) : Bool :=
  coima ≤ dobroGarantiaPrestada fim g ||
    (match g.insuficiencia with | some (dia, cap) => dia ≤ fim && 2 * cap < coima | none => false)

/-- The two readings differ exactly for an appellant who proved in time an inability that is only partial and did not
give the part within reach: suspensive effect under the second reading, none under the first. -/
theorem leituras_garantia (coima fim : Nat) (g : Garantia) :
    efeitoSuspensivo coima fim g ≠ efeitoSuspensivoDispensa coima fim g ↔
      ∃ dia cap, g.insuficiencia = some (dia, cap) ∧ dia ≤ fim ∧ 2 * cap < coima ∧
        dobroGarantiaPrestada fim g < 2 * cap := by
  unfold efeitoSuspensivo efeitoSuspensivoDispensa dobroGarantiaExigida
  generalize dobroGarantiaPrestada fim g = v
  rcases g.insuficiencia with _ | ⟨dia, cap⟩
  · simp
  · by_cases h : dia ≤ fim
    · by_cases h1 : 2 * cap < coima
      · have hm : min coima (2 * cap) = 2 * cap := by omega
        simp [h, h1, hm]
        constructor
        · exact fun hv => ⟨dia, cap, ⟨rfl, rfl⟩, h, h1, hv⟩
        · rintro ⟨_, _, ⟨rfl, rfl⟩, _, _, hv⟩; exact hv
      · have hm : min coima (2 * cap) = coima := by omega
        simp [h, h1, hm]
    · simp [h]

/-- The two ways of counting the "20 dias" of art. 228-A, which does not say which days count. -/
inductive Contagem
  /-- consecutive days, an end on a Sunday or holiday moving on (CC 279 e)). -/
  | corridos
  /-- working days, as in art. 228 and in DL 433/82, 60 n.º 1. -/
  | uteis

/-- Source: DL 298/1992 [corpo] art. 228-A (vigor 1900-01-01). Last day for the guarantee or for the proof of lack of
means ("em igual prazo"): 20 days from `inicio`, which the article does not identify. -/
def fimGarantia (C : Cal) (k : Contagem) (inicio : Nat) : Nat :=
  match k with
  | .corridos => ccEnd C inicio 20
  | .uteis => fimUteis C inicio 20

/-- In consecutive days from knowledge of the decision (a weekday), the period for the guarantee never ends after the
period for appealing, whatever the holidays. -/
theorem garantia_corridos_nunca_depois (C : Cal) (hA : Adequate C.biz) (s : Nat) (hs : bizW s = true) :
    fimGarantia C .corridos s ≤ fimRecurso C s := by
  have hb : C.biz (addC C.biz s 15) = true := addC_hit C.biz hA s 14
  have ho : ccOpen C (addC C.biz s 15) = true := by
    simp only [Cal.biz, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at hb
    have : isSun (addC C.biz s 15) = false := by
      simp only [isSun, beq_eq_false_iff_ne]; omega
    simp [ccOpen, hb.2, this]
  have h1 := addC_sub C.biz bizW (biz_sub_bizW C) s 15
  have h2 := bizW_quinze s hs
  have h3 : ccEnd C s 20 ≤ addC C.biz s 15 :=
    firstFrom_le_of (ccOpen C) W (s + 20) _ (by omega) ho
  exact Nat.le_trans h3 (roll_ge _ _)

/-- In a calendar without holidays or closures, for a decision known from Tuesday to Friday, the same count ends
the day before the last day for appealing: an appeal lodged on that day could no longer obtain suspensive effect. -/
theorem garantia_corridos_acaba_antes (C : Cal) (s : Nat) (hd : 1 ≤ wd s ∧ wd s ≤ 4) (h : ∀ z, C.hol z = false)
    (ht : ∀ z, C.tol z = false) : fimGarantia C .corridos s + 1 = fimRecurso C s := by
  rw [recurso_tres_semanas_exato C s (by simp [bizW]; omega) h ht]
  have : ccOpen C (s + 20) = true := by
    have : isSun (s + 20) = false := by simp only [isSun, wd, beq_eq_false_iff_ne] at *; omega
    simp [ccOpen, h, this]
  show roll (ccOpen C) (s + 20) + 1 = s + 21
  rw [roll_self _ _ this]

/-- In working days from knowledge of the decision, the guarantee can be given after the period for appealing is over
(no closures other than holidays). -/
theorem garantia_uteis_acaba_depois (C : Cal) (hA : Adequate C.biz) (ht : ∀ z, C.tol z = false) (s : Nat) :
    fimRecurso C s < fimGarantia C .uteis s := by
  have hb : C.opn (addC C.biz s 15) = true := by
    have := addC_hit C.biz hA s 14
    simp only [Nat.reduceAdd] at this
    simp [Cal.opn, this, ht]
  show roll C.opn (addC C.biz s 15) < addC C.biz s 20
  rw [roll_self _ _ hb]
  exact addC_strict C.biz s (by omega)

/-! ## Art. 227-B — publication of the decision -/

/-- Source: DL 298/1992 [corpo] art. 227-B n.º 1 (vigor 2018-08-01). Whether the decision of the Banco de Portugal must
be on its site on day `hoje`, before the derogations of n.ºs 3 and 4: it convicts for at least one "infração
especialmente grave" and the appeal period is over. Whether an appeal was lodged is irrelevant. -/
def divulgacaoDevida (C : Cal) (condena : Bool) (especialmenteGraves conhecimento hoje : Nat) : Bool :=
  condena && 1 ≤ especialmenteGraves && fimRecurso C conhecimento < hoje

/-- What was published. -/
structure Publicacao where
  naIntegra : Bool
  identidadeCondenado : Bool
  tipoENaturezaInfracao : Bool
  mencaoImpugnacao : Bool

/-- Source: DL 298/1992 [corpo] art. 227-B n.º 1 (vigor 2018-08-01). Minimum content: the whole text, or an extract with
at least the identity of the person convicted and the type and nature of the infraction; if the decision was challenged
in court, that is expressly mentioned. -/
def Publicacao.suficiente (p : Publicacao) (impugnada : Bool) : Bool :=
  (p.naIntegra || (p.identidadeCondenado && p.tipoENaturezaInfracao)) && (!impugnada || p.mencaoImpugnacao)

/-- What a court did with the conviction. `outra` covers decisions that do none of the three things. -/
inductive DecisaoJudicial | confirma | altera | revoga | outra
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 227-B n.º 2 (vigor 2018-08-01). Judicial decisions that must be published too, in
the terms of n.º 1: those that confirm, alter or revoke the conviction by the Banco de Portugal or by the court of
first instance, so also an acquittal on appeal. `especialmenteGrave`: the conviction is one to which n.º 1 applies. -/
def divulgacaoJudicialDevida (especialmenteGrave : Bool) : DecisaoJudicial → Bool
  | .confirma | .altera | .revoga => especialmenteGrave
  | .outra => false

/-- Source: DL 298/1992 [corpo] art. 227-B n.º 6 (vigor 2018-08-01). Judicial decisions on the crime of unauthorised
receipt of deposits are published whether or not they are final. -/
def divulgacaoCrimeDevida (crimeRececaoDepositos _transitada : Bool) : Bool := crimeRececaoDepositos

/-- The circumstances of art. 227-B n.º 3, all judged by the Banco de Portugal. -/
structure Circunstancias where
  /-- a) a compulsory prior assessment was made … -/
  avaliacaoPrevia : Bool
  /-- a) … and shows that publishing the identity is out of proportion to the gravity of the infraction. -/
  identidadeDesproporcional : Bool
  /-- b) first part. -/
  poeEmCausaEstabilidade : Bool
  /-- b) second part. -/
  comprometeInvestigacao : Bool
  /-- c) concrete damage to the agent manifestly out of proportion to the gravity of the infraction. -/
  danosManifestamenteDesproporcionais : Bool

/-- Source: DL 298/1992 [corpo] art. 227-B n.º 3 a), b), c) (vigor 2018-08-01). Any one circumstance is enough. -/
def Circunstancias.verificadas (c : Circunstancias) : Bool :=
  (c.avaliacaoPrevia && c.identidadeDesproporcional) || c.poeEmCausaEstabilidade || c.comprometeInvestigacao ||
    c.danosManifestamenteDesproporcionais

/-- How the Banco de Portugal handles the publication. -/
inductive Modo
  | normal
  | anonima
  | diferida
  | semDivulgacao
  /-- n.º 4: only the identity is postponed. -/
  | identidadeAdiada

/-- Source: DL 298/1992 [corpo] art. 227-B n.ºs 3 e 4 (vigor 2018-08-01). Which ways of publishing are lawful. The
derogations are options ("pode"), so normal publication is always allowed. Postponing only the identity also requires
that the circumstances be expected to cease within a reasonable period (`cessacaoPrevisivel`). -/
def modoPermitido (c : Circunstancias) (cessacaoPrevisivel : Bool) : Modo → Bool
  | .normal => true
  | .anonima | .diferida | .semDivulgacao => c.verificadas
  | .identidadeAdiada => c.verificadas && cessacaoPrevisivel

/-- Source: DL 298/1992 [corpo] art. 227-B n.º 5 (vigor 2018-08-01). The information may not be indexed by search
engines, for as long as it is online. -/
def indexacaoPermitida : Bool := false

/-- An accessory sanction with a duration: its length in months and the day on which it is fully served. -/
structure SancaoAcessoria where
  meses : Nat
  fimCumprimento : Date

/-- Source: DL 298/1992 [corpo] art. 227-B n.º 5 (vigor 2018-08-01). Day until which the information stays online: five
years from the date the decision became definitive or res judicata, except that, if an accessory sanction "com duração
superior" was applied, it stays until that sanction has been served. -/
def fimDivulgacao (definitiva : Date) : Option SancaoAcessoria → Date
  | none => addMonths definitiva 60
  | some s => if 60 < s.meses then s.fimCumprimento else addMonths definitiva 60

/-- Source: DL 298/1992 [corpo] art. 227-B n.º 5 (vigor 2018-08-01). Purposive reading: the later of the end of the five
years and the end of the accessory sanction. -/
def fimDivulgacaoMax (definitiva : Date) : Option SancaoAcessoria → Date
  | none => addMonths definitiva 60
  | some s => if addMonths definitiva 60 < s.fimCumprimento then s.fimCumprimento else addMonths definitiva 60

/-- The letter gives an earlier end than the purposive reading exactly in two cases: a sanction longer than five years
that is served before the five years from finality are over, and a sanction of up to five years that is served after. -/
theorem leituras_divulgacao (definitiva : Date) (s : SancaoAcessoria) :
    fimDivulgacao definitiva (some s) < fimDivulgacaoMax definitiva (some s) ↔
      (60 < s.meses ∧ s.fimCumprimento < addMonths definitiva 60) ∨
      (s.meses ≤ 60 ∧ addMonths definitiva 60 < s.fimCumprimento) := by
  have lt : ∀ a b : Date, (a < b) = (a.key < b.key) := fun _ _ => rfl
  simp only [fimDivulgacao, fimDivulgacaoMax, lt]
  split <;> split <;> omega

/-- Finding: whenever a sanction of more than five years is served before five years have passed since finality, the
person sanctioned leaves the site earlier than someone with no accessory sanction at all. -/
theorem sancao_longa_encurta_divulgacao (definitiva : Date) (s : SancaoAcessoria) (h : 60 < s.meses)
    (hf : s.fimCumprimento < addMonths definitiva 60) :
    fimDivulgacao definitiva (some s) < fimDivulgacao definitiva none := by
  simpa [fimDivulgacao, h] using hf

/-- Example: inhibition of six years, enforceable at once (art. 227 n.º 2) and served from 1 March 2024; the decision
becomes final on 1 March 2026, after an appeal. The information leaves the site on 1 March 2030, after four years;
with a sanction of five years, or none, it would stay until 1 March 2031. -/
theorem exemplo_inibicao_seis_anos :
    let seis : SancaoAcessoria := ⟨72, addMonths ⟨2024, 3, 1⟩ 72⟩
    let cinco : SancaoAcessoria := ⟨60, addMonths ⟨2024, 3, 1⟩ 60⟩
    fimDivulgacao ⟨2026, 3, 1⟩ (some seis) = ⟨2030, 3, 1⟩ ∧
      fimDivulgacao ⟨2026, 3, 1⟩ (some cinco) = ⟨2031, 3, 1⟩ ∧
      fimDivulgacao ⟨2026, 3, 1⟩ none = ⟨2031, 3, 1⟩ := by decide

end Law.Acts.DL_298_1992.P010
