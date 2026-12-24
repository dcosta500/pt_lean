import Law.Common
import Law.Prazos.Counting
import Law.Financeiro.CVM

/-!
# Código dos Valores Mobiliários: admission to trading, voluntary delisting, commodity position limits, CCP and settlement rules, investment advice, registration, safeguarding of client assets

## Articles formalized (all `DL 486/1999 [anexo]`)
* Admission: 229 (free float, size), 233 (who may ask, what the request needs), 234 and 235 (90 days,
  grounds of refusal, tacit refusal), 237 (concurrent requests, foreign prospectus), 238 (liability).
* 251-F voluntary delisting. 257-B, 257-C emission allowances: insider lists, managers' transactions.
* 257-E position limits, 257-H notice to other authorities.
* 258, 265, 269: central counterparty and settlement-system rules (15 working days).
* 294, 294-B investment advice and tied agents; 299, 303 registration and cancellation; 304-B codes of
  conduct; 304-C auditors; 305-E complaints; 305-G staff competence; 306, 306-C client assets.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`), the calendar is `Law.Prazos.Cal`. Periods against a private
  party (90 days of 234/235) follow the Código Civil, artigo 279.º (`ccEnd`). Before the CMVM the
  count is a parameter (`Contagem`), because the Code does not name it. The rule chosen is
  `.administrativa` (working days, CPA artigo 87.º) for the periods of a procedure: 251-F n.º 2, 299
  and the notice of 303 n.º 2, a step of the cancellation procedure. It is `.civil` for the duties
  outside a procedure: 294-B n.º 7 and 304-B. "Dias úteis" are Monday to Friday, not a holiday.
* 238 n.º 3 b): the two years are an outer limit ("cessa, em qualquer caso"), like a prescription,
  and do not move off a Sunday or holiday; the other reading moves them, as the three years of art.
  79 n.º 3 move (batch 002), because they limit an action. The six months are for an act in court,
  so their end passes from a Sunday, a holiday or the judicial holidays (Código Civil, artigo 279.º
  e)). The other reading: the right may be exercised out of court, and then the judicial holidays do
  not count. Art. 153 is read alike (batch 003).
* 251-F n.º 3: "no prazo de três meses após o deferimento" fixes the last day of the purchase; an
  earlier purchase, before the CMVM grants the delisting, is not excluded. It cannot come before
  the general meeting, because the shares are those held "à data da assembleia geral".
* "Imediatamente", "grau suficiente", "datas próximas", "adequado" and the like are named inputs.
* 229 n.º 3 does not name the denominator when the float is tested on all admitted shares: both the
  subscribed capital of the category and the admitted shares are kept (`Base229`).
* 251-F n.º 2: the 20 days run from the last of the resolutions (n.º 1 requires all of them). Votes are
  entered without plural voting (artigo 21.º-D n.º 5). n.º 4 reuses `minPrice` and the two readings of
  artigo 188.º n.º 4 from `Law.Financeiro.CVM`.
* 233 n.º 4 puts the duty to name a representative on "o emitente de valores mobiliários admitidos" who
  "solicita a admissão"; encoded for every request made by the issuer, whether or not it already has
  admitted securities (the other reading would exclude a first admission).
* Retention periods whose start the article does not state (257-C n.º 7, 303 n.º 4, 305-E n.º 2) take the
  start as an input.
* 257-B n.º 3 puts the duty to inform the CMVM of a deferral on "os emitentes" although the article
  deals with allowance market participants; encoded as written. EU law governs the participant (n.º 2).

## Findings
* `n237_so_remete_para_revogados` (outdated references): art. 237 n.os 1, 2 and 3 rest on «o
  disposto no artigo 145.º», «o disposto no artigo 147.º» and «o disposto no artigo 148.º», three
  articles that the DB gives as revoked by Lei 99-A/2021 art. 21 since 2022-01-01, while 237 was
  left in place. Only the references are claimed, not that the three paragraphs cannot operate.
  That would follow if they meant rules in force (`sem_reconhecimento_dinamico`, for n.º 2), but
  they can also be read as keeping the revoked texts, or as now pointing to the EU prospectus
  regime, which is not in the DB. No rule of the Code settles it. The text of Lei 99-A/2021 is not
  in the DB either, so it was not checked whether it has a transitional rule on these references.

## Drafting remark that depends on a literal reading
* `wam_literal`: 306-C n.º 8 b) caps the maturity of each instrument ("não superior a 397 dias") but
  wants a weighted average maturity that "seja de 60 dias". Read literally, a fund with a shorter
  (safer) average is excluded; read as a ceiling it is not.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Defects of the consolidated text (not of the law)
* 257-E n.º 6 a) prints a duty of the CMVM (the text of n.º 17 a)) in a list of exempt instruments. Lei
  99-A/2021, artigo 11.º, gave that wording to n.º 6 a) when n.º 6 was still the list of prior steps (now
  n.º 17), in force on the 30th day after 2021-12-31. DL 109-H/2021, artigo 5.º, rewrote the article with effect
  from 2022-02-28 (its artigo 23.º n.º 2 b)): n.º 3 revoked, n.º 6 a) an exemption. The consolidation
  applied the two in the opposite order. Both versions are given: `isentoImpresso`, `isentoDL109H`;
  `isencoes_diferem_sse` says exactly when they differ.
* 258 n.os 5 and 6 repeat 265 n.os 5 and 6 word for word, and n.º 4 is not the wording given by Lei
  99-A/2021, artigo 11.º, which adds no n.os 5 or 6 to 258. The substance encoded is the same.

## Left out
Declaratory or purely organisational text: 234 n.º 2, 257-B n.os 1, 4, 5, 257-C n.os 1, 5, 257-E
n.os 4 a) to c), 5 a) (aims and transparency of the limits), 8, 12,
258 n.os 1, 2, 265 n.º 2, 294 n.º 6, 294-B n.º 4 (who verifies), 304-C n.º 3, 305-G n.os 2 a), b), e) and 4,
306 n.os 6, 7, and the detail of the lists in 306 n.º 11 and 306-C n.º 4.
-/

namespace Law.Acts.DL_486_1999.P004
open Law Law.Prazos Law.Date

/-! ## Counting -/

/-- How a period in days before the CMVM is counted: Código Civil (running days) or CPA (working days). -/
inductive Contagem | civil | administrativa
  deriving DecidableEq

/-- Last day of a period of `n` days that starts with an event on day `s`. -/
def fim (r : Contagem) (C : Cal) (s n : Nat) : Nat :=
  match r with
  | .civil => ccEnd C s n
  | .administrativa => cpaEnd C false s n

/-- Last day of a period of `k` months that starts on `t` (corresponding day, moved off a Sunday or holiday). -/
def fimMeses (C : Cal) (t : Date) (k : Nat) : Nat := roll (ccOpen C) (addMonths t k).toDays

/-- A notice on day `s` is given at least `n` days before day `d`. The days count back from `d`,
which is excluded; in working days there are `n` of them from `s`, which counts, to the eve of `d`.

Source: DL 47344/1966 [anexo] art. 279 b) (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def antecedencia (r : Contagem) (C : Cal) (s n d : Nat) : Prop :=
  match r with
  | .civil => s + n ≤ d
  | .administrativa => addC C.biz (s - 1) n < d

/-! ## Art. 229: admission of shares -/

/-- Denominator of the free float when the test is made on all admitted shares (n.º 3). -/
inductive Base229 | capitalDaCategoria | acoesAdmitidas

structure PedidoAcoes where
  /-- The market forms an official price ("mercado que forme cotação oficial"). -/
  cotacaoOficial : Bool
  /-- Shares covered by the request, and those of them held by the public. -/
  pedidas : Nat
  pedidasPublico : Nat
  /-- Shares of the same category already admitted, and those of them held by the public (0 if none). -/
  jaAdmitidas : Nat
  jaAdmitidasPublico : Nat
  /-- Subscribed capital represented by the category, in number of shares. -/
  capitalCategoria : Nat
  /-- n.º 2 b): the operator considers that the market works regularly with a lower percentage. -/
  entidadeAceitaMenos : Bool
  /-- n.º 2 b) i) to iii), as applied by the operator. -/
  acoesPublicoSuficientes : Bool
  acionistasSuficientes : Bool
  valorPublicoSuficiente : Bool
  /-- Foreseen market capitalisation in cents; `none` if it cannot be determined. -/
  capitalizacao : Option Cents
  /-- Capital and reserves, including the result of the last financial year, in cents. -/
  capitaisReservas : Cents

/-- Source: DL 486/1999 [anexo] art. 229 n.º 2 a), n.º 3 (vigor 2026-09-01). Public float of at least 10 %:
on the shares requested, against the subscribed capital of the category; if shares of the category are
already admitted, on all admitted shares (old and new). -/
def dispersaoDezPorCento (b : Base229) (p : PedidoAcoes) : Prop :=
  if p.jaAdmitidas = 0 then p.capitalCategoria ≤ 10 * p.pedidasPublico
  else match b with
    | .capitalDaCategoria => p.capitalCategoria ≤ 10 * (p.pedidasPublico + p.jaAdmitidasPublico)
    | .acoesAdmitidas => p.pedidas + p.jaAdmitidas ≤ 10 * (p.pedidasPublico + p.jaAdmitidasPublico)

/-- Source: DL 486/1999 [anexo] art. 229 n.º 2 (vigor 2026-09-01). Adequate float: 10 %, or the operator accepts
a lower percentage and applies at least one of the three criteria of b). -/
def dispersaoAdequada (b : Base229) (p : PedidoAcoes) : Prop :=
  dispersaoDezPorCento b p ∨
  (p.entidadeAceitaMenos ∧
    (p.acoesPublicoSuficientes ∨ p.acionistasSuficientes ∨ p.valorPublicoSuficiente))

/-- Source: DL 486/1999 [anexo] art. 229 n.º 1 b) (vigor 2026-09-01). Foreseen capitalisation of at least
1 million euros or, only if it cannot be determined, capital and reserves of at least that amount. -/
def dimensaoMinima (p : PedidoAcoes) : Prop :=
  match p.capitalizacao with
  | some c => 100000000 ≤ c
  | none => 100000000 ≤ p.capitaisReservas

/-- Source: DL 486/1999 [anexo] art. 229 n.ºs 1, 4 (vigor 2026-09-01). Shares may be admitted to a market forming an
official price only with adequate float and minimum size; the size test falls away for shares of a
category already admitted. -/
def requisitos229 (b : Base229) (p : PedidoAcoes) : Prop :=
  p.cotacaoOficial = true →
    dispersaoAdequada b p ∧ (p.jaAdmitidas = 0 → dimensaoMinima p)

/-- Admitted shares are part of the category, so measuring against its capital is the stricter reading of n.º 3. -/
theorem base_capital_mais_exigente (p : PedidoAcoes) (h : p.pedidas + p.jaAdmitidas ≤ p.capitalCategoria)
    (hd : dispersaoAdequada .capitalDaCategoria p) : dispersaoAdequada .acoesAdmitidas p := by
  unfold dispersaoAdequada dispersaoDezPorCento at *
  rcases hd with hd | hd
  · left
    split at hd
    · simp_all
    · rename_i h0; simp only [h0, if_false]; omega
  · exact Or.inr hd

/-! ## Art. 233: the request -/

inductive Requerente
  | emitente
  /-- Holders of `detidos` of the `emitidos` securities issued, all of the same category. -/
  | titulares (detidos emitidos : Nat)
  | igcp
  | outro
  deriving DecidableEq

structure Pedido233 where
  requerente : Requerente
  /-- The issuer already has securities admitted to a regulated market. -/
  emitenteJaAdmitido : Bool
  /-- Bonds issued by the Portuguese State. -/
  obrigacoesDoEstado : Bool
  /-- Filed with the operator of the market, with the evidence of the requirements. -/
  instruidoNaEntidadeGestora : Bool
  requisitosReunidos : Bool
  /-- The issuer says how and by when the missing requirements will be met. -/
  emitenteIndicaComoEPrazos : Bool
  /-- Copy, with the documents for the approval of the prospectus, sent to the CMVM. -/
  copiaCMVM : Bool
  /-- Representative with sufficient powers towards the market and the CMVM. -/
  representanteNomeado : Bool

/-- Source: DL 486/1999 [anexo] art. 233 n.º 1 (vigor 2022-01-01). Who may apply: the issuer; holders of at least
10 % of the securities of the category, if the issuer already has admitted securities; the IGCP for State bonds. -/
def legitimidade233 (p : Pedido233) : Prop :=
  match p.requerente with
  | .emitente => True
  | .titulares d e => p.emitenteJaAdmitido = true ∧ 0 < e ∧ e ≤ 10 * d
  | .igcp => p.obrigacoesDoEstado = true
  | .outro => False

/-- Source: DL 486/1999 [anexo] art. 233 n.ºs 1–4 (vigor 2022-01-01). Regular request: entitled applicant, evidence,
copy to the CMVM; requirements met or a plan by the issuer; an issuer who applies names a representative. -/
def pedidoRegular (p : Pedido233) : Prop :=
  legitimidade233 p ∧ p.instruidoNaEntidadeGestora ∧ p.copiaCMVM ∧
  (p.requisitosReunidos ∨ p.emitenteIndicaComoEPrazos) ∧
  (p.requerente = .emitente → p.representanteNomeado = true)

/-! ## Arts. 234 and 235: decision and refusal -/

/-- Source: DL 486/1999 [anexo] art. 234 n.º 1 (vigor 2007-11-01). Last day for the operator to admit or refuse:
90 days after the request is filed. -/
def termoDecisao (C : Cal) (pedido : Nat) : Nat := ccEnd C pedido 90

structure Decisao234 where
  dia : Nat
  admite : Bool
  notificadaImediatamente : Bool
  /-- Decision of admission disclosed, and sent to the CMVM with the securities, their features and how to get the prospectus. -/
  divulgada : Bool
  comunicadaCMVM : Bool
  /-- Admitted without the consent of the issuer (artigo 205.º n.º 2). -/
  semConsentimentoDoEmitente : Bool
  emitenteInformado : Bool

/-- Source: DL 486/1999 [anexo] art. 234 n.ºs 1, 3, 4 (vigor 2007-11-01). Duties of the operator: decide in time and
notify the applicant at once; if it admits, disclose and tell the CMVM, and tell an issuer that did not consent. -/
def cumpre234 (C : Cal) (pedido : Nat) (d : Decisao234) : Prop :=
  d.dia ≤ termoDecisao C pedido ∧ d.notificadaImediatamente ∧
  (d.admite = true → d.divulgada ∧ d.comunicadaCMVM ∧
    (d.semConsentimentoDoEmitente = true → d.emitenteInformado = true))

structure Fundamentos235 where
  /-- a) requirements of the law, regulations or market rules not met -/
  requisitosEmFalta : Bool
  /-- b) duties breached in other markets, in Portugal or abroad, where the securities are admitted -/
  deveresIncumpridosNoutrosMercados : Bool
  /-- c) the interest of investors advises against it, given the situation of the issuer -/
  interesseDosInvestidores : Bool

/-- Source: DL 486/1999 [anexo] art. 235 n.º 1 (vigor 2007-11-01). Admission may be refused only on ground a), b) or c). -/
def recusaPermitida (f : Fundamentos235) : Prop :=
  f.requisitosEmFalta ∨ f.deveresIncumpridosNoutrosMercados ∨ f.interesseDosInvestidores

/-- Source: DL 486/1999 [anexo] art. 235 n.º 2 (vigor 2007-11-01). If a defect can be cured, the operator must notify
the applicant to cure it within a reasonable period that it sets. -/
def cumpreConvite (vicioSanavel notificado prazoRazoavelFixado : Bool) : Prop :=
  vicioSanavel = true → notificado = true ∧ prazoRazoavelFixado = true

/-- Source: DL 486/1999 [anexo] art. 235 n.º 3 (vigor 2007-11-01). On day `hoje`, admission is deemed refused if the 90
days after the request are over and no decision was notified to the applicant within them. -/
def recusaTacita (C : Cal) (pedido : Nat) (notificacao : Option Nat) (hoje : Nat) : Prop :=
  termoDecisao C pedido < hoje ∧ ∀ n, notificacao = some n → termoDecisao C pedido < n

/-- The decision has to be taken, but the silence rule looks at the notification: an admission decided in
time on day `d` and notified on day `n` is nevertheless deemed refused exactly when `n` falls after the term. -/
theorem admissao_em_prazo_recusada (C : Cal) (p d n hoje : Nat) (hn : n ≤ hoje) :
    (d ≤ termoDecisao C p ∧ recusaTacita C p (some n) hoje) ↔
      (d ≤ termoDecisao C p ∧ termoDecisao C p < n) := by
  unfold recusaTacita
  constructor
  · rintro ⟨h1, _, h3⟩; exact ⟨h1, h3 n rfl⟩
  · rintro ⟨h1, h2⟩
    refine ⟨h1, by omega, ?_⟩
    intro m hm; injection hm with hm; omega

/-! ## Art. 237: concurrent requests and foreign prospectuses -/

/-- Articles 145.º to 148.º, all revoked by Lei 99-A/2021, artigo 21.º. The 146.º is not named by
237. -/
def revogadosEm2022 : List Nat := [145, 146, 147, 148]

/-- Source: DL 486/1999 [anexo] art. 237 n.º 1 (vigor 2007-11-01). Artigo 145.º applies when requests for the same
category are filed at the same time or on close dates in Portugal and in another Member State. -/
def pedidosConcorrentes (mesmaCategoria simultaneosOuProximos bolsaPT bolsaOutroEM : Bool) : Bool :=
  mesmaCategoria && simultaneosOuProximos && bolsaPT && bolsaOutroEM

/-- Source: DL 486/1999 [anexo] art. 237 n.ºs 1–3 (vigor 2007-11-01). Articles to which 237 sends the case:
145.º for concurrent requests, 147.º for a foreign offer prospectus, 148.º always. -/
def remissoes237 (concorrentes prospetoEstrangeiro : Bool) : List Nat :=
  (if concorrentes then [145] else []) ++ (if prospetoEstrangeiro then [147] else []) ++ [148]

/-- Whether a reference means the rule in force on the day, or the text as it stood. -/
inductive Remissao | dinamica | estatica

/-- Source: DL 486/1999 [anexo] art. 237 n.º 2 (vigor 2007-11-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. The CMVM recognises the prospectus of a public offer made in the
three months before the request, approved by an authority of another Member State "em conformidade
com o disposto no artigo 147.º". -/
def prospetoReconhecido (r : Remissao) (oferta pedido : Date)
    (aprovadoOutroEM conforme147 : Bool) : Prop :=
  (mesesAntes pedido 3).toDays ≤ oferta.toDays ∧ oferta.toDays ≤ pedido.toDays ∧
  aprovadoOutroEM = true ∧
  (match r with
   | .dinamica => 147 ∉ revogadosEm2022 ∧ conforme147 = true
   | .estatica => conforme147 = true)

/-- Request on 31 May: an offer of 28 February is within the three months, and one of the 27th is
not. -/
example :
    prospetoReconhecido .estatica ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ true true ∧
    ¬ prospetoReconhecido .estatica ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ true true := by
  simp [prospetoReconhecido]
  decide

/-- Every article to which 237 sends the case, in every case, is on the list of those revoked by
Lei 99-A/2021 art. 21; 237 itself was left in place. -/
theorem n237_so_remete_para_revogados (c p : Bool) :
    ∀ a ∈ remissoes237 c p, a ∈ revogadosEm2022 := by
  cases c <;> cases p <;> decide

/-- If the reference means the rule in force, "em conformidade com o disposto no artigo 147.º" can
never be met, and no foreign prospectus is recognised under n.º 2. If it keeps the revoked text,
the test is only `conforme147`. -/
theorem sem_reconhecimento_dinamico (o p : Date) (a c : Bool) :
    ¬ prospetoReconhecido .dinamica o p a c := by
  rintro ⟨_, _, _, h, _⟩; exact h (by decide)

/-! ## Art. 238: admission prospectus -/

/-- The persons of artigo 149.º n.º 1, by alínea (e) and g) are revoked). -/
inductive Pessoa149
  | a_oferente | b_emitente | c_garante | d_administracao | f_fiscalizacao | h_revisor | i_nomeadas
  deriving DecidableEq

/-- Source: DL 486/1999 [anexo] art. 238 n.º 3 a) (vigor 2026-09-01). Persons liable for the admission prospectus:
alíneas b), d), f), h) and i) of artigo 149.º n.º 1; not the offeror nor the guarantor. -/
def responsavel238 : Pessoa149 → Bool
  | .a_oferente | .c_garante => false
  | .b_emitente | .d_administracao | .f_fiscalizacao | .h_revisor | .i_nomeadas => true

/-- Source: DL 486/1999 [anexo] art. 238 n.º 1 (vigor 2026-09-01). Articles applied, with adaptations, to the admission prospectus. -/
def aplicaveis238 : List String :=
  ["121", "122", "149", "150", "151", "152", "153", "154", "163-A"]

/-- Damages can be claimed on day `x` only within six months after the defect of the prospectus or
amendment is known and, in any case, within two years from the disclosure of the one that contains
the wrong information. The six months pass as for an act in court; the two years do not move.

Source: DL 486/1999 [anexo] art. 238 n.º 3 b) (vigor 2026-09-01); DL 47344/1966 [anexo] art. 279
c), e) (vigor 1900-01-01). -/
def indemnizacaoEmPrazo (C : Cal) (conhecimento divulgacao : Date) (x : Nat) : Prop :=
  x ≤ ccEndJuizo C (addMonths conhecimento 6).toDays 0 ∧ x ≤ (addMonths divulgacao 24).toDays

/-- Known on 2 February 2026, the six months end in the judicial holidays: the last day is 1
September. -/
example : indemnizacaoEmPrazo pt ⟨2026, 2, 2⟩ ⟨2026, 1, 1⟩ (toDays ⟨2026, 9, 1⟩) ∧
    ¬ indemnizacaoEmPrazo pt ⟨2026, 2, 2⟩ ⟨2026, 1, 1⟩ (toDays ⟨2026, 9, 2⟩) := by
  unfold indemnizacaoEmPrazo
  decide +kernel

/-- Whoever learns of the defect after the two years never has the six months. -/
theorem conhecimento_tardio (C : Cal) (con div : Date)
    (h : (addMonths div 24).toDays < con.toDays) (x : Nat)
    (hx : con.toDays ≤ x) : ¬ indemnizacaoEmPrazo C con div x := by
  rintro ⟨_, h2⟩; omega

/-! ## Art. 251-F: voluntary delisting -/

/-- At least 90 % of the total. -/
def noventa (favor total : Nat) : Prop := 9 * total ≤ 10 * favor

/-- A shareholder, with the shares held on the day of the general meeting. -/
structure Acionista where
  acoes : Nat
  votouAFavor : Bool

def somaSe (f : Acionista → Bool) : List Acionista → Nat
  | [] => 0
  | a :: l => (if f a then a.acoes else 0) + somaSe f l

/-- Source: DL 486/1999 [anexo] art. 251-F n.º 1 (vigor 1900-01-01). The issuer of shares admitted to a regulated market
in Portugal or traded on an MTF may ask for delisting if resolved by 90 % of the votes of the whole
share capital (not of those present) and, in each meeting of holders of special shares so traded and of
securities giving a right to shares, by 90 % of the securities. `especiais` lists (favour, total). -/
def exclusaoDeliberada (admitidasOuMTF : Bool) (favor votosCapital : Nat) (especiais : List (Nat × Nat)) : Prop :=
  admitidasOuMTF = true ∧ noventa favor votosCapital ∧ ∀ m ∈ especiais, noventa m.1 m.2

/-- Source: DL 486/1999 [anexo] art. 251-F n.º 2 (vigor 1900-01-01). The request reaches the CMVM within 20 days from the
resolutions (counted from the last: day `ag` of the general meeting, days `outras` of the others). -/
def requerimentoEmPrazo (r : Contagem) (C : Cal) (ag : Nat) (outras : List Nat) (requerimento : Nat) : Prop :=
  requerimento ≤ fim r C (outras.foldl max ag) 20

/-- Who buys: the company, or a shareholder or third party bound since day `vinculo`. -/
inductive Adquirente
  | sociedade
  | indicado (vinculo : Nat)

/-- Source: DL 486/1999 [anexo] art. 251-F n.º 3 (vigor 1900-01-01). Shares to be bought: those held on the day of the
general meeting by shareholders who did not vote for the delisting (against, abstaining or absent). -/
def acoesAAdquirir (l : List Acionista) : Nat := somaSe (fun a => !a.votouAFavor) l

/-- The company buys, or names someone bound by the day of the general meeting; the last day of the
purchase is three months after the CMVM grants the delisting, and an earlier one is not excluded,
unless it comes before the general meeting (day `ag`).

Source: DL 486/1999 [anexo] art. 251-F n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def aquisicaoRegular (C : Cal) (ag : Nat) (quem : Adquirente) (deferimento : Date) (compra : Nat) : Prop :=
  (match quem with | .sociedade => True | .indicado v => v ≤ ag) ∧
  ag ≤ compra ∧ compra ≤ fimMeses C deferimento 3

/-- General meeting on 20 April 2026, granted on 15 June: a purchase of 12 June is regular, the last
day is 15 September, and a purchase of 17 April does not count. -/
example :
    let ag := toDays ⟨2026, 4, 20⟩
    aquisicaoRegular pt ag .sociedade ⟨2026, 6, 15⟩ (toDays ⟨2026, 6, 12⟩) ∧
    aquisicaoRegular pt ag .sociedade ⟨2026, 6, 15⟩ (toDays ⟨2026, 9, 15⟩) ∧
    ¬ aquisicaoRegular pt ag .sociedade ⟨2026, 6, 15⟩ (toDays ⟨2026, 9, 16⟩) ∧
    ¬ aquisicaoRegular pt ag .sociedade ⟨2026, 6, 15⟩ (toDays ⟨2026, 4, 17⟩) := by
  unfold aquisicaoRegular
  decide +kernel

/-- Source: DL 486/1999 [anexo] art. 251-F n.º 4 (vigor 1900-01-01). Minimum price per share under artigo 188.º, with the
disclosure of the notice of the general meeting as reference date: `a` highest price paid and `b` weighted
average price in the six months before it, or the expert price `e`; `prevaleceA` picks the reading of
artigo 188.º n.º 4 (`expertPriceA` or `expertPriceB`). -/
def contrapartidaMinima (prevaleceA : Bool) (a b : Cents) (perito : Option Cents) : Cents :=
  match perito with
  | none => Law.Financeiro.CVM.minPrice a b
  | some e => if prevaleceA then Law.Financeiro.CVM.expertPriceA a b e
              else Law.Financeiro.CVM.expertPriceB a b e

/-- Source: DL 486/1999 [anexo] art. 251-F n.º 4 (vigor 1900-01-01). The price is paid in cash, is at least the minimum,
and is secured by a bank guarantee or a cash deposit in a credit institution. -/
def contrapartidaRegular (minimo preco : Cents) (emDinheiro garantiaBancaria depositoEmInstituicao : Bool) : Prop :=
  emDinheiro = true ∧ minimo ≤ preco ∧ (garantiaBancaria = true ∨ depositoEmInstituicao = true)

theorem somaSe_split (l : List Acionista) :
    somaSe (fun a => a.votouAFavor) l + somaSe (fun a => !a.votouAFavor) l = somaSe (fun _ => true) l := by
  induction l with
  | nil => rfl
  | cons a l ih => cases h : a.votouAFavor <;> simp [somaSe, h] <;> omega

/-- Where every share carries one vote, the exit offer never covers more than 10 % of the shares. (With
non-voting shares the bound is on votes only, so the offer can be larger.) -/
theorem saida_no_maximo_dez_por_cento (l : List Acionista)
    (h : noventa (somaSe (fun a => a.votouAFavor) l) (somaSe (fun _ => true) l)) :
    10 * acoesAAdquirir l ≤ somaSe (fun _ => true) l := by
  have := somaSe_split l
  unfold noventa at h; unfold acoesAAdquirir; omega

/-! ## Arts. 257-B and 257-C: emission allowances -/

inductive Sujeito257
  | emitente
  | participanteLicencas
  | plataformaLeiloes
  | leiloeiro
  | supervisorLeiloes
  /-- Persons acting in the name or on behalf of one of the previous four. -/
  | pessoaPorConta
  | dirigente
  deriving DecidableEq

/-- Source: DL 486/1999 [anexo] art. 257-B n.º 3 (vigor 2022-01-01). As written, "os emitentes" inform the CMVM, with
reasons, of the decision to defer the disclosure of inside information. -/
def informaDiferimento : Sujeito257 → Bool
  | .emitente => true
  | _ => false

/-- Source: DL 486/1999 [anexo] art. 257-B n.º 7 (vigor 2022-01-01). Who must (a) inform the persons on the insider list of
the consequences of passing on or misusing the information and (b) obtain their written confirmation. -/
def informaEObtemConfirmacao : Sujeito257 → Bool
  | .participanteLicencas | .plataformaLeiloes | .leiloeiro | .supervisorLeiloes | .pessoaPorConta => true
  | .emitente | .dirigente => false

/-- Source: DL 486/1999 [anexo] art. 257-B n.º 8 (vigor 2022-01-01). Who must keep the written confirmation. -/
def conservaConfirmacao : Sujeito257 → Bool
  | .participanteLicencas | .plataformaLeiloes | .leiloeiro | .supervisorLeiloes => true
  | .pessoaPorConta | .emitente | .dirigente => false

/-- Source: DL 486/1999 [anexo] art. 257-B n.º 8 (vigor 2022-01-01). On day `x` the confirmation must still be kept: five
years from the end of the reason for being on the list (`none`: the reason still exists). -/
def confirmacaoAConservar (s : Sujeito257) (cessacao : Option Date) (x : Nat) : Prop :=
  conservaConfirmacao s = true ∧ ∀ c, cessacao = some c → x ≤ (addMonths c 60).toDays

/-- The only persons who must obtain the confirmation but need not keep it are those acting for another. -/
theorem obtem_sem_conservar (s : Sujeito257) :
    (informaEObtemConfirmacao s = true ∧ conservaConfirmacao s = false) ↔ s = .pessoaPorConta := by
  cases s <;> decide

/-- Source: DL 486/1999 [anexo] art. 257-C n.º 4 (vigor 2022-01-01). Who draws up the list of managers and of persons
closely related to them. -/
def elaboraListaDirigentes : Sujeito257 → Bool
  | .participanteLicencas | .plataformaLeiloes | .leiloeiro | .supervisorLeiloes => true
  | .pessoaPorConta | .emitente | .dirigente => false

/-- Source: DL 486/1999 [anexo] art. 257-C n.º 7 (vigor 2022-01-01). The same entities and the managers keep a copy of the
notification of n.º 5 for five years; the article does not say from when (`inicio`). -/
def copiaNotificacaoAConservar (s : Sujeito257) (inicio : Date) (x : Nat) : Prop :=
  (elaboraListaDirigentes s = true ∨ s = .dirigente) ∧
  inicio.toDays ≤ x ∧ x ≤ (addMonths inicio 60).toDays

/-! ## Art. 257-E: position limits in commodity derivatives -/

/-- Source: DL 486/1999 [anexo] art. 257-E n.º 2 (vigor 2022-01-01). Critical or significant: the open interest (sum of the
net positions of the final holders) is on average at least 300 000 lots over one year. `abertas` lists the
open interest of each observation of the year. -/
def criticoOuSignificativo (abertas : List Nat) : Prop :=
  abertas ≠ [] ∧ 300000 * abertas.length ≤ abertas.sum

structure Derivado where
  agricola : Bool
  /-- Critical or significant, see `criticoOuSignificativo`. -/
  critico : Bool
  negociadoEmPlataforma : Bool
  /-- OTC contract economically equivalent to one traded on a venue. -/
  otcEquivalente : Bool
  /-- Held by a non-financial entity; held on behalf of one. -/
  detidoPorNaoFinanceira : Bool
  porContaDeNaoFinanceira : Bool
  /-- Held by, or on behalf of, a financial entity of a predominantly commercial group that acts for a
  non-financial entity of the group. -/
  financeiraDeGrupoComercial : Bool
  /-- Objectively reduces the risks directly related to the commercial activity of that non-financial entity. -/
  reduzRiscosComerciais : Bool
  /-- Transactions made to meet an obligation to provide liquidity to a venue. -/
  obrigacaoDeLiquidez : Bool
  titularizado : Bool
  /-- Underlying listed in artigo 2.º n.º 1 e) ii) or f). -/
  subjacenteEiiOuF : Bool

/-- Source: DL 486/1999 [anexo] art. 257-E n.º 1 (vigor 2022-01-01). Derivatives subject to the limits: agricultural, or
critical or significant, traded on a venue or OTC and economically equivalent. -/
def sujeitoALimites (d : Derivado) : Bool :=
  (d.agricola || d.critico) && (d.negociadoEmPlataforma || d.otcEquivalente)

/-- Source: DL 486/1999 [anexo] art. 257-E n.º 7 (vigor 2022-01-01). A group is predominantly commercial if its main
activity is none of: investment services, banking activity, market making in commodity derivatives. -/
def grupoEssencialmenteComercial (servicosInvestimento atividadeBancaria criacaoDeMercado : Bool) : Bool :=
  !(servicosInvestimento || atividadeBancaria || criacaoDeMercado)

/-- Source: DL 486/1999 [anexo] art. 257-E n.º 6 b), c), d) (vigor 2022-01-01). Exempt: hedges by a financial entity of a
predominantly commercial group, mandatory liquidity provision, certain securitised derivatives. -/
def isentoBCD (d : Derivado) : Bool :=
  (d.financeiraDeGrupoComercial && d.reduzRiscosComerciais) || d.obrigacaoDeLiquidez ||
  (d.titularizado && d.subjacenteEiiOuF)

/-- Source: DL 486/1999 [anexo] art. 257-E n.ºs 3, 6 (vigor 2022-01-01). Exemptions in the consolidated text as printed:
n.º 3 (hedges held by a non-financial entity) and n.º 6 b) to d); the printed n.º 6 a) exempts nothing. -/
def isentoImpresso (d : Derivado) : Bool :=
  (d.detidoPorNaoFinanceira && d.reduzRiscosComerciais) || isentoBCD d

/-- Exemptions in the wording of DL 109-H/2021, artigo 5.º, in force on 2022-02-28: n.º 3 revoked; n.º 6 a) exempts
hedges held by a non-financial entity "ou por sua conta". -/
def isentoDL109H (d : Derivado) : Bool :=
  ((d.detidoPorNaoFinanceira || d.porContaDeNaoFinanceira) && d.reduzRiscosComerciais) || isentoBCD d

/-- The two versions differ exactly for hedges held by someone else on behalf of a non-financial entity
and not exempt under b) to d); there the printed text is the stricter one. -/
theorem isencoes_diferem_sse (d : Derivado) :
    isentoImpresso d ≠ isentoDL109H d ↔
      (d.porContaDeNaoFinanceira = true ∧ d.reduzRiscosComerciais = true ∧
        d.detidoPorNaoFinanceira = false ∧ isentoBCD d = false) := by
  unfold isentoImpresso isentoDL109H
  cases d.detidoPorNaoFinanceira <;> cases d.porContaDeNaoFinanceira <;>
    cases d.reduzRiscosComerciais <;> cases isentoBCD d <;> decide

/-- Net position (lots; short positions negative) in one contract counted towards the limit. -/
def posicaoLiquida (isento : Derivado → Bool) (l : List (Derivado × Int)) : Int :=
  ((l.filter fun p => sujeitoALimites p.1 && !isento p.1).map (·.2)).sum

/-- Source: DL 486/1999 [anexo] art. 257-E n.ºs 4, 5 b) (vigor 2022-01-01). For each contract, the net position of a person is
added to that of its group and may not exceed the quantitative limit set by the CMVM. `isento` is the
version of the exemptions. -/
def respeitaLimite (isento : Derivado → Bool) (proprias grupo : List (Derivado × Int)) (limite : Nat) : Prop :=
  (posicaoLiquida isento (proprias ++ grupo)).natAbs ≤ limite

/-- Source: DL 486/1999 [anexo] art. 257-E n.º 9 (vigor 2022-01-01). A single limit, set by the authority of the venue with
the largest volume, applies to contracts with the same underlying and features traded on venues of more
than one jurisdiction; for agricultural ones, only if traded in relevant volumes. -/
def exigeLimiteUnico (d : Derivado) (mesmoAtivoECaracteristicas variasJurisdicoes volumesRelevantes : Bool) : Bool :=
  mesmoAtivoECaracteristicas && variasJurisdicoes && ((d.agricola && volumesRelevantes) || d.critico)

/-- Source: DL 486/1999 [anexo] art. 257-E n.ºs 10, 11 (vigor 2022-01-01). In the case of n.º 9 the CMVM consults the other
authorities if it is the central one; if consulted, it states its reasoned disagreement in writing when it
finds that the proposed limits do not respect n.os 1, 2 and 4. -/
def cumpreLimiteUnico (cmvmCentral consultouOutras cmvmConsultada limitesConformes posicaoEscrita : Bool) : Prop :=
  (cmvmCentral = true → consultouOutras = true) ∧
  (cmvmConsultada = true → limitesConformes = false → posicaoEscrita = true)

structure LimiteEspecial where
  circunstanciasExcecionais : Bool
  necessarioEProporcional : Bool
  /-- Intention sent to ESMA before imposing the limit, and its opinion taken into account. -/
  comunicadoESMA : Bool
  parecerTidoEmConta : Bool
  parecerFavoravel : Bool
  /-- Published on the CMVM site; with the reasons for departing from the ESMA opinion. -/
  publicado : Bool
  fundamentacaoPublicada : Bool
  inicio : Date
  /-- Length in months, and number of renewals for an equivalent period. -/
  meses : Nat
  renovacoes : Nat

/-- Source: DL 486/1999 [anexo] art. 257-E n.ºs 13, 14, 16 (vigor 2022-01-01). Stricter limits: exceptional circumstances,
necessity, prior notice to ESMA, publication, and at most six months at a time. -/
def limiteEspecialRegular (l : LimiteEspecial) : Prop :=
  l.circunstanciasExcecionais ∧ l.necessarioEProporcional ∧ l.comunicadoESMA ∧ l.parecerTidoEmConta ∧
  l.publicado ∧ (l.parecerFavoravel = false → l.fundamentacaoPublicada = true) ∧ l.meses ≤ 6

/-- Source: DL 486/1999 [anexo] art. 257-E n.º 16 b) (vigor 2022-01-01). The stricter limit lapses by itself at the end of its
period, unless renewed for further equivalent periods. -/
def limiteEspecialVigente (l : LimiteEspecial) (x : Nat) : Prop :=
  l.inicio.toDays ≤ x ∧ x ≤ (addMonths l.inicio (l.meses * (l.renovacoes + 1))).toDays

/-- Source: DL 486/1999 [anexo] art. 257-E n.ºs 17, 18 (vigor 2022-01-01). Before the regulation the CMVM sends the limits to
ESMA and considers its opinion (it may also consult the supervisor of the underlying market); if it departs
from the opinion it sends its reasons to ESMA and publishes them. -/
def regulamentoRegular (comunicouESMA considerouParecer conformeAoParecer justificouESMA publicouRazoes : Bool) : Prop :=
  comunicouESMA = true ∧ considerouParecer = true ∧
  (conformeAoParecer = false → justificouESMA = true ∧ publicouRazoes = true)

/-! ## Art. 257-H: notice to other authorities -/

inductive Destinatario
  | esma
  | outrasAutoridadesCompetentes
  | autoridadeDoMercadoSubjacente
  | acer
  deriving DecidableEq

/-- Source: DL 486/1999 [anexo] art. 257-H n.ºs 1, 4 (vigor 2022-01-01). Whom the CMVM tells of an order to reduce a position
(a) or of a limit on acquiring instruments (b); for wholesale energy products also the national authority
of the underlying market and ACER. -/
def destinatarios (ordemReduzir limiteAquisicao energiaGrossista : Bool) : List Destinatario :=
  if ordemReduzir || limiteAquisicao then
    [.esma, .outrasAutoridadesCompetentes] ++
      (if energiaGrossista then [.autoridadeDoMercadoSubjacente, .acer] else [])
  else []

/-- Source: DL 486/1999 [anexo] art. 257-H n.º 2 (vigor 2022-01-01). The notice is given at least 24 hours before the measures
take effect, save in exceptional circumstances (times in minutes), and contains the information of a) to c). -/
def comunicacaoRegular (comunicacao efeitos : Nat) (excecional : Bool)
    (pedidosDeInformacao limitesDo361 limitesEIsencoes257E : Bool) : Prop :=
  (excecional = true ∨ comunicacao + 24 * 60 ≤ efeitos) ∧
  pedidosDeInformacao = true ∧ limitesDo361 = true ∧ limitesEIsencoes257E = true

/-- Source: DL 486/1999 [anexo] art. 257-H n.º 3 (vigor 2022-01-01). On receiving such information from another authority, the
CMVM may order a reduction or cap of positions (artigo 361.º n.º 2 h)) if needed for the aim of the other
authority's measure. It must then give the notice of n.º 2. -/
def podeAdotarMedida (recebeuInformacaoAouB necessarioAoObjetivo : Bool) : Bool :=
  recebeuInformacaoAouB && necessarioAoObjetivo

/-! ## Arts. 258, 265, 269: central counterparty and settlement systems -/

/-- Source: DL 486/1999 [anexo] art. 258 n.º 4 (vigor 2022-01-01). Cleared through a central counterparty: the operations so
required by EU law, and those made on a regulated market in instruments of artigo 2.º n.º 1 e) and f),
unless EU law (Regulation 600/2014, articles 29 to 31) provides otherwise. -/
def sujeitaACompensacao (exigidaPelaUE mercadoRegulamentado derivadoEouF ressalvaUE : Bool) : Bool :=
  exigidaPelaUE || (mercadoRegulamentado && derivadoEouF && !ressalvaUE)

/-- Source: DL 486/1999 [anexo] art. 258 n.º 3 (vigor 2022-01-01). An operation is effective towards the central counterparty
only after it is registered with it. -/
def eficazPeranteCCP (registo : Option Nat) (x : Nat) : Prop := ∃ r, registo = some r ∧ r ≤ x

/-- The notice comes at least 15 working days before the intended entry into force, counted back: 15
from the day of the notice, which counts, to the eve («com uma antecedência mínima de 15 dias úteis
face à data pretendida para a respetiva entrada em vigor»).

Source: DL 486/1999 [anexo] arts. 265 n.º 5, 269 n.º 2 (vigor 2022-01-01); DL 4/2015 [anexo] art.
87 b), c) (vigor 1900-01-01), counted back. -/
def quinzeDiasUteis (C : Cal) (comunicacao entrada : Nat) : Prop :=
  addC C.biz (comunicacao - 1) 15 < entrada

/-- For Friday 20 March 2026, a notice on Sunday the 1st is too late and one on Friday 27 February
is in time. The same holds for the 15 days of art. 303 n.º 2 counted in working days. -/
example :
    ¬ quinzeDiasUteis pt (toDays ⟨2026, 3, 1⟩) (toDays ⟨2026, 3, 20⟩) ∧
    quinzeDiasUteis pt (toDays ⟨2026, 2, 27⟩) (toDays ⟨2026, 3, 20⟩) ∧
    ¬ antecedencia .administrativa pt (toDays ⟨2026, 3, 1⟩) 15 (toDays ⟨2026, 3, 20⟩) ∧
    antecedencia .administrativa pt (toDays ⟨2026, 2, 27⟩) 15 (toDays ⟨2026, 3, 20⟩) := by
  unfold quinzeDiasUteis antecedencia; decide +kernel

/-- Source: DL 486/1999 [anexo] art. 265 n.ºs 5, 6, art. 258 n.ºs 5, 6 (vigor 2022-01-01). Rules of a central counterparty
and their changes enter into force on day `entrada` only if sent to the CMVM, with a short explanation, 15
working days before, and after the opinion of the college where EU law requires one. -/
def regrasCCPPodemVigorar (C : Cal) (comunicacao entrada : Nat)
    (comAnaliseExplicativa parecerExigido parecerEmitido : Bool) : Prop :=
  quinzeDiasUteis C comunicacao entrada ∧ comAnaliseExplicativa = true ∧
  (parecerExigido = true → parecerEmitido = true)

/-- Where a rule of a settlement system comes from. -/
inductive FonteRegra
  /-- The founding agreement or a change to it, approved by `aprovam` of the `participantes`. -/
  | acordo (aprovam participantes : Nat)
  /-- Rules approved by the managing entity, notified on day `comunicacao`. -/
  | entidadeGestora (comunicacao : Nat) (comAnaliseExplicativa divulgadaComData : Bool)

/-- Source: DL 486/1999 [anexo] art. 269 n.ºs 1–3 (vigor 2022-01-01). Changes to the agreement need all participants; rules of
the managing entity, and their changes, are sent to the CMVM with an explanation 15 working days before
entry into force and are disclosed with that date. -/
def regraSistemaRegular (C : Cal) (entrada : Nat) : FonteRegra → Prop
  | .acordo a p => a = p
  | .entidadeGestora c e d => quinzeDiasUteis C c entrada ∧ e = true ∧ d = true

/-- Whatever the holidays, the notice must be given at least 19 calendar days ahead. -/
theorem quinze_dias_uteis_min_19 (C : Cal) (c e : Nat) (h : quinzeDiasUteis C c e) : c + 19 ≤ e := by
  have h1 := (bizW_bounds (c - 1) 15 (by decide)).1
  have h2 := addC_sub C.biz bizW (biz_sub_bizW C) (c - 1) 15
  unfold quinzeDiasUteis at h; omega

/-! ## Art. 294: investment advice -/

/-- Source: DL 486/1999 [anexo] art. 294 n.ºs 1–3 (vigor 2022-01-01). Investment advice: a recommendation on transactions in
financial instruments to a person as actual or potential investor, presented as suitable for that person or based on their
circumstances, aimed at an investment decision, and not issued exclusively to the public. Who took the
initiative is irrelevant. -/
def consultoriaParaInvestimento (recomendacaoSobreInstrumentos aInvestidor apresentadaComoAdequada
    ponderaCircunstancias visaDecisao exclusivamenteAoPublico : Bool) : Bool :=
  recomendacaoSobreInstrumentos && aInvestidor && (apresentadaComoAdequada || ponderaCircunstancias) &&
  visaDecisao && !exclusivamenteAoPublico

inductive Prestador
  | intermediarioAutorizado
  | consultorAutonomo
  | outraEntidadeHabilitada
  | outro
  deriving DecidableEq

/-- Source: DL 486/1999 [anexo] art. 294 n.º 4 (vigor 2022-01-01). Authorised intermediaries advise on any instrument,
autonomous advisers only on securities, other entities within their own legal title (`tituloAbrange`). -/
def podeAconselhar (p : Prestador) (valorMobiliario tituloAbrange : Bool) : Bool :=
  match p with
  | .intermediarioAutorizado => true
  | .consultorAutonomo => valorMobiliario
  | .outraEntidadeHabilitada => tituloAbrange
  | .outro => false

/-- Source: DL 486/1999 [anexo] art. 294 n.º 5 (vigor 2022-01-01). An autonomous adviser may also receive and transmit orders in
securities if they go to intermediaries of artigo 293.º n.º 1 and the adviser holds no client funds or securities. -/
def consultorPodeTransmitirOrdens (valorMobiliario destinoIntermediario293 detemBensDeClientes : Bool) : Bool :=
  valorMobiliario && destinoIntermediario293 && !detemBensDeClientes

/-- Relation of the issuer or distributor of an instrument to the intermediary. -/
structure LigacaoEmitente where
  proprioIntermediario : Bool
  dominioOuGrupo : Bool
  /-- Largest holding of one in the other, direct or indirect, in votes or capital (milli-percent). -/
  participacao : Rate
  /-- Close legal or economic ties that may endanger the independence of the advice. -/
  relacoesEstreitas : Bool

/-- Source: DL 486/1999 [anexo] art. 294 n.º 7 b) i) (vigor 2022-01-01). The intermediary itself, its group, or a holding of at
least 20 % of votes or capital in either direction. -/
def ligadoI (e : LigacaoEmitente) : Bool :=
  e.proprioIntermediario || e.dominioOuGrupo || decide (20000 ≤ e.participacao)

/-- Source: DL 486/1999 [anexo] art. 294 n.ºs 7, 8 (vigor 2022-01-01). Independent advice: a sufficiently diversified range that
is not limited to instruments of linked issuers (i) or of closely tied ones (ii), provided separately from
other advice. The two groups are taken together. -/
def consultoriaIndependente (gamaDiversificada segregada : Bool) (gama : List LigacaoEmitente) : Prop :=
  gamaDiversificada = true ∧ segregada = true ∧
  ∃ e ∈ gama, ligadoI e = false ∧ e.relacoesEstreitas = false

/-- The weaker reading of 294 n.º 7 b): the range may not consist only of (i), nor only of (ii). -/
def naoLimitadaSeparada (gama : List LigacaoEmitente) : Prop :=
  (∃ e ∈ gama, ligadoI e = false) ∧ (∃ e ∈ gama, e.relacoesEstreitas = false)

/-- The weaker reading lets through a range made only of the intermediary's own products and those of a closely
tied issuer, in which no issuer is independent; that is why both groups are taken together above. -/
theorem leitura_separada_mais_fraca : ∃ g : List LigacaoEmitente,
    naoLimitadaSeparada g ∧ ¬ ∃ e ∈ g, ligadoI e = false ∧ e.relacoesEstreitas = false := by
  refine ⟨[⟨true, false, 0, false⟩, ⟨false, false, 0, true⟩], ?_, ?_⟩
  · exact ⟨⟨_, List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl), by decide⟩, ⟨_, by simp; left; rfl, rfl⟩⟩
  · rintro ⟨e, he, h1, h2⟩
    simp only [List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · revert h1; decide
    · revert h2; decide

/-! ## Art. 294-B: tied agents -/

inductive TipoAgente
  | pessoaSingular (integradaNaEstrutura : Bool)
  | sociedadeComercial

structure AgenteVinculado where
  tipo : TipoAgente
  contratoEscritoComFuncoes : Bool
  /-- For a natural person: the agent. For a company: see the next two fields. -/
  agenteIdoneo : Bool
  /-- For a company: its directors, and the natural persons who act as agent, are all of good repute. -/
  administradoresIdoneos : Bool
  executantesIdoneos : Bool
  /-- Qualification and aptitude of the agent or, for a company, of the natural persons who act. -/
  executantesQualificados : Bool
  prestaInformacoesOuConsultoria : Bool
  cumpre305G : Bool
  /-- Day on which the intermediary told the CMVM who the agent is. -/
  comunicadoCMVM : Option Nat

/-- Source: DL 486/1999 [anexo] art. 294-B n.ºs 3, 5 (vigor 2026-09-01). Good repute: of the agent; for a company, of the
company, its directors and the natural persons who carry on the activity. -/
def idoneidade294B (a : AgenteVinculado) : Prop :=
  match a.tipo with
  | .pessoaSingular _ => a.agenteIdoneo = true
  | .sociedadeComercial =>
      a.agenteIdoneo = true ∧ a.administradoresIdoneos = true ∧ a.executantesIdoneos = true

/-- Source: DL 486/1999 [anexo] art. 294-B n.ºs 1, 2, 3, 5, 6 (vigor 2026-09-01). The agent may act on day `x` with a written
contract stating the functions, as a natural person outside the intermediary's structure or a commercial
company, of good repute and qualified (and meeting artigo 305.º-G if giving information or advice), and only
after the intermediary has told the CMVM who the agent is. -/
def agentePodeExercer (a : AgenteVinculado) (x : Nat) : Prop :=
  a.contratoEscritoComFuncoes = true ∧
  (match a.tipo with | .pessoaSingular integrada => integrada = false | .sociedadeComercial => True) ∧
  idoneidade294B a ∧ a.executantesQualificados = true ∧
  (a.prestaInformacoesOuConsultoria = true → a.cumpre305G = true) ∧
  ∃ c, a.comunicadoCMVM = some c ∧ c ≤ x

/-- Source: DL 486/1999 [anexo] art. 294-B n.º 7 (vigor 2026-09-01). The end of the agency contract is reported to the CMVM
within five days. -/
def cessacaoComunicadaEmPrazo (r : Contagem) (C : Cal) (cessacao comunicacao : Nat) : Prop :=
  comunicacao ≤ fim r C cessacao 5

/-! ## Arts. 299 and 303: registration -/

/-- Source: DL 486/1999 [anexo] art. 299 (vigor 2026-09-01). Last day for the CMVM to register the intermediary: 30 days from the
later of the notice of authorisation and the receipt of the request; no period runs until both have occurred. -/
def termoRegisto (r : Contagem) (C : Cal) (autorizacaoComunicada pedidoRecebido : Option Nat) : Option Nat :=
  match autorizacaoComunicada, pedidoRecebido with
  | some a, some p => some (fim r C (max a p) 30)
  | _, _ => none

/-- Counted in working days, the 30 days last at least 40 calendar days from the later event. -/
theorem registo_uteis_min_40 (C : Cal) (a p t : Nat)
    (h : termoRegisto .administrativa C (some a) (some p) = some t) : a + 40 ≤ t ∧ p + 40 ≤ t := by
  simp only [termoRegisto, fim, Option.some.injEq] at h
  have := cpa_weekend_floor C (max a p) 30 (by decide)
  omega

structure Cancelamento where
  dia : Nat
  /-- The decision rests on the revocation or lapse of the authorisation. -/
  porRevogacaoOuCaducidade : Bool
  /-- The Banco de Portugal is competent for the authorisation. -/
  bdpCompetente : Bool
  comunicacaoPreviaBdP : Option Nat
  decisaoComunicadaBdP : Bool
  /-- Has branches or provides services in other Member States; their authorities were told. -/
  atividadeNoutrosEM : Bool
  comunicadaAutoridadesEM : Bool
  comunicadaESMA : Bool

/-- Source: DL 486/1999 [anexo] art. 303 n.º 2 (vigor 2026-09-01). If the Banco de Portugal is competent for the authorisation, it
is told 15 days before the cancellation, unless this rests on the revocation or lapse of the authorisation. -/
def comunicacaoPreviaRegular (r : Contagem) (C : Cal) (c : Cancelamento) : Prop :=
  c.bdpCompetente = true → c.porRevogacaoOuCaducidade = false →
    ∃ s, c.comunicacaoPreviaBdP = some s ∧ antecedencia r C s 15 c.dia

/-- Source: DL 486/1999 [anexo] art. 303 n.º 3 (vigor 2026-09-01). The decision is sent to the Banco de Portugal if competent, to the
authorities of the Member States where the intermediary operates, and to ESMA. -/
def decisaoComunicada (c : Cancelamento) : Prop :=
  (c.bdpCompetente = true → c.decisaoComunicadaBdP = true) ∧
  (c.atividadeNoutrosEM = true → c.comunicadaAutoridadesEM = true) ∧ c.comunicadaESMA = true

/-- Source: DL 486/1999 [anexo] art. 303 n.º 4 (vigor 2026-09-01). The CMVM keeps the cancellation public for five years (from
`inicio`, which the article does not define) in its information system. -/
def cancelamentoDivulgado (inicio : Date) (x : Nat) : Prop :=
  inicio.toDays ≤ x ∧ x ≤ (addMonths inicio 60).toDays

/-! ## Arts. 304-B and 304-C -/

/-- Source: DL 486/1999 [anexo] art. 304-B (vigor 2007-11-01). Codes of conduct approved by professional associations of
intermediaries are sent to the CMVM within 15 days (read as running from approval). -/
def codigoComunicadoEmPrazo (r : Contagem) (C : Cal) (aprovacao comunicacao : Nat) : Prop :=
  comunicacao ≤ fim r C aprovacao 15

/-- Whom the auditor serves. -/
inductive ClienteAuditor
  | intermediario
  /-- A company in a control or group relation with the intermediary. -/
  | dominioOuGrupo
  /-- A company holding this share of the votes or capital of the intermediary (milli-percent). -/
  | participante (votosOuCapital : Rate)

/-- Source: DL 486/1999 [anexo] art. 304-C n.º 1 (vigor 2022-01-01). Auditors covered: those of the intermediary, of a company of
its group, or of a company holding directly or indirectly at least 20 % of its votes or capital. -/
def auditorAbrangido : ClienteAuditor → Bool
  | .intermediario | .dominioOuGrupo => true
  | .participante p => decide (20000 ≤ p)

/-- The auditor reports at once to the CMVM facts about that intermediary or company
(`respeitamAEntidade`), known in the exercise of the functions, that may (a) be a crime or
administrative offence on authorisation or intermediation, (b) affect the continuity of the
activity, or (c) justify refusing to certify the accounts or reservations. Secrecy (`segredo`) is
no excuse.

Source: DL 486/1999 [anexo] art. 304-C n.ºs 1, 2 (vigor 2022-01-01). -/
def deveComunicarFactos (c : ClienteAuditor) (respeitamAEntidade conhecidosNasFuncoes
    crimeOuContraordenacao afetaContinuidade recusaOuReservas : Bool) (_segredo : Bool) : Bool :=
  auditorAbrangido c && respeitamAEntidade && conhecidosNasFuncoes &&
    (crimeOuContraordenacao || afetaContinuidade || recusaOuReservas)

/-- Source: DL 486/1999 [anexo] art. 304-C n.º 2 (vigor 2022-01-01). A report made in good faith entails no liability. -/
def excluiResponsabilidade (comunicacaoDevida boaFe : Bool) : Bool := comunicacaoDevida && boaFe

/-- Source: DL 486/1999 [anexo] art. 304-C n.º 4 (vigor 2022-01-01). Each year of service the auditor gives the CMVM a report on the
adequacy of the intermediary's procedures for safeguarding client assets. `relatorios`: years reported. -/
def relatoriosAnuais (c : ClienteAuditor) (anosDeServico relatorios : List Nat) : Prop :=
  auditorAbrangido c = true → ∀ a ∈ anosDeServico, a ∈ relatorios

/-! ## Art. 305-E: complaints -/

structure Reclamacao where
  /-- Identifiers of the employee who did the act and of the one who handles the complaint. -/
  autorDoAto : Nat
  tratadaPor : Nat
  /-- n.º 2: a) complaint, complainant, date of entry; b) activity, date of the facts; c) employee;
  d) assessment, measures, date they were told to the complainant. -/
  registoA : Bool
  registoB : Bool
  registoC : Bool
  registoD : Bool
  /-- Amount charged for complaining or for access to the answer. -/
  custo : Cents

/-- Source: DL 486/1999 [anexo] art. 305-E n.º 1 (vigor 2022-01-01). The procedure for non-professional investors is effective and
transparent, meets EU law, has concrete steps and a maximum time to answer (which the article does not
fix), and provides that someone other than the author of the act handles the complaint. -/
def procedimentoReclamacoes (eficazETransparente cumpreUE passosConcretos : Bool)
    (prazoMaximo : Option Nat) (r : Reclamacao) : Prop :=
  eficazETransparente = true ∧ cumpreUE = true ∧ passosConcretos = true ∧ prazoMaximo.isSome ∧
  r.tratadaPor ≠ r.autorDoAto

/-- Source: DL 486/1999 [anexo] art. 305-E n.ºs 2, 3 (vigor 2022-01-01). Complete records of every complaint are kept for five years
(from `inicio`, not defined in the article; `conservadoAte` is the last day kept); complaining and getting the
answer are free of charge. -/
def registoReclamacaoRegular (r : Reclamacao) (inicio : Date) (conservadoAte : Nat) : Prop :=
  r.registoA ∧ r.registoB ∧ r.registoC ∧ r.registoD ∧
  (addMonths inicio 60).toDays ≤ conservadoAte ∧ r.custo = 0

/-! ## Art. 305-G: competence of staff -/

/-- Source: DL 486/1999 [anexo] art. 305-G n.ºs 1, 3 (vigor 2018-08-01). On day `x` a person may advise or inform investors if
competent or, lacking competence, for at most 4 years from `inicio` under adequate supervision by a colleague
who meets the requirements. -/
def colaboradorPodeAtuar (competente supervisaoAdequada supervisorCompetente : Bool)
    (inicio : Date) (x : Nat) : Prop :=
  competente = true ∨
  (supervisaoAdequada = true ∧ supervisorCompetente = true ∧ x ≤ (addMonths inicio 48).toDays)

/-- Source: DL 486/1999 [anexo] art. 305-G n.º 2 c), d) (vigor 2018-08-01). Competence is assessed at least once a year, with the
measures needed, and the evidence is given to the CMVM when it asks. -/
def avaliacaoAnualRegular (anterior seguinte : Date) (medidasAdotadas pedidoCMVM documentosEntregues : Bool) : Prop :=
  seguinte.toDays ≤ (addMonths anterior 12).toDays ∧ medidasAdotadas = true ∧
  (pedidoCMVM = true → documentosEntregues = true)

/-! ## Art. 306: client assets -/

inductive BemCliente | instrumentoFinanceiro | dinheiro
  deriving DecidableEq

/-- Source: DL 486/1999 [anexo] art. 306 n.ºs 3, 4 (vigor 2018-08-01). Use of client assets in one's own or a third party's
interest: financial instruments only with the holder's agreement; money never by an investment firm. n.º 4
does not bind other intermediaries (credit institutions). `true` means not forbidden by these rules. -/
def usoNaoProibido (b : BemCliente) (empresaDeInvestimento acordoDoTitular : Bool) : Bool :=
  match b with
  | .instrumentoFinanceiro => acordoDoTitular
  | .dinheiro => !empresaDeInvestimento

/-- Source: DL 486/1999 [anexo] art. 306 n.º 2 (vigor 2018-08-01). Opening insolvency, recovery or reorganisation proceedings
against the intermediary does not affect acts it did for clients: an act keeps the effect it had, whatever
effect the general regime would attach to the opening of the proceedings (`afetadoPelaAbertura`, the
general law's own reading; other grounds of ineffectiveness are not removed by this rule and stay in
`eficazAntes`). For acts not done for clients the article says nothing and the general regime decides. -/
def atoMantemEfeitos (eficazAntes porContaDeCliente afetadoPelaAbertura : Bool) : Bool :=
  eficazAntes && (porContaDeCliente || !afetadoPelaAbertura)

structure Salvaguarda where
  /-- n.º 1 a), n.º 5 a), b): assets of each client and own assets told apart at any time; exact, auditable records. -/
  patrimoniosDistintos : Bool
  registosExatosEAuditaveis : Bool
  /-- n.º 5 d), e): instruments and money held with third parties in accounts marked as client accounts
  (or, for instruments, equivalent measures). -/
  instrumentosIdentificaveis : Bool
  dinheiroEmContasDeClientes : Bool
  /-- n.º 5 f): organisation that minimises loss by misuse, fraud, poor management or negligence. -/
  organizacaoMinimizaRisco : Bool

/-- Source: DL 486/1999 [anexo] art. 306 n.ºs 1, 5 a), b), d)–f) (vigor 2018-08-01). Segregation duties, all cumulative. -/
def salvaguardaRegular (s : Salvaguarda) : Prop :=
  s.patrimoniosDistintos ∧ s.registosExatosEAuditaveis ∧ s.instrumentosIdentificaveis ∧
  s.dinheiroEmContasDeClientes ∧ s.organizacaoMinimizaRisco

/-- Source: DL 486/1999 [anexo] art. 306 n.º 5 c) (vigor 2018-08-01). Internal client accounts are reconciled with the accounts at
third parties as often as needed (`necessarias`: longest gap in days the business allows) and at least monthly. -/
def reconciliacaoEmPrazo (anterior seguinte : Date) (necessarias : Nat) : Prop :=
  seguinte.toDays ≤ (addMonths anterior 1).toDays ∧ seguinte.toDays ≤ anterior.toDays + necessarias

/-- Source: DL 486/1999 [anexo] art. 306 n.ºs 8, 9 (vigor 2018-08-01). A discrepancy found on `detetada` is settled as soon as
possible; if on day `x` it has lasted more than one month, the CMVM must be told at once. -/
def deveInformarDivergencia (detetada : Date) (regularizada : Option Nat) (x : Nat) : Prop :=
  (addMonths detetada 1).toDays < x ∧ ∀ r, regularizada = some r → x < r

/-- Source: DL 486/1999 [anexo] art. 306 n.ºs 10, 11 (vigor 2018-08-01). At-once duties: report facts that may affect the safety of
client assets or endanger other intermediaries or the market; hand over all documents on client assets when
the CMVM, an insolvency administrator or a resolution authority asks. -/
def cumpreDeveresImediatos (factosDeRisco comunicouFactos pedidoDeAutoridade entregouDocumentos : Bool) : Prop :=
  (factosDeRisco = true → comunicouFactos = true) ∧ (pedidoDeAutoridade = true → entregouDocumentos = true)

/-! ## Art. 306-C: client money -/

structure FundoMonetario where
  harmonizado : Bool
  /-- Supervised and, where applicable, authorised by an authority of a Member State. -/
  supervisionadoEAutorizadoUE : Bool
  /-- a) main aim: net asset value constant at par or at initial capital plus gains -/
  valorConstante : Bool
  /-- b) instruments: (maturity or residual maturity in days, yield adjusted in line with 397 days, high quality) -/
  instrumentos : List (Nat × Bool × Bool)
  /-- b) the rest, if any, only ancillary bank deposits -/
  restoSoDepositosAcessorios : Bool
  /-- b) weighted average maturity in days -/
  vencimentoMedio : Nat
  /-- c) days until liquidity is provided (0: same day) -/
  diasLiquidez : Nat

/-- "cujo vencimento médio ponderado seja de 60 dias": exactly 60, or at most 60. -/
inductive LeituraWAM | literal | teto

def wamOk : LeituraWAM → Nat → Prop
  | .literal, w => w = 60
  | .teto, w => w ≤ 60

/-- Source: DL 486/1999 [anexo] art. 306-C n.ºs 8, 9 (vigor 2018-08-01). Eligible money market fund: harmonised or supervised in the
EU; constant value; only high-quality money market instruments (by the manager's documented assessment, n.º 9) of
at most 397 days or with yield adjustments to match, with a weighted average maturity of 60 days; ancillary
deposits allowed; liquidity on the same or the next day. -/
def fundoElegivel (l : LeituraWAM) (f : FundoMonetario) : Prop :=
  (f.harmonizado = true ∨ f.supervisionadoEAutorizadoUE = true) ∧ f.valorConstante = true ∧
  (∀ i ∈ f.instrumentos, (i.1 ≤ 397 ∨ i.2.1 = true) ∧ i.2.2 = true) ∧
  f.restoSoDepositosAcessorios = true ∧ wamOk l f.vencimentoMedio ∧ f.diasLiquidez ≤ 1

/-- Source: DL 486/1999 [anexo] art. 306-C n.º 9 and n.º 10 (vigor 2018-08-01). High quality rests on a documented credit assessment by
the manager that supports it and that takes into account any rating by agencies registered with ESMA. -/
def elevadaQualidade (avaliacaoDocumentada concluiElevada existeNotacao notacaoTidaEmConta : Bool) : Bool :=
  avaliacaoDocumentada && concluiElevada && (!existeNotacao || notacaoTidaEmConta)

/-- A literal reading of n.º 8 b) excludes exactly the otherwise eligible funds whose average maturity is
shorter than 60 days, which carry less risk. -/
theorem wam_literal (f : FundoMonetario) :
    (fundoElegivel .teto f ∧ ¬ fundoElegivel .literal f) ↔
      (fundoElegivel .teto f ∧ f.vencimentoMedio < 60) := by
  unfold fundoElegivel wamOk
  constructor
  · rintro ⟨h, hn⟩
    refine ⟨h, ?_⟩
    obtain ⟨a, b, c, d, e, g⟩ := h
    have : f.vencimentoMedio ≠ 60 := fun hw => hn ⟨a, b, c, d, hw, g⟩
    omega
  · rintro ⟨h, hw⟩
    exact ⟨h, fun hn => by have := hn.2.2.2.2.1; omega⟩

inductive DestinoDinheiro
  | bancoCentral
  | instituicaoCreditoUE
  | bancoPaisTerceiro
  /-- Money market fund: eligible; express authorisation of the client; client warned that the money loses the protection of 306-C. -/
  | fundo (elegivel autorizacaoExpressa clienteInformado : Bool)
  | outro

/-- Source: DL 486/1999 [anexo] art. 306-C n.ºs 1, 2 (vigor 2018-08-01). Money received by an investment firm goes at once to an account
(in the firm's name for its clients) with a central bank, an EU credit institution or an authorised bank of a
third country, or to an eligible fund if the client expressly authorised it and was informed. -/
def destinoPermitido (imediato contaEmNomePorContaDeClientes : Bool) (d : DestinoDinheiro) : Bool :=
  imediato && match d with
    | .bancoCentral | .instituicaoCreditoUE | .bancoPaisTerceiro => contaEmNomePorContaDeClientes
    | .fundo e a i => e && a && i
    | .outro => false

/-- Source: DL 486/1999 [anexo] art. 306-C n.ºs 3, 4 (vigor 2018-08-01). Unless the money is with a central bank, the firm takes care in
choosing and reviewing the depositary, weighs the rules and practices on holding client money, and assesses
diversification; in all cases it has written procedures for receiving money. -/
def diligenciaRegular (emBancoCentral selecaoCuidada ponderouRequisitos avaliouDiversificacao
    procedimentosEscritos : Bool) : Prop :=
  procedimentosEscritos = true ∧
  (emBancoCentral = false → selecaoCuidada = true ∧ ponderouRequisitos = true ∧ avaliouDiversificacao = true)

/-- Client money placed with entities (credit institutions, banks, money market funds) of the firm's own group; each item is
(amount, entity in the group). -/
def noGrupo (l : List (Nat × Bool)) : Nat := ((l.filter (·.2)).map (·.1)).sum
def totalClientes (l : List (Nat × Bool)) : Nat := (l.map (·.1)).sum

/-- Source: DL 486/1999 [anexo] art. 306-C n.ºs 5, 6 (vigor 2018-08-01). At most 20 % of client money may be with entities of the firm's
group, alone or combined, unless the firm shows that this is disproportionate (its activities and the safety
of third parties or, in any case, the small balance of client money). -/
def limiteGrupo (l : List (Nat × Bool)) (demonstraDesproporcao : Bool) : Prop :=
  5 * noGrupo l ≤ totalClientes l ∨ demonstraDesproporcao = true

/-- Source: DL 486/1999 [anexo] art. 306-C n.º 7 (vigor 2018-08-01). A firm relying on n.º 6 reviews its assessment at least once a year
and sends the first assessment and each review to the CMVM. -/
def revisaoDesproporcao (anterior seguinte : Date) (inicialComunicada revisaoComunicada : Bool) : Prop :=
  seguinte.toDays ≤ (addMonths anterior 12).toDays ∧ inicialComunicada = true ∧ revisaoComunicada = true

/-- The words "ou uma combinação de entidades" matter: without them, 20 % in each of five group
entities would pass although all client money stays in the group. -/
theorem combinacao_impede_fracionamento :
    ∃ l : List (Nat × Bool), (∀ i ∈ l, 5 * i.1 ≤ totalClientes l) ∧
      noGrupo l = totalClientes l ∧ ¬ limiteGrupo l false :=
  ⟨[(1, true), (1, true), (1, true), (1, true), (1, true)], by decide, by decide, by
    unfold limiteGrupo; decide⟩

end Law.Acts.DL_486_1999.P004
