import Law.Common
import Law.Prazos.Counting

/-!
# DL 200/2012 (estatutos do IGCP, E. P. E.), batch 007: annex arts. 6, 12, 16, 17, 18, 20, 23, 25, 26

## Articles formalized
* art. 6 (attributions): n.º 2–4 contract requirements (mandate contract for alínea d), remunerated APA contract
  for alínea f), management contracts only if compatible with the object); n.º 5 communication of loan uses and
  amortizations within five working days of their effectiveness (`prazoComunicacao6_5`); n.º 6 lexicographic
  objective of treasury management (`melhorGestao6_6`); n.º 7 direct award for alínea d) acquisitions up to the
  Directive 2004/18/CE art. 7 b) value (a parameter: the Directive is not in the DB).
* art. 12 (board): which asset operations need prior authorization of the finance member (g vs h), budget with
  the fiscal único's opinion (d), annual report and accounts by 31 March of the following year (m).
* art. 16 (advisory council): composition 1 + former presidents with a completed mandate + 1 + 4, chaired by the
  board president without vote; three-year renewable mandates.
* art. 17 n.º 2 / art. 18 n.º 1: consultation and extraordinary meetings at the request of a majority of members;
  two ordinary meetings a year; art. 17 n.º 1 mandatory opinion on the annual plan and report and their revisions.
* art. 20 (fiscal único): ROC or SROC, three-year renewable mandate, pay fixed by the finance member.
* art. 23 (quorum and voting): quorum of a majority of members, majority of votes of members present, casting vote
  of the president except in the advisory council (art. 16), silence or abstention counted as a favourable vote.
* art. 25 (annual accounts): budget needs prior approval; report and accounts with the fiscal único's opinion by
  31 March of the following year, to the finance member and the Tribunal de Contas.
* art. 26 (revenue): annual management fee between 0,1 ‰ and 0,15 ‰ of the direct debt stock at 31 December of
  the previous year (n.º 1 a); the fee is set by the contribution to minimizing debt charges (n.º 2, a judgment
  input); year-end balances are own revenue only if the finance member determines that they are not deducted from
  the fee (n.º 1 f).

Triaged: none (the purely organisational paragraphs are left out inside the formalized articles, see below).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent: 0,1 ‰ = 10, 0,15 ‰ = 15. Products are exact in 10⁻⁵ cent.
* Art. 6 n.º 5 "cinco dias úteis após a efetivação": counted with `Law.Prazos.addC` over business days of the
  national calendar (`Law.Prazos.pt`), the day of effectiveness excluded. Day numbers are `Date.toDays`.
* Art. 6 n.º 6: the primary objective (debt volume and charges) is one cost figure supplied by the user (how the
  two are weighed is judgment); the remuneration of surpluses only breaks ties ("subsidiariamente").
* Art. 16: the board president is a member (he is listed in the composition) but has no vote. Art. 17 n.º 2 and
  art. 18 n.º 1 "maioria dos (seus) membros" and art. 23 n.º 1 "maioria dos seus membros" count all members.
* Art. 23 n.º 2 "maioria dos votos dos membros presentes": adopted reading, more favourable than unfavourable votes
  (with n.º 3 every present voter votes one way or the other). The alternative "more than half of the members
  present", counting the non-voting advisory-council president, differs exactly when the voters present are odd
  and the proposal wins by one vote (`n23_leituras_diferem`).
* Art. 23 n.º 3 applies to members with a vote; the advisory-council president is not given a deemed vote (art. 16
  "sem direito de voto"). Read literally, n.º 3 would count his silence as a favourable vote, which would in effect
  give him a pro-proposal casting vote that n.º 2 "salvo o disposto no artigo 16.º" takes away
  (`n23_n3_literal_restaura_desempate`). Noted, not claimed as a finding: art. 16 is the special rule.
* Mandates (art. 16 n.º 2, art. 20 n.º 2) end 36 months after they start (`Law.Prazos.addMonths`).

## Notes (not findings)
* Art. 12 n.º 1 m) and art. 25 n.º 2 give the same 31 March deadline (`prazo12m_eq_prazo25`); art. 25 adds the
  Tribunal de Contas.
* With no former president in office the four personalities designated by the finance member alone are a majority
  of the advisory council (they can force a meeting or a consultation); with two or more they are not
  (`personalidades_maioria_iff`).
* Silence counted as a favourable vote means a proposal on which every present member stays silent is approved
  (`silencio_unanime_aprova`).
* Art. 6 n.º 1, n.º 2–3 (contract content), art. 12 n.º 1 a)–p) other than d), g), h), m), n.º 2, art. 18 n.º 2,
  art. 20 n.º 3 and art. 25 n.º 3 are competences or internal procedure with nothing to decide.
-/

namespace Law.Acts.DL_200_2012.P007

open Law Law.Prazos

/-! ## Art. 6 -/

/-- Source: DL 200/2012 [anexo] art. 6 n.º 5 (vigor 1900-01-01). Last day (day number) on which a service or fund
with administrative and financial autonomy may communicate to the IGCP a loan use or amortization effected on day
`efetivacao`: five business days after it, that day excluded. -/
def prazoComunicacao6_5 (efetivacao : Nat) : Nat := addC pt.biz efetivacao 5

/-- Source: DL 200/2012 [anexo] art. 6 n.º 5 (vigor 1900-01-01). The communication is on time. -/
def comunicacaoTempestiva6_5 (efetivacao comunicacao : Nat) : Bool :=
  decide (comunicacao ≤ prazoComunicacao6_5 efetivacao)

/-- The period never ends before five calendar days. -/
theorem prazo6_5_ge (s : Nat) : s + 5 ≤ prazoComunicacao6_5 s := addC_ge _ _ _

/-- Example: a use effected on Friday 2024-12-20 must be communicated by Monday 2024-12-30 (25 December is a
holiday). -/
theorem prazo6_5_natal_2024 :
    prazoComunicacao6_5 (Date.toDays ⟨2024, 12, 20⟩) = Date.toDays ⟨2024, 12, 30⟩ := by decide +kernel

/-- Services subject to art. 6 n.º 2–4. -/
inductive Servico6 | derivadosSPE | leiloeiroCO2 | consultoriaOuGestao
  deriving DecidableEq, Repr

/-- Source: DL 200/2012 [anexo] art. 6 n.º 2 (vigor 1900-01-01). The IGCP may manage the derivatives of a public
company under alínea d) only under a mandate contract with representation signed with that company.
Source: DL 200/2012 [anexo] art. 6 n.º 3 (vigor 1900-01-01). The auctioneer functions of alínea f) require a contract
with the Agência Portuguesa do Ambiente and are remunerated.
Source: DL 200/2012 [anexo] art. 6 n.º 4 (vigor 1900-01-01). Consultancy and debt management for public entities
require a management contract and compatibility with the IGCP's object (a judgment input). -/
def servicoPermitido6 (s : Servico6) (temContrato remunerado compativelComObjeto : Bool) : Bool :=
  match s with
  | .derivadosSPE => temContrato
  | .leiloeiroCO2 => temContrato && remunerado
  | .consultoriaOuGestao => temContrato && compativelComObjeto

/-- Source: DL 200/2012 [anexo] art. 6 n.º 6 (vigor 1900-01-01). Treasury management strategy `a` is preferred to
`b`: strictly lower primary cost (debt volume and charges), or equal primary cost and higher remuneration of
surpluses ("subsidiariamente"). -/
def melhorGestao6_6 (custoA remunA custoB remunB : Int) : Bool :=
  decide (custoA < custoB) || (decide (custoA = custoB) && decide (remunA > remunB))

/-- No remuneration of surpluses compensates a higher primary cost. -/
theorem n6_6_remuneracao_nao_compensa (cA rA cB rB : Int) (h : cA > cB) :
    melhorGestao6_6 cA rA cB rB = false := by
  unfold melhorGestao6_6
  have h1 : ¬ cA < cB := by omega
  have h2 : ¬ cA = cB := by omega
  simp [h1, h2]

/-- Source: DL 200/2012 [anexo] art. 6 n.º 7 (vigor 1900-01-01). An acquisition of goods or services may be made by
direct award, whatever the nature of the contracting entity, when it is for the attribution of n.º 1 d) and the
contract value is at most the value of Directive 2004/18/CE art. 7 b) (`limiteDiretiva`, a parameter). -/
def ajusteDiretoPermitido6_7 (paraAlineaD : Bool) (valor limiteDiretiva : Cents) : Bool :=
  paraAlineaD && decide (valor ≤ limiteDiretiva)

/-! ## Art. 12 and art. 25: approvals and deadlines -/

/-- Asset operations of art. 12 n.º 1 g)–h). -/
inductive OperacaoBens12 | moveis | arrendamentoImovel | aquisicaoImovel | locacaoFinanceiraImovel | alienacaoImovel
  deriving DecidableEq, Repr

/-- Source: DL 200/2012 [anexo] art. 12 n.º 1 g) (vigor 1900-01-01). Acquisition, alienation, financial leasing or
renting of movables and renting (arrendamento) of immovables: board alone.
Source: DL 200/2012 [anexo] art. 12 n.º 1 h) (vigor 1900-01-01). Acquisition, financial leasing or alienation of
immovables: board, preceded by authorization of the finance member. -/
def exigeAutorizacaoMinistro12 : OperacaoBens12 → Bool
  | .moveis | .arrendamentoImovel => false
  | .aquisicaoImovel | .locacaoFinanceiraImovel | .alienacaoImovel => true

/-- Source: DL 200/2012 [anexo] art. 12 n.º 1 m) (vigor 1900-01-01). Deadline for submitting the activity report
and the accounts of year `y` (with the fiscal único's opinion) to the finance member: 31 March of `y + 1`. -/
def prazoContas12m (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DL 200/2012 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Deadline for submitting the activity report and
the annual accounts of year `y` (with the fiscal único's opinion) to the finance member and the Tribunal de Contas:
31 March of the following year. -/
def prazoContas25 (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DL 200/2012 [anexo] art. 25 n.º 2 (vigor 1900-01-01). The submission of the accounts of year `y` is
valid: on time, with the fiscal único's opinion attached. -/
def contasConformes25 (y : Nat) (submissao : Date) (comParecerFiscal : Bool) : Bool :=
  decide (submissao ≤ prazoContas25 y) && comParecerFiscal

/-- Source: DL 200/2012 [anexo] art. 12 n.º 1 d) (vigor 1900-01-01). The annual budget is submitted with the fiscal
único's opinion.
Source: DL 200/2012 [anexo] art. 25 n.º 1 (vigor 1900-01-01). The budget depends on prior approval by the finance
member. -/
def orcamentoExecutavel25 (comParecerFiscal aprovadoMinistro : Bool) : Bool :=
  comParecerFiscal && aprovadoMinistro

theorem prazo12m_eq_prazo25 (y : Nat) : prazoContas12m y = prazoContas25 y := rfl

/-! ## Art. 16, 17, 18: advisory council -/

/-- Source: DL 200/2012 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Number of members of the advisory council, with
`f` former IGCP presidents who completed at least one mandate: the board president, the `f` former presidents, one
Banco de Portugal board member and four personalities designated by the finance member. -/
def membrosConsultivo16 (f : Nat) : Nat := 1 + f + 1 + 4

/-- Source: DL 200/2012 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Members with a vote: all but the president. -/
def votantesConsultivo16 (f : Nat) : Nat := membrosConsultivo16 f - 1

/-- Source: DL 200/2012 [anexo] art. 16 n.º 2 (vigor 1900-01-01). End of a three-year mandate started on `inicio`;
it may be renewed for equal periods. -/
def fimMandato16 (inicio : Date) : Date := addMonths inicio 36

/-- Majority of the members of the advisory council (art. 17 n.º 2, art. 18 n.º 1, art. 23 n.º 1). -/
def maioriaMembros (membros k : Nat) : Bool := decide (2 * k > membros)

/-- Matters on which the advisory council may be heard. -/
inductive Assunto17 | planoAnual | relatorioAnual | revisao | outro
  deriving DecidableEq, Repr

/-- Source: DL 200/2012 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Documents on which the advisory council must give
its opinion: the annual plan and report of treasury, direct debt and State financing management, and revisions.
Source: DL 200/2012 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Any other matter, when submitted by the president, on
his own initiative or at the request of a majority of the members. -/
def consultaDevida17 (a : Assunto17) (f requerentes : Nat) (iniciativaPresidente : Bool) : Bool :=
  match a with
  | .planoAnual | .relatorioAnual | .revisao => true
  | .outro => iniciativaPresidente || maioriaMembros (membrosConsultivo16 f) requerentes

/-- Source: DL 200/2012 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Number of ordinary meetings per year. -/
def reunioesOrdinarias18 : Nat := 2

/-- Source: DL 200/2012 [anexo] art. 18 n.º 1 (vigor 1900-01-01). An extraordinary meeting is convened by the
president on his own initiative or at the request of a majority of the council's members. -/
def reuniaoExtraordinaria18 (f requerentes : Nat) (iniciativaPresidente : Bool) : Bool :=
  iniciativaPresidente || maioriaMembros (membrosConsultivo16 f) requerentes

/-- The four Government-designated personalities alone are a majority of the advisory council iff at most one
former president sits on it. -/
theorem personalidades_maioria_iff (f : Nat) :
    maioriaMembros (membrosConsultivo16 f) 4 = true ↔ f ≤ 1 := by
  simp [maioriaMembros, membrosConsultivo16]; omega

/-- Smallest number of requesters that forces an extraordinary meeting. -/
theorem requerentes_minimos (f k : Nat) :
    reuniaoExtraordinaria18 f k false = true ↔ (6 + f) / 2 + 1 ≤ k := by
  simp [reuniaoExtraordinaria18, maioriaMembros, membrosConsultivo16]; omega

/-! ## Art. 20: fiscal único -/

/-- Kind of auditor. -/
inductive TipoFiscal | roc | sroc | outro
  deriving DecidableEq, Repr

/-- Source: DL 200/2012 [anexo] art. 20 n.º 1 (vigor 1900-01-01). The fiscal único is a ROC or a SROC, appointed by
the finance member. -/
def fiscalElegivel20 (t : TipoFiscal) (nomeadoPeloMinistro : Bool) : Bool :=
  (t == .roc || t == .sroc) && nomeadoPeloMinistro

/-- Source: DL 200/2012 [anexo] art. 20 n.º 2 (vigor 1900-01-01). End of the fiscal único's three-year mandate,
renewable for equal periods. -/
def fimMandato20 (inicio : Date) : Date := addMonths inicio 36

/-! ## Art. 23: quorum and voting -/

/-- Source: DL 200/2012 [anexo] art. 23 n.º 1 (vigor 1900-01-01). A collegial organ deliberates validly only with a
majority of its members present. -/
def quorum23 (membros presentes : Nat) : Bool := maioriaMembros membros presentes

/-- A vote in an IGCP organ. `favor` and `contra` are explicit votes of present members with a vote, `silencio`
the abstentions and silences; `presidenteFavor` the president's own vote (only used for the casting vote). -/
structure Votacao where
  favor : Nat
  contra : Nat
  silencio : Nat
  presidenteFavor : Bool
  deriving Repr

/-- Source: DL 200/2012 [anexo] art. 23 n.º 3 (vigor 1900-01-01). Silence or abstention counts as a favourable
vote. -/
def favoraveis23 (v : Votacao) : Nat := v.favor + v.silencio

/-- Source: DL 200/2012 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Approval by majority of the votes of the members
present; on a tie the president (or his substitute) has the casting vote, except in the advisory council, whose
president has no vote (art. 16). `consultivo` marks the advisory council. Requires the quorum of n.º 1. -/
def aprovada23 (consultivo : Bool) (membros : Nat) (v : Votacao) (presentes : Nat) : Bool :=
  quorum23 membros presentes &&
    (decide (favoraveis23 v > v.contra) ||
      (decide (favoraveis23 v = v.contra) && !consultivo && v.presidenteFavor))

/-- Silence of every present member approves the proposal (with quorum and at least one present voter). -/
theorem silencio_unanime_aprova (c : Bool) (m p s : Nat) (b : Bool) (hq : quorum23 m p = true) (hs : 0 < s) :
    aprovada23 c m ⟨0, 0, s, b⟩ p = true := by
  simp [aprovada23, hq, favoraveis23]; omega

/-- Outside the advisory council, a tie is decided by the president's vote; in the advisory council a tie fails. -/
theorem empate (m p : Nat) (v : Votacao) (hq : quorum23 m p = true) (h : favoraveis23 v = v.contra) :
    aprovada23 false m v p = v.presidenteFavor ∧ aprovada23 true m v p = false := by
  simp [aprovada23, hq, h]

/-- Alternative reading of art. 23 n.º 2 for the advisory council: more than half of the members present, the
non-voting president included (`votantes` present voters, president present). -/
def aprovadaConsultivoLeituraB (v : Votacao) (votantes : Nat) : Bool :=
  decide (2 * favoraveis23 v > votantes + 1)

/-- The readings differ: 3 against 2 among five present voters passes on the adopted reading but is not more than
half of the six members present. -/
theorem n23_leituras_diferem :
    aprovada23 true 7 ⟨3, 2, 0, false⟩ 6 = true ∧ aprovadaConsultivoLeituraB ⟨3, 2, 0, false⟩ 5 = false := by
  decide

/-- Literal reading of art. 23 n.º 3 applied to the silent, non-voting advisory-council president: his silence
would be a favourable vote. -/
def aprovadaConsultivoN3Literal (membros presentes : Nat) (v : Votacao) : Bool :=
  quorum23 membros presentes && decide (favoraveis23 v + 1 > v.contra)

/-- On every tie among voters the literal reading approves, i.e. it restores a pro-proposal casting vote that
n.º 2 withholds from the advisory council. -/
theorem n23_n3_literal_restaura_desempate (m p : Nat) (v : Votacao) (hq : quorum23 m p = true)
    (h : favoraveis23 v = v.contra) :
    aprovadaConsultivoN3Literal m p v = true ∧ aprovada23 true m v p = false := by
  simp [aprovadaConsultivoN3Literal, aprovada23, hq, h]

/-! ## Art. 26: management fee -/

/-- Source: DL 200/2012 [anexo] art. 26 n.º 1 a) (vigor 1900-01-01). Floor of the annual management fee: 0,1 ‰
(10 milli-percent) of the direct debt stock at 31 December of the previous year, in 10⁻⁵ cent. -/
def pisoComissao26 (stock : Cents) : Int := scaled stock 10

/-- Source: DL 200/2012 [anexo] art. 26 n.º 1 a) (vigor 1900-01-01). Ceiling of the fee: 0,15 ‰ of the same stock. -/
def tetoComissao26 (stock : Cents) : Int := scaled stock 15

/-- Source: DL 200/2012 [anexo] art. 26 n.º 1 a) (vigor 1900-01-01). A fee `c` (cents) fixed by despacho is within
the legal band.
Source: DL 200/2012 [anexo] art. 26 n.º 2 (vigor 1900-01-01). It is set according to the IGCP's contribution to
minimizing debt charges under the despacho criteria (`conformeCriterios`, a judgment input). -/
def comissaoValida26 (stock c : Cents) (conformeCriterios : Bool) : Bool :=
  decide (pisoComissao26 stock ≤ c * 100000) && decide (c * 100000 ≤ tetoComissao26 stock) && conformeCriterios

/-- Source: DL 200/2012 [anexo] art. 26 n.º 1 f) (vigor 1900-01-01). A year-end balance is own revenue of the IGCP
only when the finance member determines that it is not deducted from the fee of alínea a). -/
def saldoReceitaPropria26 (saldo : Cents) (naoDeduzidoPorDespacho : Bool) : Cents :=
  if naoDeduzidoPorDespacho then saldo else 0

/-- From a stock of 200 € (20 000 cents) on, a fee in whole cents within the band exists (the rounded-up floor). -/
theorem comissao26_existe (stock : Int) (h : 20000 ≤ stock) :
    comissaoValida26 stock ((stock * 10 + 99999) / 100000) true = true := by
  simp only [comissaoValida26, pisoComissao26, tetoComissao26, scaled, Bool.and_true,
    Bool.and_eq_true, decide_eq_true_eq]
  have h1 := Int.emod_add_ediv (stock * 10 + 99999) 100000
  have h2 := Int.emod_nonneg (stock * 10 + 99999) (by decide : (100000 : Int) ≠ 0)
  have h3 := Int.emod_lt_of_pos (stock * 10 + 99999) (by decide : (0 : Int) < 100000)
  generalize (stock * 10 + 99999) / 100000 = q at *
  have h4 : q * 100000 ≤ stock * 10 + 99999 := by omega
  have h5 : stock * 10 + 99999 ≤ stock * 15 := by omega
  constructor
  · omega
  · exact Int.le_trans h4 h5

/-- The ceiling is 1,5 times the floor; the band widens with the stock. -/
theorem banda26 (stock : Cents) : 2 * tetoComissao26 stock = 3 * pisoComissao26 stock := by
  unfold Cents at *; simp only [tetoComissao26, pisoComissao26, scaled]; omega

end Law.Acts.DL_200_2012.P007
