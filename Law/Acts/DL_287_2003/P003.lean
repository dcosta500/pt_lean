import Law.Common
import Law.LGT.Deadlines
import Law.Fiscal.CPPT

/-!
# CIMT (DL 287/2003, anexo II): assessment, payment, lapse, annulment and cooperation duties

## Articles formalized
14 (valuation), 22 (moment of assessment), 25 (person to be named), 29 (change of possessor), 31 (additional
assessment), 32 (minimum amounts), 34 (request after loss of a benefit), 35 (lapse of the right to assess),
36 (payment terms), 38 (non-payment), 44, 45 (annulment by eighths), 46 (refund), 48, 49, 51 (courts, notaries,
Foreign Affairs), 55 (public preference).

## Modelling choices and readings
* Money in cents. Amounts annulled by eighths (44.º n.º 2, 45.º n.º 3) are kept exact, in eighths of a cent.
* Years and months run by calendar date (Código Civil 279.º c), `Law.LGT.Deadlines`); "N dias a contar de" an event
  ends on day N after it (279.º b)). The shift of a term ending on a Sunday or holiday (279.º e)) is
  modelled only in 44.º n.º 1 and 55.º n.º 2.
* 44.º n.º 1: the end passes from a Saturday, a Sunday or a holiday, and for the impugnação judicial
  also from the judicial holidays (CPPT, art. 20 n.º 1, which refers to Código Civil, art. 279). The
  reclamação is not filed in court, so the judicial holidays do not count for it.
* 55.º n.º 2: the action is brought in a common court, so the end passes from a Sunday, a holiday or
  the judicial holidays (Código Civil, arts. 279 e) and 296).
* The other reading, in both: the petition may be filed during the judicial holidays, so they are
  not equated to Sundays.
* Dates have day granularity: "antes do contrato" allows the day of the contract itself, and the order of the two
  within that day is not visible.
* 22.º n.º 4 and 34.º n.º 1 do not say from when the period runs. We take the date of the assessment paid
  (22.º) and the date on which the benefit became ineffective (34.º); both are arguments.
* "Anos completos que faltarem para oito" (44.º, 45.º): the year-blocks, counted from the transfer (or, in 44.º n.º 2,
  from the tradição), that lie wholly ahead of the event.
* Facts left to judgment or proof (indícios fundados, colaboração na falta, prova em contrário, simulação) are inputs.

## Findings
* `isencao_perdida_ja_caduca`: 35.º n.º 3 counts the lapse period of acts by documento particular autenticado "a
  partir da data da promoção do registo predial" without reserving the case, in n.º 1, of an exemption that became
  ineffective later; n.º 1 in turn reserves only "o número seguinte" (n.º 2). On the literal reading of n.º 3, tax that falls due because an
  exemption is lost more than 8 years after registration has already lapsed, whereas for an escritura the 8 years start at the
  loss. Depends on reading n.º 3 as replacing both starting points of n.º 1; if it replaces only the transfer
  (`Leitura35.soTransmissao`) there is no problem. The losses with a legal term (11.º n.os 5, 7, 8: one, five and six years) come
  within the eight years anyway and LGT 46.º n.º 2 c) suspends the period meanwhile; what remains is the loss without a time limit of
  11.º n.os 1 and 4, when no LGT 46.º suspension applies (n.º 3 of that article suspends only from the start of sanction proceedings).
  40.º n.os 3 and 4 state the same two starting points for prescription, also without an order between them.

Not a finding: `oitavo_ano_sem_anulacao`. The window of 45.º n.º 1 is eight years, but n.º 3 expressly counts only "anos completos", so after
the seventh anniversary the amount is zero. That is the effect of an express rounding rule, not a contradiction.

## Left out
14.º n.º 5 second part (76.º, 77.º CIMI "quando for caso disso"); 31.º n.os 1 and 4 (powers and means of defence of
other laws); 35.º n.º 1 remission to LGT 45.º (the LGT 46.º suspension is an input, in days); 46.º n.º 3 and
the compensatory and default interest rates (LGT); the form and contents of declarations and lists (34.º n.º 2, 49.º n.º 4, 51.º n.º 3);
55.º n.os 3 and 5 (information duties).
-/

namespace Law.Acts.DL_287_2003.P003
open Law Law.Date
open Law.LGT.Deadlines (addMonths addYears dim_bounds)
open Law.Fiscal.CPPT (shiftService shiftCourt)
open Law.Prazos (passaFimEmJuizo)

/-! ## 0. Dates -/

/-- Day `d` of the month after that of `t`. -/
def diaDoMesSeguinte (t : Date) (d : Nat) : Date := if t.m = 12 then ⟨t.y + 1, 1, d⟩ else ⟨t.y, t.m + 1, d⟩

/-- Last day of the month after that of `t`. -/
def fimDoMesSeguinte (t : Date) : Date :=
  let u := diaDoMesSeguinte t 1
  ⟨u.y, u.m, daysInMonth u.y u.m⟩

/-- Counting years is monotone in the start and in the number of years. -/
theorem addYears_mono {a b : Date} (ha : a.valid = true) (hb : b.valid = true) (h : a ≤ b) {j k : Nat} (hjk : j ≤ k) :
    addYears a j ≤ addYears b k := by
  obtain ⟨y, m, d⟩ := a
  obtain ⟨y', m', d'⟩ := b
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at ha hb
  have h1 : y * 10000 + m * 100 + d ≤ y' * 10000 + m' * 100 + d' := h
  show (y + j) * 10000 + m * 100 + min d (daysInMonth (y + j) m) ≤
    (y' + k) * 10000 + m' * 100 + min d' (daysInMonth (y' + k) m')
  have := (dim_bounds y m).2
  have := (dim_bounds y' m').2
  have := dim_bounds (y + j) m
  have := dim_bounds (y' + k) m'
  by_cases e : y = y' ∧ m = m' ∧ j = k
  · obtain ⟨rfl, rfl, rfl⟩ := e; omega
  · omega

/-! ## 1. Valuation: 14 -/

inductive Avaliacao where
  | regrasCIMI             -- procedures and criteria of the CIMI
  | mercadoPeritoLocal     -- valor normal de mercado, by the perito local of CIMI 63.º n.º 1
  deriving DecidableEq, Repr

/-- Source: DL 287/2003 [anexo2] art. 14 n.os 1, 4 e 5 (vigor 1900-01-01). Valuation follows the CIMI; goods or rights whose
value the CIMI cannot determine are valued at normal market value by the local expert. -/
def criterio14 (determinavelPeloCIMI : Bool) : Avaliacao :=
  if determinavelPeloCIMI then .regrasCIMI else .mercadoPeritoLocal

/-- Source: DL 287/2003 [anexo2] art. 14 n.os 2 e 3 (vigor 1900-01-01). Exchange of present for future goods: day from which
the future good can be valued, i.e. when it becomes a prédio: for urban property to be built, the approval of the
building project (if already approved at the contract, the contract date); otherwise the day it becomes a prédio
under the CIMI. `none` = not yet. -/
def avaliavelDesde14 (contrato : Date) (urbanoAConstruir : Bool) (projetoAprovado predioCIMI : Option Date) : Option Date :=
  (if urbanoAConstruir then projetoAprovado else predioCIMI).map fun d => if d ≤ contrato then contrato else d

/-- Source: DL 287/2003 [anexo2] art. 14 n.º 6 (vigor 1900-01-01). The chefe de finanças may waive the valuation of goods
of 12.º n.º 2 (omitted from the matriz, without VPT, or not subject to it) when reasoned information shows that the declared value is not below market value by
more than 10 % of the latter. -/
def podeDispensar14 (bemDo12n2 informacaoFundamentada : Bool) (declarado mercado : Cents) : Prop :=
  bemDo12n2 = true ∧ informacaoFundamentada = true ∧ 10 * (mercado - declarado) ≤ mercado

/-! ## 2. Payment terms: 34, 36 -/

/-- Source: DL 287/2003 [anexo2] art. 34 n.º 1 (vigor 2014-01-01). Last day to request the assessment after the exemption or
reduced rate became ineffective under 11.º: 30 days. -/
def fimPedido34 (semEfeito : Date) : Date := addDays semEfeito 30

inductive Servico34 where
  | ondeApresentouDeclaracao19 | localizacaoDoImovel
  deriving DecidableEq, Repr

/-- Source: DL 287/2003 [anexo2] art. 34 n.º 2 (vigor 2014-01-01). Where the request is delivered: the office that received
the declaration of 19.º or, if there was none, that of the location of the property. -/
def servico34 (houveDeclaracao19 : Bool) : Servico34 :=
  if houveDeclaracao19 then .ondeApresentouDeclaracao19 else .localizacaoDoImovel

/-- Proof of 4.º g) (that the assignor or reseller received nothing beyond the deposit). -/
inductive Prova4g where
  | naoRequerida | pendente | reconhecida | recusada (decisao : Date)

/-- The cases of 36.º, each with the date that starts its period. -/
inductive Caso36 where
  | geral (liquidacao : Date)                                                      -- n.º 1
  | atoNoEstrangeiro (ato : Date)                                                  -- n.º 2
  | arrematacaoOuTransacao (autoOuSentenca : Date) (operaTransmissao : Bool) (liquidacao : Date)  -- n.os 3, 4
  | liquidacaoAdicional31 (notificacao : Date)                                     -- n.º 5, 31.º n.os 1, 2
  | preferencia24 (transito : Date)                                                -- n.º 5
  | promessaJaUsufruindo (contrato : Date)                                         -- n.º 5
  | promessaComTradicao (tradicao : Date)                                          -- n.º 5
  | caducidadeBeneficio (semEfeito : Date)                                         -- n.º 6
  | partilha (ato : Date)                                                          -- n.º 7
  | comImpostoDoSelo (fimDoPrazoDaNotificacao : Date)                              -- n.º 8
  | cedenciaOuRevenda (contratoDefinitivo : Date) (prova : Prova4g)                -- n.º 9, 2.º n.º 3 e)
  | permutaPredioAConstruir (contrato : Date)                                      -- n.º 10 a), 5.º n.º 3
  | permutaOutroBemFuturo (aquisicaoPeloAlienante : Date)                          -- n.º 10 b)

/-- Last day of payment under 36.º n.os 1–10. -/
def ultimoDiaGeral : Caso36 → Option Date
  | .geral l => some (addDays l 30)
  | .atoNoEstrangeiro a => some (fimDoMesSeguinte a)
  | .arrematacaoOuTransacao s true _ => some (addDays s 30)
  | .arrematacaoOuTransacao _ false l => some (addDays l 30)
  | .liquidacaoAdicional31 n => some (addDays n 30)
  | .preferencia24 t => some (addDays t 30)
  | .promessaJaUsufruindo c => some (addDays c 30)
  | .promessaComTradicao t => some (addDays t 30)
  | .caducidadeBeneficio e => some (fimPedido34 e)
  | .partilha a => some (addDays a 30)
  | .comImpostoDoSelo f => some f
  | .cedenciaOuRevenda c .naoRequerida => some (addDays c 30)
  | .cedenciaOuRevenda _ (.recusada d) => some (addDays d 30)
  | .cedenciaOuRevenda _ .pendente => none
  | .cedenciaOuRevenda _ .reconhecida => none
  | .permutaPredioAConstruir c => some c
  | .permutaOutroBemFuturo a => some (addDays a 30)

/-- Source: DL 287/2003 [anexo2] art. 36 (vigor 2026-05-25). Last day to pay the IMT: 30 days from the event of each case; the end of
the following month for acts abroad; before the contract for an exchange against property to be built (payment must
precede signature on that day). A term fixed by special legislation (n.º 11) prevails. `none` = no term running:
the proof of 4.º g) is pending, or was accepted and there is no tax. -/
def ultimoDia36 (prazoEspecial : Option Date) (c : Caso36) : Option Date :=
  match prazoEspecial with
  | some e => some e
  | none => ultimoDiaGeral c

/-- Source: DL 287/2003 [anexo2] art. 36 n.os 1 e 4 (vigor 2026-05-25). Only under the general term does non-payment make the assessment
itself ineffective ("sob pena de esta ficar sem efeito, sem prejuízo do disposto nos números seguintes"): on day `em` the 30 days are
over and the tax was not paid within them. A special term (n.º 11) displaces n.º 1. `pago = none`: not paid. -/
def ficaSemEfeito36 (prazoEspecial : Option Date) (c : Caso36) (pago : Option Date) (em : Date) : Prop :=
  match prazoEspecial, c with
  | none, .geral l | none, .arrematacaoOuTransacao _ false l =>
    addDays l 30 < em ∧ ∀ p, pago = some p → addDays l 30 < p
  | _, _ => False

/-! ## 3. Moment and validity of the assessment: 22 -/

/-- Whether 36.º puts the payment after the act or fact (the exception at the end of 22.º n.º 1). -/
def pagamentoPosterior : Caso36 → Bool
  | .geral _ | .permutaPredioAConstruir _ | .arrematacaoOuTransacao _ false _ => false
  | _ => true

/-- Source: DL 287/2003 [anexo2] art. 22 n.º 1 (vigor 2009-01-01). The assessment must precede the act or fact that transfers the goods
(`true`), also when the transfer is under a suspensive condition, with reservation of ownership, or for a person to be named, unless
36.º makes the tax payable afterwards. `prazoEspecial`: a term of special legislation, which prevails (36.º n.º 11), and whether it falls
after the act. -/
def liquidacaoPrecede22 (c : Caso36) (prazoEspecial : Option Bool) : Bool :=
  !(prazoEspecial.getD (pagamentoPosterior c))

/-- The acts treated as onerous transfers by 2.º n.º 3. -/
inductive Facto2n3 where
  | promessaComFaculdadeDeCeder   -- a)
  | cessaoDaPosicao               -- b)
  | procuracaoIrrevogavel         -- c)
  | substabelecimento             -- d)
  | cedenciaOuAjusteDeRevenda     -- e)
  deriving DecidableEq, Repr

/-- Source: DL 287/2003 [anexo2] art. 22 n.º 2 (vigor 2009-01-01). In cases a) to d) of 2.º n.º 3 the tax is assessed before the act itself
(promise, assignment, power of attorney, sub-delegation). Case e) is not in the list: it is paid after the final contract (36.º n.º 9). -/
def liquidaAntesDoAto22 : Facto2n3 → Bool
  | .cedenciaOuAjusteDeRevenda => false
  | _ => true

/-- Adjustment at the definitive transfer: tax still to be assessed and tax to be annulled. -/
structure Acerto where
  liquidar : Cents
  anular : Cents
  deriving DecidableEq, Repr

/-- Source: DL 287/2003 [anexo2] art. 22 n.º 3 (vigor 2009-01-01). The definitive contract is made with a party of 2.º n.º 3 a)–d), or the
taxable fact came before it, and that party has already paid: there is an additional assessment only if the definitive value exceeds the
earlier base, and annulment (partial or total) if the buyer has a reduced rate or an exemption. `impostoDefinitivo` is the tax
on the definitive transfer with the buyer's benefits; reading: what is assessed or annulled is the difference to what was paid. If the conditions
fail, the tax is assessed in full. -/
def acerto22 (contraenteDo2n3 factoAnteriorAoDefinitivo jaPagou beneficio : Bool)
    (baseAnterior valorDefinitivo impostoPago impostoDefinitivo : Cents) : Acerto :=
  if (contraenteDo2n3 || factoAnteriorAoDefinitivo) && jaPagou then
    { liquidar := if baseAnterior < valorDefinitivo then max 0 (impostoDefinitivo - impostoPago) else 0
      anular := if beneficio then max 0 (impostoPago - impostoDefinitivo) else 0 }
  else { liquidar := impostoDefinitivo, anular := 0 }

/-- Without a benefit, a definitive value at or below the earlier base changes nothing, even when the tax on it is lower:
22.º n.º 3 corrects upwards on value but downwards only for reduced rates and exemptions. -/
theorem valor_inferior_sem_acerto (c f : Bool) (h : (c || f) = true) (b v p i : Cents) (hv : v ≤ b) :
    acerto22 c f true false b v p i = ⟨0, 0⟩ := by
  have : ¬ b < v := Int.not_lt.mpr hv
  simp [acerto22, h, this]

/-- Source: DL 287/2003 [anexo2] art. 22 n.º 4 (vigor 2009-01-01). Last day for the act or fact for which the IMT was paid: two years;
after that the assessment is ineffective. Reading: counted from the assessment. -/
def validade22 (liquidacao : Date) : Date := addYears liquidacao 2

/-- Source: DL 287/2003 [anexo2] art. 22 n.º 4 (vigor 2009-01-01). The assessment still has effect for an act on `ato`. -/
def liquidacaoEficaz22 (liquidacao ato : Date) : Prop := ato ≤ validade22 liquidacao

/-! ## 4. Contracts for a person to be named: 25 -/

/-- What the declaration says about the third party. -/
structure Declaracao25 (Pessoa : Type) where
  data : Date
  terceiro : Pessoa
  elementosCompletos : Bool
  coletivaEmConstituicao : Bool
  denominacao : Bool
  nomesDosFundadores : Bool

/-- Source: DL 287/2003 [anexo2] art. 25 n.º 1 (vigor 1900-01-01). The written declaration is valid up to five days after the contract (also before
it) with everything needed to identify the third party, who may be a legal person being formed if its name and those of
its founders are given. -/
def declaracaoValida25 {P : Type} (contrato : Date) (x : Declaracao25 P) : Bool :=
  decide (x.data ≤ addDays contrato 5) && x.elementosCompletos &&
    (!x.coletivaEmConstituicao || (x.denominacao && x.nomesDosFundadores))

/-- Source: DL 287/2003 [anexo2] art. 25 n.º 2 (vigor 1900-01-01). Once a declaration is made, before or after the contract, nobody else can be
identified: of the valid declarations, in order of presentation, only the first counts. Reading: a late or incomplete declaration does
not block a later valid one. -/
def identificado25 {P : Type} (contrato : Date) (declaracoes : List (Declaracao25 P)) : Option P :=
  (declaracoes.find? (declaracaoValida25 contrato)).map (·.terceiro)

structure Efeito25 where
  averbaIdentidade : Bool
  anulaImpostoPago : Bool
  /-- 4.º b): the goods are deemed transferred again, to the named person. -/
  novaTransmissao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 287/2003 [anexo2] art. 25 n.º 3 (vigor 1900-01-01); art. 4 b) (vigor 2024-07-26). If the person named is the one identified, the identity is
noted on the declaration and the tax annulled if that person is exempt; there is a second transfer only if the original party was exempt.
If it is someone else, or nobody was identified, the goods are deemed transferred again. -/
def nomeacao25 {P : Type} [DecidableEq P] (identificado : Option P) (nomeado : P) (nomeadoIsento originarioIsento : Bool) : Efeito25 :=
  if identificado = some nomeado then ⟨true, nomeadoIsento, originarioIsento⟩ else ⟨false, false, true⟩

/-! ## 5. Change of possessor without IMT: 29 -/

inductive Resultado29 where
  | liquidaIMT                    -- by this chefe de finanças, at once
  | comunicaAoServicoCompetente   -- IMT, by another office
  | liquidaSeloPorPresuncaoGratuita
  | semEfeitoNoArtigo             -- no onerous transfer shown: nothing in 29.º
  deriving DecidableEq, Repr

/-- Last day for the new possessors to present their titles. -/
def fimApresentacao29 (notificacao : Date) : Date := addDays notificacao 30

/-- Source: DL 287/2003 [anexo2] art. 29 (vigor 1900-01-01). Possession changed and no IMT was paid: the new possessors are notified to present their
titles within 30 days. If the titles show an onerous transfer of real estate the IMT is assessed (or the competent office told). If they are not
presented in time, the acquisition is presumed gratuitous and stamp duty assessed, unless the contrary is proved (`provaDeOnerosa`). -/
def resultado29 (notificacao : Date) (titulosApresentados : Option Date) (titulosMostramOnerosa provaDeOnerosa competente : Bool) :
    Resultado29 :=
  let imt := if competente then Resultado29.liquidaIMT else .comunicaAoServicoCompetente
  let apresentouATempo := match titulosApresentados with
    | some d => decide (d ≤ fimApresentacao29 notificacao)
    | none => false
  if apresentouATempo then (if titulosMostramOnerosa then imt else .semEfeitoNoArtigo)
  else if provaDeOnerosa then imt else .liquidaSeloPorPresuncaoGratuita

/-! ## 6. Lapse and additional assessment: 35, 31, 32 -/

structure Facto35 where
  transmissao : Date
  isencaoSemEfeito : Option Date
  /-- act by documento particular autenticado, or other title admitted instead of the escritura -/
  documentoParticular : Bool
  promocaoRegisto : Option Date
  /-- days during which the share of the selling co-heir (26.º) was unknown -/
  diasQuotaDesconhecida : Nat
  /-- days of suspension under LGT 46.º -/
  diasSuspensaoLGT : Nat

/-- Two readings of 35.º n.º 3 when an exemption was lost: registration replaces every starting point of n.º 1, or only the transfer. -/
inductive Leitura35 where
  | literal | soTransmissao
  deriving DecidableEq, Repr

/-- Source: DL 287/2003 [anexo2] art. 35 n.os 1 e 3 (vigor 2018-01-01). Start of the lapse period: the transfer, or the date the exemption became
ineffective; for private authenticated documents the date registration was requested. `none` = not yet started. -/
def inicio35 (l : Leitura35) (f : Facto35) : Option Date :=
  let semIsencao := if f.documentoParticular then f.promocaoRegisto else some f.transmissao
  match l, f.isencaoSemEfeito with
  | .literal, some e => if f.documentoParticular then f.promocaoRegisto else some e
  | .soTransmissao, some e => some e
  | _, none => semIsencao

/-- Source: DL 287/2003 [anexo2] art. 35 n.os 1 e 2 (vigor 2018-01-01). Last day on which the tax can be assessed: eight years after the start, plus
the time during which the share of the selling co-heir was unknown, plus LGT 46.º suspensions. By LGT 45.º n.º 1
the assessment must also be validly notified by then. -/
def limite35 (l : Leitura35) (f : Facto35) : Option Date :=
  (inicio35 l f).map fun i =>
    let extra := f.diasQuotaDesconhecida + f.diasSuspensaoLGT
    if extra = 0 then addYears i 8 else addDays (addYears i 8) extra

/-- **Finding.** Literal reading of 35.º n.º 3: if the act was by private authenticated document and the exemption is lost more than eight years after
registration was requested (and no LGT 46.º suspension applies), the right to assess has ended before the tax falls due; on the other reading it ends eight years after the loss. -/
theorem isencao_perdida_ja_caduca (t r e : Date) (h : addYears r 8 < e) :
    (∃ fim, limite35 .literal ⟨t, some e, true, some r, 0, 0⟩ = some fim ∧ fim < e) ∧
      limite35 .soTransmissao ⟨t, some e, true, some r, 0, 0⟩ = some (addYears e 8) :=
  ⟨⟨addYears r 8, rfl, h⟩, rfl⟩

/-- With an escritura the same loss of exemption can be taxed for eight years, on either reading. -/
theorem isencao_perdida_escritura (l : Leitura35) (t e : Date) (r : Option Date) :
    limite35 l ⟨t, some e, false, r, 0, 0⟩ = some (addYears e 8) := by
  cases l <;> rfl

/-- Source: DL 287/2003 [anexo2] art. 31 n.º 2 (vigor 2009-01-01). The office promotes the additional assessment when an error of fact or law harmed
the State, and whenever there is a valuation. Competent: the office that made the assessment or received the declaration of 19.º n.º 3. -/
def promoveAdicional31 (erroDeFactoOuDireito prejuizoDoEstado haAvaliacao : Bool) : Bool :=
  (erroDeFactoOuDireito && prejuizoDoEstado) || haAvaliacao

/-- Source: DL 287/2003 [anexo2] art. 31 n.º 3 (vigor 2009-01-01). The correction is in time up to four years after the assessment corrected, or later if
goods or values were omitted; in every case within the limit of 35.º (`none` = period not started). -/
def adicionalATempo31 (omissao : Bool) (liquidacaoACorrigir data : Date) (limite : Option Date) : Prop :=
  (omissao = true ∨ data ≤ addYears liquidacaoACorrigir 4) ∧ ∀ l, limite = some l → data ≤ l

/-- For an escritura without a lost exemption, when the assessment preceded the transfer, as 22.º n.º 1 requires, and nothing was omitted, the four years are the only limit: the eight years of
35.º never end first. -/
theorem quatro_anos_bastam (liq transm data : Date) (hl : liq.valid = true) (ht : transm.valid = true) (h : liq ≤ transm) :
    adicionalATempo31 false liq data (limite35 .literal ⟨transm, none, false, none, 0, 0⟩) ↔ data ≤ addYears liq 4 := by
  have hm : addYears liq 4 ≤ addYears transm 8 := addYears_mono hl ht h (by omega)
  simp only [adicionalATempo31, Bool.false_eq_true, false_or]
  constructor
  · exact fun x => x.1
  · intro x
    refine ⟨x, fun l hl => ?_⟩
    have : l = addYears transm 8 := (Option.some.inj hl).symm
    subst this
    exact Nat.le_trans x hm

/-- Source: DL 287/2003 [anexo2] art. 32 (vigor 2008-01-01). Nothing is payable when the tax of a collection document is under 10 €, or under 25 € in an
additional assessment. -/
def semPagamento32 (adicional : Bool) (montante : Cents) : Prop := montante < if adicional then 2500 else 1000

/-! ## 7. Non-payment: 38 -/

/-- Source: DL 287/2003 [anexo2] art. 38 n.º 1 (vigor 1900-01-01). When the taxpayer is at fault: tax due before the act and not paid before it, or an assessment that had to be requested and was not, within
the terms of 36.º. -/
def emFalta38 (deviaPagarAntes pagouAntes deviaPedir pediuNoPrazo : Bool) : Bool :=
  (deviaPagarAntes && !pagouAntes) || (deviaPedir && !pediuNoPrazo)

/-- Who started the late assessment. -/
inductive Iniciativa38 where
  | oficiosa (notificacao : Date)
  | doSujeitoPassivo (liquidacao : Date)

/-- Source: DL 287/2003 [anexo2] art. 38 n.os 1 e 2 (vigor 1900-01-01). Last day to pay a late assessment: 30 days from notification if made by the office,
the same day if requested by the taxpayer; compensatory interest and penalties are due in both cases. -/
def ultimoDia38 : Iniciativa38 → Date
  | .oficiosa n => addDays n 30
  | .doSujeitoPassivo l => l

/-- Source: DL 287/2003 [anexo2] art. 38 n.º 3 (vigor 1900-01-01). First day of default interest, when the debt certificate for enforced collection is also
issued: the day after the term of n.º 1 or 2, if the assessed tax was not paid by then. `none` = paid in time. -/
def jurosMoraDesde38 (i : Iniciativa38) (pago : Option Date) : Option Date :=
  let depois := some (addDays (ultimoDia38 i) 1)
  match pago with
  | some p => if p ≤ ultimoDia38 i then none else depois
  | none => depois

/-! ## 8. Annulment and refund: 44, 45, 46 -/

/-- Whole years of the eight counted from `inicio` still to run at `facto`: the year-blocks that begin on or after it. -/
def anosCompletosEmFalta (inicio facto : Date) : Nat :=
  ((List.range 8).filter fun k => decide (facto ≤ addYears inicio k)).length

/-- An eighth of the tax times the years, in eighths of a cent (so `imposto * anos`). -/
def anulado8 (imposto : Cents) (anos : Nat) : Int := imposto * anos

/-- The two ways of asking for the annulment. -/
inductive ViaDeAnulacao | reclamacao | impugnacaoJudicial
  deriving DecidableEq

/-- The year of 44.º n.º 1 after the two years of validity of 22.º n.º 4, before the end passes. -/
def fimNominal44 (liquidacao : Date) : Date := addYears (validade22 liquidacao) 1

/-- Source: DL 287/2003 [anexo2] art. 44 n.º 1 (vigor 1900-01-01). Last day to ask for the annulment
of IMT paid for an act that never took place.
Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27). The end passes to the next working
day. -/
def limitePedido44 (via : ViaDeAnulacao) (liquidacao : Date) : Date :=
  let fim := (fimNominal44 liquidacao).toDays
  ofDays (match via with
    | .reclamacao => shiftService fim
    | .impugnacaoJudicial => shiftCourt fim)

/-- The year ends on a holiday, 25 April 2025: the last day is Monday the 28th in both. In August
only the impugnação waits for the end of the judicial holidays. -/
example : [ViaDeAnulacao.reclamacao, .impugnacaoJudicial].map (limitePedido44 · ⟨2022, 4, 25⟩) =
      [⟨2025, 4, 28⟩, ⟨2025, 4, 28⟩] ∧
    [ViaDeAnulacao.reclamacao, .impugnacaoJudicial].map (limitePedido44 · ⟨2022, 8, 1⟩) =
      [⟨2025, 8, 1⟩, ⟨2025, 9, 1⟩] := by
  decide +kernel

/-- Source: DL 287/2003 [anexo2] art. 44 n.º 2 (vigor 1900-01-01). Amount annulled, in eighths of a cent: the whole tax, or, if the claimant had the goods delivered or
used them, an eighth of the tax for each whole year missing to eight on the day possession was abandoned. Reading: the eight years run from the start of the
possession or use. `posse` = (start, abandonment). -/
def anulado44 (imposto : Cents) (posse : Option (Date × Date)) : Int :=
  match posse with
  | none => 8 * imposto
  | some (inicio, abandono) => anulado8 imposto (anosCompletosEmFalta inicio abandono)

/-- If possession began after the assessment and ended by the end of the year of n.º 1, before that
end passes, at least five of the eight years are missing: 44.º n.º 2 then annuls no less than five
eighths. It does not cover a promise with tradição paid afterwards (36.º n.º 5), where possession
begins before the assessment. -/
theorem anulacao44_minimo_ate_fim_nominal (imposto : Cents) (h0 : 0 ≤ imposto)
    (liq inicio abandono : Date)
    (hl : liq.valid = true) (hi : inicio.valid = true) (h1 : liq ≤ inicio)
    (h2 : abandono ≤ fimNominal44 liq) :
    5 * imposto ≤ anulado44 imposto (some (inicio, abandono)) := by
  have key : ∀ k, 3 ≤ k → abandono ≤ addYears inicio k := fun k hk =>
    Nat.le_trans h2 (Nat.le_trans (Law.LGT.Deadlines.addYears_split_le liq 2 1)
      (addYears_mono hl hi h1 hk))
  have hn : 5 ≤ anosCompletosEmFalta inicio abandono := by
    have hr : List.range 8 = [0, 1, 2] ++ [3, 4, 5, 6, 7] := by decide
    have e : ([3, 4, 5, 6, 7].filter fun k => decide (abandono ≤ addYears inicio k)) = [3, 4, 5, 6, 7] := by
      simp [key]
    unfold anosCompletosEmFalta
    rw [hr, List.filter_append, e, List.length_append]
    simp
  show 5 * imposto ≤ imposto * _
  rw [Int.mul_comm 5]
  exact Int.mul_le_mul_of_nonneg_left (by omega) h0

/-- In the days that the judicial holidays add, only four years may be missing: possession from 1
August 2022 to 20 August 2025, with an impugnação still in time until 1 September. -/
example : anulado44 1 (some (⟨2022, 8, 1⟩, ⟨2025, 8, 20⟩)) = 4 ∧
    (⟨2025, 8, 20⟩ : Date) ≤ limitePedido44 .impugnacaoJudicial ⟨2022, 8, 1⟩ := by
  decide +kernel

/-- Source: DL 287/2003 [anexo2] art. 45 n.os 1 e 3 (vigor 1900-01-01). Amount annulled, in eighths of a cent, when a resolutive condition is met or the contract is resolved on
`facto`: an eighth of the tax per whole year missing to eight since the transfer. The eight years end at the close of the eighth anniversary (Código Civil 279.º c)), so a fact on that day is still
"antes de decorridos oito anos". `none` = eight years have passed and there is no claim. -/
def anulado45 (imposto : Cents) (transmissao facto : Date) : Option Int :=
  if facto ≤ addYears transmissao 8 then some (anulado8 imposto (anosCompletosEmFalta transmissao facto)) else none

/-- Source: DL 287/2003 [anexo2] art. 45 n.º 2 (vigor 1900-01-01). Last day of the reclamação or impugnação on these grounds: the period of the procedural code, in days or
in months (`fimDoPrazo` maps its starting date to its last day), runs from the resolutive fact, not from the assessment. -/
def limiteReclamacao45 (facto : Date) (fimDoPrazo : Date → Date) : Date := fimDoPrazo facto

/-- In the eighth year the resolution is still within 45.º n.º 1 but nothing is annulled: no whole year is missing (n.º 3). -/
theorem oitavo_ano_sem_anulacao (imposto : Cents) (t f : Date) (h7 : addYears t 7 < f) (h8 : f ≤ addYears t 8) :
    anulado45 imposto t f = some 0 := by
  have hz : anosCompletosEmFalta t f = 0 := by
    unfold anosCompletosEmFalta
    rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
    intro k hk
    have hk : k < 8 := List.mem_range.mp hk
    have h7' : (t.y + 7) * 10000 + t.m * 100 + min t.d (daysInMonth (t.y + 7) t.m) < f.key := h7
    have := dim_bounds (t.y + k) t.m
    have := dim_bounds (t.y + 7) t.m
    simp only [decide_eq_true_eq]
    intro hf
    have hf' : f.key ≤ (t.y + k) * 10000 + t.m * 100 + min t.d (daysInMonth (t.y + k) t.m) := hf
    by_cases e : k = 7
    · subst e; omega
    · omega
  simp [anulado45, h8, hz, anulado8]

example : anulado45 80000 ⟨2020, 3, 10⟩ ⟨2021, 3, 10⟩ = some (7 * 80000) := by decide
example : anulado45 80000 ⟨2020, 3, 10⟩ ⟨2021, 3, 11⟩ = some (6 * 80000) := by decide

/-- Source: DL 287/2003 [anexo2] art. 46 n.º 2 (vigor 1900-01-01). There is no annulment when the amount to annul is under 10 € (amount in eighths of a cent). -/
def semAnulacao46 (montante8 : Int) : Prop := montante8 < 8 * 1000

instance (x : Int) : Decidable (semAnulacao46 x) := inferInstanceAs (Decidable (_ < _))

/-- Source: DL 287/2003 [anexo2] art. 46 n.os 1 e 2 (vigor 1900-01-01). Refund, in eighths of a cent: the amount annulled, once the annulment is made by the office itself or by a final
decision of the competent body or court; nothing under 10 €. -/
def reembolso46 (anulacaoOficiosa decisaoTransitada : Bool) (montante8 : Int) : Int :=
  if (anulacaoOficiosa || decisaoTransitada) = true ∧ ¬ semAnulacao46 montante8 then montante8 else 0

/-- 32.º n.º 2 against 46.º n.º 2: a correction from 10 € to 24,99 € is not collected from the taxpayer but is annulled in the taxpayer's favour. -/
theorem acertos_entre_10_e_25 (x : Cents) : (semPagamento32 true x ∧ ¬ semAnulacao46 (8 * x)) ↔ 1000 ≤ x ∧ x < 2500 := by
  simp only [semPagamento32, semAnulacao46, if_true, Cents] at *
  omega

/-! ## 9. Cooperation duties: 48, 49, 51 -/

/-- Source: DL 287/2003 [anexo2] art. 48 n.os 1 e 4 (vigor 1900-01-01). Last day for the juízes de paz (conciliation records transferring real estate for consideration) and the court
secretaries (settlements, liquidations, partitions, divisions and preference judgments subject to IMT) to send what was drawn up or concluded on `ato`: the 15th of
the next month. Reading: "igualmente" in n.º 4 carries over the term of n.º 1. -/
def remessaTribunais48 (ato : Date) : Date := diaDoMesSeguinte ato 15

/-- Source: DL 287/2003 [anexo2] art. 48 n.º 2 (vigor 1900-01-01). The juiz de paz may hand over the conciliation record only after noting on it the number and date of the collection
document and the treasury where the IMT was paid, when IMT is due. -/
def podeEntregarAuto48 (imtDevido averbouNumeroDataETesouraria : Bool) : Bool := !imtDevido || averbouNumeroDataETesouraria

/-- Source: DL 287/2003 [anexo2] art. 48 n.º 3 (vigor 1900-01-01). Delivery of real estate to a preferente may be ordered only on a document proving that the difference of IMT is
paid or not due. -/
def podeOrdenarEntrega48 (provaDePagamento provaDeNaoSerDevida : Bool) : Bool := provaDePagamento || provaDeNaoSerDevida

/-- What the notary or other entity of 49.º n.º 1 is asked to do. -/
inductive Ato49 where
  | instrumentoQueOperaTransmissao         -- escritura, other notarial instrument, private document or its authentication
  | reconhecimentoDeAssinaturas (f : Facto2n3)
  deriving DecidableEq, Repr

/-- The acts covered by the prohibition: instruments that transfer real estate, and recognition of signatures only in the contracts of
2.º n.º 3 a) and b). -/
def abrangido49 : Ato49 → Bool
  | .instrumentoQueOperaTransmissao => true
  | .reconhecimentoDeAssinaturas f => f == .promessaComFaculdadeDeCeder || f == .cessaoDaPosicao

/-- Situation of the tax on the act. -/
inductive Imposto49 where
  | devido (liquidacaoDevePreceder : Bool)
  | isento
  deriving DecidableEq, Repr

/-- Source: DL 287/2003 [anexo2] art. 49 n.os 1, 2 e 3 (vigor 2020-04-01). Whether the entity may perform the act. If IMT is due and the assessment must precede the transfer it needs
the extract of the 19.º declaration with proof of collection or, if loss is alleged, a certificate or authenticated copy from the issuing services; in case of
exemption it must note it and demand the document that proves it (n.º 3 states a duty; it is treated here as a condition of the acts of n.º 1,
whether or not the assessment had to come first). -/
def podePraticar49 (a : Ato49) (i : Imposto49) (extratoEComprovativo alegaExtravio certidaoOuFotocopia averbaIsencao documentoIsencao : Bool) : Bool :=
  match i with
  | .devido precede => !(abrangido49 a && precede) || extratoEComprovativo || (alegaExtravio && certidaoOuFotocopia)
  | .isento => !abrangido49 a || (averbaIsencao && documentoIsencao)

/-- Source: DL 287/2003 [anexo2] art. 49 n.os 4 e 5 (vigor 2020-04-01). Last day to submit electronically the list of acts subject to or exempt from IMT, copies of irrevocable powers of attorney
to sell real estate and sub-delegations, and copies of divisions and partitions with real estate, made on `ato`: the 15th of the next month. The duty binds notaries and
also those who authenticate private documents or recognise signatures on them. -/
def submissao49 (ato : Date) : Date := diaDoMesSeguinte ato 15

/-- Source: DL 287/2003 [anexo2] art. 49 n.º 6 (vigor 2020-04-01). Joint liability for the tax of the notary of a public deed, or of whoever intervenes in a private authenticated document or
equivalent title: they collaborated in the failure to assess or collect, or did not demand the proof of payment or exemption when it was required. -/
def responsavelSolidario49 (notarioDaEscrituraOuInterveniente colaborouNaFalta documentoExigivel exigiuDocumento : Bool) : Bool :=
  notarioDaEscrituraOuInterveniente && (colaborouNaFalta || (documentoExigivel && !exigiuDocumento))

/-- Source: DL 287/2003 [anexo2] art. 51 n.º 1 (vigor 2015-01-01). The Foreign Affairs services may legalise a document proving a transfer, made abroad, of real estate in Portugal only if the IMT
collection document is presented, when due, and its number, date and treasury are noted. -/
def podeLegalizar51 (imtDevido documentoDeCobranca averbado : Bool) : Bool := !imtDevido || (documentoDeCobranca && averbado)

/-- Source: DL 287/2003 [anexo2] art. 51 n.º 2 (vigor 2015-01-01). Last day to send the list with an act legalised on `legalizacao`: 15 April, 15 July, 15 October or 15 January,
the first after the end of its quarter. -/
def remessa51 (legalizacao : Date) : Date :=
  if legalizacao.m ≤ 3 then ⟨legalizacao.y, 4, 15⟩
  else if legalizacao.m ≤ 6 then ⟨legalizacao.y, 7, 15⟩
  else if legalizacao.m ≤ 9 then ⟨legalizacao.y, 10, 15⟩
  else ⟨legalizacao.y + 1, 1, 15⟩

/-! ## 10. Preference of public bodies: 55 -/

/-- The value on which the tax should have been assessed exceeds the value taxed by at least 30 % or at least 5000 €. -/
def excessoBastante55 (valorTributado valorDevido : Cents) : Prop :=
  30 * valorTributado ≤ 100 * (valorDevido - valorTributado) ∨ 500000 ≤ valorDevido - valorTributado

/-- Source: DL 287/2003 [anexo2] art. 55 n.º 1 (vigor 2009-01-01). The State, local authorities and other public-law bodies, represented by the Ministério Público, may take the sale by
preference if the price was inaccurately stated or simulated, the tax was for that reason assessed below what was due, they apply to the common courts and prove
the minimum excess. -/
def podePreferir55 (pessoaColetivaPublica precoInexatoOuSimulado requereu provou : Bool) (valorTributado valorDevido : Cents) : Prop :=
  pessoaColetivaPublica = true ∧ precoInexatoOuSimulado = true ∧ requereu = true ∧ provou = true ∧
    valorTributado < valorDevido ∧ excessoBastante55 valorTributado valorDevido

/-- The 30 % test matters only up to a taxed value of 16 666,66 €; from there on 5000 € alone decides (1 % of a sale taxed on 500 000 €). -/
theorem limiar55 (t d : Cents) :
    (1666667 ≤ t → (excessoBastante55 t d ↔ 500000 ≤ d - t)) ∧
      (t ≤ 1666666 → (excessoBastante55 t d ↔ 30 * t ≤ 100 * (d - t))) := by
  unfold excessoBastante55
  simp only [Cents] at *
  omega

/-- 14.º n.º 6 against 55.º: at a market value of 50 000 € or more, some shortfall small enough for the valuation to be waived already reaches the 5000 € of 55.º (which
also requires an inaccurate or simulated price). Below that, a shortfall within the 10 % never reaches it. -/
theorem tolerancia14_e_limiar55 (m : Cents) (h0 : 0 < m) :
    (∃ d, podeDispensar14 true true d m ∧ excessoBastante55 d m) ↔ 5000000 ≤ m := by
  simp only [podeDispensar14, excessoBastante55, true_and, Cents] at *
  constructor
  · rintro ⟨d, h1, h2⟩; omega
  · intro h; exact ⟨m - 500000, by omega, by omega⟩

/-- Source: DL 287/2003 [anexo2] art. 55 n.º 2 (vigor 2009-01-01). Last day to bring the action: six months from the act or contract if the assessment preceded the transfer, otherwise
from the assessment. -/
def limiteAcao55 (liquidacaoPrecedeu : Bool) (ato liquidacao : Date) : Date :=
  passaFimEmJuizo (addMonths (if liquidacaoPrecedeu then ato else liquidacao) 6)

/-- The six months end on 10 August 2025, in the judicial holidays: the last day is 1 September. -/
example : limiteAcao55 true ⟨2025, 2, 10⟩ ⟨2025, 1, 6⟩ = ⟨2025, 9, 1⟩ := by decide +kernel

/-- Source: DL 287/2003 [anexo2] art. 55 n.º 2 (vigor 2009-01-01). The body in whose name the action is brought: the first to approach the Ministério Público (list in order of arrival). -/
def autorDaAcao55 {O : Type} (porOrdemDeChegada : List O) : Option O := porOrdemDeChegada.head?

/-- Source: DL 287/2003 [anexo2] art. 55 n.º 4 (vigor 2009-01-01). Deposit against which the goods are delivered: the price inaccurately stated or simulated plus the tax assessed on
the buyer displaced, so the State pays the false price and not the real one. -/
def deposito55 (precoDeclarado impostoLiquidadoAoPreferido : Cents) : Cents := precoDeclarado + impostoLiquidadoAoPreferido

end Law.Acts.DL_287_2003.P003
