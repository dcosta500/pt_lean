import Law.Common
import Law.LGT.Deadlines
import Law.Coimas.Frames

/-!
# Lei 15/2001 (approval decree and RGIT), batch 001

## Articles formalized
[decreto]: 6, 10, 14. [anexo] = RGIT: 8, 17, 28, 28-A, 32-A, 36, 38, 42, 52, 63, 70, 72,
73, 75, 76, 78, 79, 80, 81, 83, 84.

## Conventions
* Money in integer cents (`Cents`). Dates are day numbers (`Dia`, i.e. `Date.toDays`) except where months or
  years are counted, which uses `Law.LGT.Deadlines.addMonths/addYears` (Código Civil art. 279 c)).
* A period of `n` days from day `d` ends on `d + n` (the day of the event is not counted). The move of a deadline
  ending on a closed day to the next working day is not modelled. The CPPT orders it for the periods
  of the tax procedure, «transferindo-se o seu termo, quando os prazos terminarem em dia em que os
  serviços ou os tribunais estiverem encerrados, para o primeiro dia útil seguinte» (DL 433/1999
  [anexo] art. 20 n.º 1), and DL 433/1982 art. 60 n.º 2 for the appeal against a coima. So an end
  that falls on a closed day is really later than the one given here.
* Facts left to judgment or to evidence are `Bool` inputs whose names say what has to be established.

## Readings
* 8 n.º 1 a): whether "quando tiver sido por culpa sua" also governs facts of the person's own term
  (`LeituraCulpa`, `art8_leituras_culpa`); n.º 2 speaks of "actos ou omissões culposos" generally.
* 8 n.º 3: see findings.
  A third reading takes "e o atraso ... não lhes seja imputável" as part of what must be communicated, so that liability
  would follow from silence alone; it is not modelled.
* [decreto] 10 n.º 1: "sem decisão ... há mais de três anos" is measured up to the day of withdrawal; measured up to the entry
  into force of the act, fewer cases would qualify.
* 79 n.º 1 e): the destination of the goods is required only when goods were seized.
* 32-A n.º 3: "a redução ... é de 40 %" is a reduction OF 40 %, so 60 % of the minimum is paid, while art. 30 n.º 1
  speaks of reduction "PARA" a percentage. The other reading would make partial compliance cheaper than full
  compliance (`leitura_para_40_incoerente`).
* 42 n.º 2: the period is extended by the days elapsed between the start of the tax proceeding (or the notice of
  the crime, if later) and the final act; a proceeding brought after the period expired does not revive it.
* 52 b): arts. 114, 118, 119 and 126 appear in both lists; the second ("quando o imposto em falta seja superior
  a 25 000") is taken as the special rule. The Unidade dos Grandes Contribuintes is read as an alternative to the
  diretor de finanças, so only for the matters listed for the latter.
* 63 n.º 1 b): "falta de assinatura do autuante e de menção de algum elemento essencial" is read distributively: either
  omission is a nullity.
* 80: RGIT art. 80 does not say how the 30 days run. RGCO art. 60 (subsidiary by RGIT art. 3 b)) suspends the period on
  Saturdays, Sundays and holidays. Both counts are given (`Contagem`); they differ as shown in
  `recurso_ainda_tempestivo_ate_dia_40`.
* 84: the article does not say what starts the 30 days, so the starting day is an input. Proving that the
  guarantee cannot be given "no todo ou em parte" is taken to be enough for suspension.

## Findings
* `art8n3_so_responsabiliza_sem_culpa`, `art8n3_leituras`: art. 8 n.º 3 makes managers and accountants liable when they do not
  report the reasons within 30 days "e o atraso ou a falta de entrega não lhes seja imputável a qualquer
  título". Read as written, not being to blame is a condition of liability, so the blameless person is liable and
  the one to blame is not (under this paragraph). The readings differ exactly on the persons to blame. A manager to
  blame may still answer under n.º 1 a); an accountant to blame is reached only by n.º 7, if acting wilfully.
* `art70_art78_janelas_disjuntas`: art. 70 n.º 1 tells the accused that voluntary payment under art. 78 is available
  "até à decisão do processo"; art. 78 n.ºs 1 and 2 reduce the "montante fixado" and open 15 days from the
  notification that follows the fixing of the coima. The two windows share no day unless the decision is
  notified on the day it is taken. Depends on "decisão" in art. 70 being the decision that fixes the coima.
* `art38n3_impossivel_desde_apreensao`: art. 38 n.º 3 wants the decision on perishable goods "no prazo de dois dias" under
  CPP art. 185, whose n.ºs 3 and 10 (vigor 2026-09-01) give the affected person 10 days, or 5 in urgent cases, to
  respond first. Depends on the two days running from the seizure, on the person using the whole period, and on the
  hearing not being set aside by "com as necessárias adaptações" (the specific two-day limit may itself be such an adaptation); counted from the end of the hearing the two days can
  be met (`art38n3_possivel_desde_audiencia`). CPP 185 n.º 4 exempts unknown or untraceable persons.

Interactions noted, not claimed as defects: `garantia_e_advertencia` (the warning of art. 79 n.º 2 offers appeal as a
way to avoid enforcement, but art. 84 gives the appeal no suspensive effect without a guarantee);
`apreensao_vs_perda_transporte` (art. 73 n.º 2 tests the value "líquido de imposto", art. 108 n.º 2 just "esse valor";
RGCO art. 48-A may cover the seizure in the gap).

## Left out
[decreto] 6 n.º 5 (reduced distribution, to be set by the Conselho Superior), 10 n.ºs 2 and 3 (commission). RGIT: 17 n.º 1
intro, beyond a `Bool` for the Código Penal requirements; 28 n.º 3 (requirements of the RGCO, a `Bool`); 38 n.º 4
(who carries out the sale); 70 n.º 2, 73 n.º 4 (references); 81 n.º 2 (optional evidence).
-/

namespace Law.Acts.Lei_15_2001.P001
open Law
open Law.LGT.Deadlines (addMonths addYears)

-- A day number (`Date.toDays`); a notation, so that `omega` sees a plain `Nat`.
local notation "Dia" => Nat

/-- Within `n` days of day `inicio` (first day not counted), and not before it. -/
def noPrazo (inicio n t : Dia) : Bool := decide (inicio ≤ t) && decide (t ≤ inicio + n)

/-! ## Lei 15/2001, preliminary articles -/

/-- Publication of the act: Diário da República n.º 130/2001, Série I-A, 2001-06-05. -/
def publicacao : Date := ⟨2001, 6, 5⟩

/-- Source: Lei 15/2001 [decreto] art. 14 (vigor 1900-01-01). The act enters into force 30 days after publication,
without prejudice to artigo 6 n.º 3. -/
def entradaEmVigor (pub : Date) : Date := pub.addDays 30

/-- Source: Lei 15/2001 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Arts. 4 and 5 enter into force 90 days after
publication. -/
def entradaEmVigorArts4e5 (pub : Date) : Date := pub.addDays 90

example : entradaEmVigor publicacao = ⟨2001, 7, 5⟩ := by decide +kernel
example : entradaEmVigorArts4e5 publicacao = ⟨2001, 9, 3⟩ := by decide +kernel

/-- Who handles an enforcement (execução) for municipal charges of Lisboa or Porto. -/
inductive ForoExecucao
  | tribunalTributario   -- Tribunal Tributário de 1.ª Instância de Lisboa / do Porto
  | municipio
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Enforcement of charges levied by the Câmaras of
Lisboa and Porto, brought up to the entry into force of artigos 4 and 5, stays in the tax court; what is still
pending on 1 January 2002 passes to the municipality. `none`: brought later, or already finished on the day
considered, so not governed by this transitional rule. -/
def foroExecucaoMunicipal (pub instaurada hoje : Date) (pendente : Bool) : Option ForoExecucao :=
  if instaurada ≤ entradaEmVigorArts4e5 pub ∧ pendente = true then
    if hoje < ⟨2002, 1, 1⟩ then some .tribunalTributario else some .municipio
  else none

/-- Source: Lei 15/2001 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The Government regulates the changes of artigo 3 by
decree-law until the end of 2001. -/
def regulamentacaoTempestiva (decretoLei : Date) : Bool := decide (decretoLei ≤ ⟨2001, 12, 31⟩)

/-- Source: Lei 15/2001 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The earlier provisions stay in force until that
decree-law enters into force, whenever it does (`none`: not yet), even past the end of 2001. -/
def regimeAnteriorVigora (vigorDecretoLei : Option Date) (hoje : Date) : Bool :=
  match vigorDecretoLei with
  | none => true
  | some v => decide (hoje < v)

/-- Source: Lei 15/2001 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Until the new regime is defined, staff of the
registries of the tax courts stay assigned there unless released by order of the Director-General of Taxes. -/
def funcionarioContinuaAfecto (prestaServicoNaSecretaria novoRegimeDefinido despachoDGImpostos : Bool) : Bool :=
  prestaServicoNaSecretaria && !novoRegimeDefinido && !despachoDGImpostos

/-- Source: Lei 15/2001 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The taxpayer may withdraw from tax litigation without costs
within six months of the entry into force, if the case has had no first-instance decision for more than three years (counted
here from the start of the case to the day of withdrawal). -/
def podeDesistirSemCustas (pub inicioProcesso desistencia : Date) (temDecisao1Instancia : Bool) : Bool :=
  !temDecisao1Instancia && decide (addYears inicioProcesso 3 < desistencia)
    && decide (entradaEmVigor pub ≤ desistencia) && decide (desistencia ≤ addMonths (entradaEmVigor pub) 6)

/-- The last day to withdraw was 5 January 2002, and a case begun on 5 January 1999 never qualified. -/
example : podeDesistirSemCustas publicacao ⟨1999, 1, 4⟩ ⟨2002, 1, 5⟩ false = true
    ∧ podeDesistirSemCustas publicacao ⟨1999, 1, 5⟩ ⟨2002, 1, 5⟩ false = false
    ∧ podeDesistirSemCustas publicacao ⟨1998, 1, 1⟩ ⟨2002, 1, 6⟩ false = false := by decide +kernel

/-! ## RGIT art. 8: civil liability for fines and coimas -/

/-- When the punished fact occurred, relative to the person's term of office. -/
inductive Momento | anterior | durante | posterior
  deriving DecidableEq, Repr

/-- Whether the fault requirement of art. 8 n.º 1 a) governs only earlier facts or also facts of the term. -/
inductive LeituraCulpa | soFactosAnteriores | todosOsFactos
  deriving DecidableEq, Repr

/-- The facts relevant to art. 8 n.º 1. -/
structure CasoGestor where
  /-- administrator, manager or other person exercising, even only de facto, functions of administration in a legal
  person, company (even irregularly constituted) or entity treated alike for tax purposes -/
  exerceAdministracao : Bool
  facto : Momento
  /-- it was through this person's fault that the assets became insufficient for payment -/
  culpaNaInsuficiencia : Bool
  /-- the final decision applying the sanction was notified during the term -/
  decisaoNotificadaNoPeriodo : Bool
  /-- the failure to pay is imputable to this person -/
  faltaPagamentoImputavel : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 8 n.º 1 a) (vigor 2006-01-01). Subsidiary liability for facts of the term, or for
earlier facts when the assets became insufficient through the person's fault. -/
def responsavel8n1a (l : LeituraCulpa) (c : CasoGestor) : Bool :=
  c.exerceAdministracao &&
    match c.facto, l with
    | .durante, .soFactosAnteriores => true
    | .durante, .todosOsFactos => c.culpaNaInsuficiencia
    | .anterior, _ => c.culpaNaInsuficiencia
    | .posterior, _ => false

/-- Source: Lei 15/2001 [anexo] art. 8 n.º 1 b) (vigor 2006-01-01). Subsidiary liability for earlier facts when the final
decision is notified during the term and the failure to pay is imputable to the person. -/
def responsavel8n1b (c : CasoGestor) : Bool :=
  c.exerceAdministracao && decide (c.facto = .anterior) && c.decisaoNotificadaNoPeriodo
    && c.faltaPagamentoImputavel

/-- The two readings of n.º 1 a) part exactly on facts of the term without fault in the insufficiency, and n.º 1 b)
does not cover that case. -/
theorem art8_leituras_culpa (c : CasoGestor) :
    responsavel8n1a .soFactosAnteriores c ≠ responsavel8n1a .todosOsFactos c ↔
      c.exerceAdministracao = true ∧ c.facto = .durante ∧ c.culpaNaInsuficiencia = false := by
  rcases c with ⟨a, m, b, d, e⟩
  cases a <;> cases m <;> cases b <;> simp [responsavel8n1a]

/-- The facts relevant to art. 8 n.º 3. -/
structure CasoDeclaracao where
  /-- person of n.º 1, or técnico oficial de contas -/
  gestorOuTOC : Bool
  /-- the return had to be filed during the period in which functions were exercised -/
  devidaNoPeriodo : Bool
  /-- the return was not filed or was filed late -/
  faltaOuAtraso : Bool
  /-- end of the period for filing the return -/
  termoEntrega : Dia
  /-- day on which the reasons that prevented timely compliance were communicated to the DGCI, if at all -/
  comunicouRazoes : Option Dia
  /-- the delay or failure is imputable to this person on some ground -/
  imputavel : Bool

/-- The communication of art. 8 n.º 3 was made up to 30 days after the end of the filing period. -/
def comunicouATempo (c : CasoDeclaracao) : Bool :=
  match c.comunicouRazoes with
  | none => false
  | some d => decide (d ≤ c.termoEntrega + 30)

/-- Source: Lei 15/2001 [anexo] art. 8 n.º 3 (vigor 2006-01-01). Subsidiary liability (joint among them) of managers and accountants
for the coimas for missing or late returns, as written: when they do not communicate the reasons in 30 days AND the
failure is not imputable to them. -/
def responsavel8n3 (c : CasoDeclaracao) : Bool :=
  c.gestorOuTOC && c.devidaNoPeriodo && c.faltaOuAtraso && !comunicouATempo c && !c.imputavel

/-- Rival reading of art. 8 n.º 3: release needs both the communication and the absence of blame. -/
def responsavel8n3Corretivo (c : CasoDeclaracao) : Bool :=
  c.gestorOuTOC && c.devidaNoPeriodo && c.faltaOuAtraso && !(comunicouATempo c && !c.imputavel)

/-- **Finding.** As written, art. 8 n.º 3 never reaches a person to whom the missing or late return is imputable; it
reaches only the blameless who stayed silent. -/
theorem art8n3_so_responsabiliza_sem_culpa (c : CasoDeclaracao) (h : responsavel8n3 c = true) :
    c.imputavel = false ∧ comunicouATempo c = false := by
  simp [responsavel8n3] at h; exact ⟨h.2, h.1.2⟩

/-- The two readings of n.º 3 differ exactly for the persons within its scope who are to blame. -/
theorem art8n3_leituras (c : CasoDeclaracao) :
    responsavel8n3 c ≠ responsavel8n3Corretivo c ↔
      c.gestorOuTOC = true ∧ c.devidaNoPeriodo = true ∧ c.faltaOuAtraso = true ∧ c.imputavel = true := by
  unfold responsavel8n3 responsavel8n3Corretivo
  generalize comunicouATempo c = k
  rcases c with ⟨a, b, d, _, _, e⟩
  cases a <;> cases b <;> cases d <;> cases e <;> cases k <;> simp

/-- Who answers under art. 8 n.ºs 4 and 5 for another's tax infraction. -/
inductive VinculoComInfrator
  | infratorAgePorContaDoSuperior   -- n.º 4: the offender is subordinate and acts on this person's behalf
  | paiOuRepresentanteLegal         -- n.º 5: the offender is a minor or incapable
  | nenhum
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 8 n.ºs 4, 5 e 6 (vigor 2006-01-01). Joint liability of principals, parents and legal
representatives, unless they took the measures needed to make the offender obey the law. By n.º 6 the rule of
n.º 4 applies alike to natural persons, legal persons, companies and entities treated alike. -/
def responsavel8n4n5 (v : VinculoComInfrator) (tomouProvidenciasNecessarias : Bool) : Bool :=
  match v with
  | .nenhum => false
  | _ => !tomouProvidenciasNecessarias

/-- Source: Lei 15/2001 [anexo] art. 8 n.º 7 (vigor 2006-01-01). Whoever wilfully collaborates in a tax infraction is jointly liable for the
sanctions applied for it, whether or not also liable for the infraction itself. -/
def responsavel8n7 (colaborou comDolo : Bool) : Bool := colaborou && comDolo

/-- The grounds of liability of art. 8. -/
inductive Fundamento8 | n1a | n1b | n3 | n4 | n5 | n7
  deriving DecidableEq, Repr

/-- How the person answers as against the offender. -/
inductive Regime | subsidiaria | solidaria
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 8 n.ºs 1, 3, 4, 5 e 7 (vigor 2006-01-01). Liability is subsidiary under n.ºs 1 and 3 and
joint with the offender under n.ºs 4, 5 and 7. -/
def regimeFaceAoInfrator : Fundamento8 → Regime
  | .n1a | .n1b | .n3 => .subsidiaria
  | .n4 | .n5 | .n7 => .solidaria

/-- Source: Lei 15/2001 [anexo] art. 8 n.ºs 2 e 8 (vigor 2006-01-01). When several persons are liable under the article, they are
jointly liable among themselves. n.º 2 says the same for several authors of the culpable acts behind the insufficiency. -/
def solidariosEntreSi (numeroDeResponsaveis : Nat) : Bool := decide (2 ≤ numeroDeResponsaveis)

/-! ## RGIT art. 17: requirements of the additional penalties for tax crimes -/

/-- The penalties of art. 16, with c) split into loss and inhibition because art. 17 n.º 2 treats them apart. -/
inductive PenaAcessoria
  | interdicaoActividade          -- a)
  | privacaoSubsidios             -- b)
  | perdaBeneficios               -- c), first part
  | inibicaoBeneficios            -- c), last part
  | privacaoFeirasConcursos       -- d)
  | encerramento                  -- e)
  | cassacaoOuSuspensaoLicencas   -- f)
  | publicacao                    -- g)
  | dissolucao                    -- h)
  | perdaMercadorias              -- i)
  deriving DecidableEq, Repr

/-- When the establishment, deposit or related rights were transferred. -/
inductive Transmissao
  | nenhumaOuAntesDoCrime
  | entreCrimeEProcesso (adquirenteDeBoaFe : Bool)
  | aposInstauracaoDoProcesso
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 17 n.º 1 d) (vigor 2002-11-05). A transfer does not stand in the way of closure when made
after the case was opened, or between the crime and the case unless the acquirer was in good faith. `true` means that a
transfer within the rule does not prevent closure; a transfer before the crime is outside the rule (`none`). -/
def encerramentoApesarDaTransmissao : Transmissao → Option Bool
  | .nenhumaOuAntesDoCrime => none
  | .aposInstauracaoDoProcesso => some true
  | .entreCrimeEProcesso boaFe => some (!boaFe)

/-- The facts relevant to the requirements of art. 17 n.º 1. -/
structure CasoPena where
  pressupostosCodigoPenal : Bool
  /-- a): flagrant abuse of the profession -/
  flagranteAbusoProfissao : Bool
  /-- a): committed in an activity that depends on a public title, authorisation or approval -/
  actividadeDependeDeTitulo : Bool
  /-- b): the judgment specifies the benefits and subsidies affected -/
  beneficiosEspecificados : Bool
  /-- b): the benefit is a grant made to the convicted person -/
  atribuicaoConcedidaAoCondenado : Bool
  /-- b): that grant is directly related to the duties whose breach was punished -/
  relacionadaComDeveresViolados : Bool
  /-- b): the benefit is a tax incentive -/
  incentivoFiscal : Bool
  /-- b): the incentive is inherent in the legal regime of the thing or right -/
  inerenteAoRegimeDaCoisa : Bool
  transmissao : Transmissao
  /-- e): the crime was committed in the use of the licences, concessions or authorisations -/
  crimeNoUsoDaLicenca : Bool
  /-- e): the convicted persons hold them -/
  titularDaLicenca : Bool
  /-- g): set up exclusively or predominantly to commit tax crimes -/
  constituidaParaCrimes : Bool
  /-- g): repeated tax crimes show that members or managers are using it for that purpose -/
  praticaReiteradaReveladora : Bool

/-- Source: Lei 15/2001 [anexo] art. 17 n.º 1 a), b), d), e) e g) (vigor 2002-11-05). Whether the penalty may be applied. The
requirements of the Código Penal are always needed; the paragraphs add their own. -/
def penaAplicavel (p : PenaAcessoria) (c : CasoPena) : Bool :=
  c.pressupostosCodigoPenal &&
    match p with
    | .interdicaoActividade => c.flagranteAbusoProfissao || c.actividadeDependeDeTitulo
    | .privacaoSubsidios | .perdaBeneficios | .inibicaoBeneficios =>
        c.beneficiosEspecificados &&
          ((c.atribuicaoConcedidaAoCondenado && c.relacionadaComDeveresViolados)
            || (c.incentivoFiscal && !c.inerenteAoRegimeDaCoisa))
    | .encerramento => encerramentoApesarDaTransmissao c.transmissao != some false
    | .cassacaoOuSuspensaoLicencas => c.crimeNoUsoDaLicenca && c.titularDaLicenca
    | .dissolucao => c.constituidaParaCrimes || c.praticaReiteradaReveladora
    | .privacaoFeirasConcursos | .publicacao | .perdaMercadorias => true

/-- What a limitation of the ban of art. 16 d) could refer to: the events it covers, or a territory. -/
inductive AlvoLimitacao | feiras | mercados | leiloes | arrematacoes | concursosPublicos | areaTerritorial
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 17 n.º 1 c) (vigor 2002-11-05). The court may (not must) limit the ban of artigo 16 d) to particular fairs,
markets, auctions and sales by bidding, or to certain areas; public tenders are not among the events to which it may be narrowed. -/
def podeLimitarA : AlvoLimitacao → Bool
  | .concursosPublicos => false
  | _ => true

/-- The publication of a conviction. -/
structure PublicacaoSentenca where
  numeroDeJornais : Nat
  dia : Dia
  organizadaPeloTribunal : Bool
  identificacaoCondenado : Bool
  naturezaDoCrime : Bool
  circunstanciasFundamentais : Bool
  sancoesAplicadas : Bool

/-- Source: Lei 15/2001 [anexo] art. 17 n.º 1 f) (vigor 2002-11-05). Publication in two periodicals within 30 days after the judgment
becomes final, of an extract prepared by the court with the four listed elements. -/
def publicacaoRegular (transito : Dia) (p : PublicacaoSentenca) : Bool :=
  decide (2 ≤ p.numeroDeJornais) && noPrazo transito 30 p.dia && p.organizadaPeloTribunal
    && p.identificacaoCondenado && p.naturezaDoCrime && p.circunstanciasFundamentais && p.sancoesAplicadas

/-- Source: Lei 15/2001 [anexo] art. 17 n.º 2 (vigor 2002-11-05). Maximum duration in years, counted from the judgment becoming
final; `none` for the penalties to which the limit does not apply. -/
def duracaoMaximaPena : PenaAcessoria → Option Nat
  | .interdicaoActividade | .privacaoSubsidios | .inibicaoBeneficios | .privacaoFeirasConcursos
  | .encerramento | .cassacaoOuSuspensaoLicencas => some 3
  | .perdaBeneficios | .publicacao | .dissolucao | .perdaMercadorias => none

/-- Source: Lei 15/2001 [anexo] art. 17 n.º 2 (vigor 2002-11-05). The last day the penalty may still run. -/
def termoMaximoPena (p : PenaAcessoria) (transito : Date) : Option Date :=
  (duracaoMaximaPena p).map (addYears transito)

/-! ## RGIT art. 28: additional sanctions for contra-ordenações -/

/-- The sanctions of art. 28 n.º 1, with c) split into loss and inhibition. -/
inductive SancaoAcessoria
  | perdaObjectos | privacaoSubsidios | perdaBeneficios | inibicaoBeneficiosFiscaisOuFranquias
  | inibicaoBeneficiosSegurancaSocial | privacaoFeirasConcursos | encerramento
  | cassacaoOuSuspensaoLicencas | publicacao
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 28 n.ºs 1 e 3 (vigor 2017-01-01). Every sanction of the list is available against the agent of a serious (grave)
tax contra-ordenação, if the requirements of the RGCO for that sanction are met; `coimaMaxima` is the abstract maximum
used by artigo 23 to tell serious from simple. -/
def sancaoAplicavel (coimaMaxima : Nat) (pressupostosRGCO : SancaoAcessoria → Bool) (s : SancaoAcessoria) : Bool :=
  !Law.Coimas.rgitSimples coimaMaxima && pressupostosRGCO s

/-- Source: Lei 15/2001 [anexo] art. 28 n.º 2 (vigor 2017-01-01). Undeclared cash (artigo 108 n.º 6) carried wilfully: what exceeds
10 000 EUR is forfeited. `montante` is the cash that is the object of the infraction. -/
def perdaDinheiroLiquido (dolo : Bool) (montante : Cents) : Cents :=
  if dolo = true ∧ montante > 1000000 then montante - 1000000 else 0

/-- The duty to declare starts at exactly 10 000 EUR (art. 108 n.º 6, "igual ou superior"), where nothing is forfeited. For wilful breaches the
offender keeps the first 10 000 EUR and no more, whatever the amount carried. -/
theorem perda_deixa_dez_mil (m : Int) (h : 1000000 ≤ m) : m - perdaDinheiroLiquido true m = 1000000 := by
  unfold perdaDinheiroLiquido; unfold Cents
  by_cases h1 : m > 1000000 <;> simp [h1] <;> omega

/-- Source: Lei 15/2001 [anexo] art. 28 n.º 4 (vigor 2017-01-01). The inhibition from obtaining tax benefits and customs exemptions lasts at most two
years. `none`: the paragraph sets no limit for that sanction (RGCO artigo 21 n.º 2, subsidiary, has a general one). -/
def duracaoMaximaSancao28 : SancaoAcessoria → Option Nat
  | .inibicaoBeneficiosFiscaisOuFranquias => some 2
  | _ => none

/-- What a tax benefit relates to, for art. 28 n.º 4. -/
inductive LigacaoBeneficio | rendimento | despesa | patrimonio | prestacoesSegurancaSocial | outra
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 28 n.º 4 (vigor 2017-01-01). The inhibition may fall on any benefit or incentive linked, directly or
indirectly, to taxes on income, expenditure or property or to contributions to social security. -/
def inibicaoPodeRecair : LigacaoBeneficio → Bool
  | .outra => false
  | _ => true

/-- Source: Lei 15/2001 [anexo] art. 28 n.º 5 (vigor 2017-01-01). Goods whose import or export is prohibited are always declared forfeited, whatever
the gravity of the infraction. -/
def mercadoriaPerdida (importacaoOuExportacaoProibida perdaDecretadaNosTermosGerais : Bool) : Bool :=
  importacaoOuExportacaoProibida || perdaDecretadaNosTermosGerais

/-! ## RGIT arts. 28-A and 32-A: regularisation -/

/-- The notice of art. 28-A. -/
structure Notificacao28A where
  dia : Dia
  interpelaParaRegularizar : Bool
  informaDireitoAReducao : Bool   -- of the coima, under art. 30

/-- Source: Lei 15/2001 [anexo] art. 28-A n.º 2 (vigor 2021-02-27). What the notice must contain. -/
def notificacao28ACompleta (n : Notificacao28A) : Bool := n.interpelaParaRegularizar && n.informaDireitoAReducao

/-- Source: Lei 15/2001 [anexo] art. 28-A n.º 1 (vigor 2021-02-27). Once the infraction is known the offender is notified to regularise the tax
situation within 30 days. -/
def regularizou28A (n : Notificacao28A) (regularizacao : Option Dia) : Bool :=
  match regularizacao with
  | none => false
  | some d => decide (d ≤ n.dia + 30)

/-- State of the tax situation behind the infraction. -/
inductive Regularizacao | total | parcial | nenhuma | jaImpossivel
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 32-A n.ºs 1 e 2 (vigor 2021-02-27). Regularising means fulfilling the tax obligations that gave rise to the
infraction (`cumpridas` out of `devidas`), when that is still possible. -/
def classificaRegularizacao (aindaPossivel : Bool) (cumpridas devidas : Nat) : Regularizacao :=
  if devidas ≤ cumpridas then .total
  else if aindaPossivel = false then .jaImpossivel
  else if cumpridas = 0 then .nenhuma else .parcial

/-- Source: Lei 15/2001 [anexo] art. 32-A n.º 2 (vigor 2021-02-27). For reduction, dispensation or special mitigation of the coima: when
regularisation is no longer possible only the remaining requirements count. -/
def requisitosBeneficio (r : Regularizacao) (restantesRequisitos : Bool) : Bool :=
  restantesRequisitos && (decide (r = .total) || decide (r = .jaImpossivel))

/-- Percentage of the legal minimum payable under art. 30 n.º 1 b), or `none` without a right to reduction.
Source: Lei 15/2001 [anexo] art. 32-A n.º 3 (vigor 2021-02-27). Partial regularisation gives a reduction of 40 % (60 % is paid) instead of
the reduction to 50 % of artigo 30 n.º 1 b). -/
def percentagem30b (r : Regularizacao) (restantesRequisitos : Bool) : Option Nat :=
  if requisitosBeneficio r restantesRequisitos then some 50
  else if restantesRequisitos = true ∧ r = .parcial then some 60
  else none

/-- Amount payable in hundredths of a cent: the percentage of the (negligence) minimum, with the 25 EUR floor of art. 26 n.º 3 for
reduced coimas. -/
def coimaReduzida (minimo pct : Nat) : Nat := max (pct * minimo) (100 * Law.Coimas.rgitMinReduced)

/-- With full regularisation this is the art. 30 n.º 1 b) amount already modelled in `Law.Coimas` (there in eighths of a cent). -/
theorem coimaReduzida_50 (minimo : Nat) : 8 * coimaReduzida minimo 50 = 100 * Law.Coimas.art30b8 minimo := by
  unfold coimaReduzida Law.Coimas.art30b8 Law.Coimas.rgitMinReduced; omega

/-- Partial regularisation never pays less than full, and pays more for every minimum above 41,66 EUR. Reading "é de 40 %"
as "to 40 %" would reverse the order: strictly cheaper than full regularisation for every minimum above 50 EUR. -/
theorem leitura_para_40_incoerente (minimo : Nat) :
    coimaReduzida minimo 50 ≤ coimaReduzida minimo 60 ∧
    (coimaReduzida minimo 50 < coimaReduzida minimo 60 ↔ 4166 < minimo) ∧
    (coimaReduzida minimo 40 < coimaReduzida minimo 50 ↔ 5000 < minimo) := by
  unfold coimaReduzida Law.Coimas.rgitMinReduced; omega

/-! ## RGIT arts. 36, 38 and 42: the criminal inquiry -/

/-- Who finds the offender in the act. The first three are the entities of art. 35 n.º 6. -/
inductive QuemPresencia
  | agenteAdministracaoTributaria   -- or, by art. 35 n.º 7, of the social security administration
  | orgaoPoliciaCriminal | orgaoMarinhaDeGuerra
  | outraPessoa                     -- a private person (not a judicial authority or police entity of CPP 255 n.º 1 a))
  deriving DecidableEq, Repr

/-- What the person present does. -/
inductive ActuacaoFlagrante | procedeADetencao | podeDeter | naoDetem
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 36 (vigor 1900-01-01). In flagrante delicto for a tax crime punishable with prison, the entities of
artigo 35 n.º 6 make the arrest, under CPP artigo 255, whose n.º 1 b) lets any other person do so when no authority is present or can be called in
useful time. -/
def detencaoEmFlagrante (flagrante crimeTributario punivelComPrisao autoridadePresenteOuChamavel : Bool)
    (q : QuemPresencia) : ActuacaoFlagrante :=
  if flagrante && crimeTributario && punivelComPrisao then
    match q with
    | .outraPessoa => if autoridadePresenteOuChamavel then .naoDetem else .podeDeter
    | _ => .procedeADetencao
  else .naoDetem

/-- Where seized items are kept. -/
inductive DestinoApreendidos
  | estanciaAduaneiraOuDepositoPublico
  | outroDeposito           -- art. 39
  | usoProvisorioBrigadaFiscal
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 38 n.ºs 1 e 2 (vigor 1900-01-01). Seized goods, vehicles, weapons and instruments go to customs stations or
public deposits unless these lack space. By order of the competent judicial authority, those seized by the Brigada Fiscal may be used by it
provisionally, if an interest in the use is recognised, until forfeiture or return is declared. -/
def destinoApreendidos (faltaDeEspaco apreendidosPelaBrigadaFiscal interesseReconhecido despachoAutoridadeJudiciaria
    perdaOuRestituicaoDeclarada : Bool) : DestinoApreendidos :=
  if apreendidosPelaBrigadaFiscal && interesseReconhecido && despachoAutoridadeJudiciaria
      && !perdaOuRestituicaoDeclarada then .usoProvisorioBrigadaFiscal
  else if faltaDeEspaco then .outroDeposito else .estanciaAduaneiraOuDepositoPublico

/-- Source: Lei 15/2001 [anexo] art. 38 n.º 3 (vigor 1900-01-01). For perishable, dangerous or deteriorating things the decision under CPP artigo 185 is
due within two days. The article does not name the starting day, so `inicio` is an input; `true` also when the rule does not apply. -/
def decisaoVendaTempestiva (perecivelPerigosaOuDeterioravel : Bool) (inicio decisao : Dia) : Bool :=
  !perecivelPerigosaOuDeterioravel || noPrazo inicio 2 decisao

/-- Days the affected person has to respond before early sale: "no prazo de 10 dias a contar da notificação", "reduzido para cinco dias" in
urgent cases. Source: DL 78/1987 [corpo] art. 185 n.ºs 3 e 10 (vigor 2026-09-01). -/
def prazoAudicaoCPP185 (especialUrgencia : Bool) : Nat := if especialUrgencia then 5 else 10

/-- **Finding.** If the two days of art. 38 n.º 3 run from the seizure, no decision that waits for the end of the hearing period of
CPP art. 185 (`haud`) respects that limit, even in the urgent form and with notification on the day of the seizure. Outside the theorem: the person
answers early, is unknown or untraceable (CPP 185 n.º 4), or the hearing is dispensed with as a "necessária adaptação". -/
theorem art38n3_impossivel_desde_apreensao (apreensao notificacao decisao : Dia) (urg : Bool)
    (hn : apreensao ≤ notificacao) (haud : notificacao + prazoAudicaoCPP185 urg ≤ decisao) :
    decisaoVendaTempestiva true apreensao decisao = false := by
  have : 5 ≤ prazoAudicaoCPP185 urg := by cases urg <;> decide
  have : ¬ decisao ≤ apreensao + 2 := by omega
  simp [decisaoVendaTempestiva, noPrazo, this]

/-- Counted from the end of the hearing, the two days can be met. -/
theorem art38n3_possivel_desde_audiencia (notificacao : Dia) (urg : Bool) :
    decisaoVendaTempestiva true (notificacao + prazoAudicaoCPP185 urg)
      (notificacao + prazoAudicaoCPP185 urg + 1) = true := by
  simp [decisaoVendaTempestiva, noPrazo]

/-- Who receives the proceeds of the sale. -/
inductive DestinoProduto | aOrdemDoProcesso | proprietario | afectoAPerda
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 38 n.ºs 4 e 5 (vigor 1900-01-01). The proceeds are deposited to the order of the case; if the final decision does
not declare forfeiture they go to the owner. `perdaNaDecisaoFinal = none`: no final decision yet. -/
def destinoProdutoVenda (perdaNaDecisaoFinal : Option Bool) : DestinoProduto :=
  match perdaNaDecisaoFinal with
  | none => .aOrdemDoProcesso
  | some false => .proprietario
  | some true => .afectoAPerda

/-- The tax proceeding (procedimento or processo) on which the criminal classification depends. -/
structure Prejudicial where
  inicio : Date
  /-- date of the definitive act or final decision, if it exists -/
  fim : Option Date

/-- Source: Lei 15/2001 [anexo] art. 42 n.ºs 1 e 2 (vigor 2015-01-01). Last day for the delegated acts of inquiry: eight months from the date the notice of the
crime was acquired, suspended while a tax proceeding on which the classification depends is undecided. `none`: suspended with no end in sight. -/
def termoActosInquerito (noticia : Date) (p : Option Prejudicial) : Option Dia :=
  let base := (addMonths noticia 8).toDays
  match p with
  | none => some base
  | some q =>
    if base < q.inicio.toDays then some base
    else match q.fim with
      | none => none
      | some f => some (base + (f.toDays - max q.inicio.toDays noticia.toDays))

/-- The suspension only lengthens the period, and never by more than the time since the notice of the crime. -/
theorem termoActosInquerito_limites (noticia f : Date) (i : Date) (t : Dia)
    (h : termoActosInquerito noticia (some ⟨i, some f⟩) = some t) :
    (addMonths noticia 8).toDays ≤ t ∧ t ≤ (addMonths noticia 8).toDays + (f.toDays - noticia.toDays) := by
  unfold termoActosInquerito at h
  dsimp only at h
  split at h <;> simp only [Option.some.injEq] at h ⊢ <;> omega

/-- Source: Lei 15/2001 [anexo] art. 42 n.ºs 2 e 4 (vigor 2015-01-01). The inquiry is not closed while a tax proceeding on which the classification depends
is undecided, nor are the investigations concluded while the tax or contributory situation it depends on is not established. -/
def podeEncerrarInquerito (qualificacaoDependeDeSituacaoTributaria processoTributarioPendente
    situacaoApurada : Bool) : Bool :=
  !qualificacaoDependeDeSituacaoTributaria || (!processoTributarioPendente && situacaoApurada)

/-- Source: Lei 15/2001 [anexo] art. 42 n.º 3 (vigor 2015-01-01). Once the investigations are concluded, the competent body sends the Ministério Público a
reasoned opinion together with the record of the inquiry. -/
def remessaAoMPRegular (investigacoesConcluidas parecerFundamentado autoDeInquerito : Bool) : Bool :=
  investigacoesConcluidas && parecerFundamentado && autoDeInquerito

/-! ## RGIT arts. 52 and 76: who applies the coima -/

/-- An article of the RGIT; `aditado` marks the ones with a letter (119.º-A, 125.º-B, ...). -/
structure Artigo where
  n : Nat
  aditado : Bool := false
  deriving DecidableEq, Repr

/-- Type of contra-ordenação for art. 52. -/
inductive TipoCO | aduaneira | fiscal (a : Artigo) | autonoma
  deriving DecidableEq, Repr

/-- The competent authorities. -/
inductive Autoridade
  | autoridadesAduaneiras      -- director-general of customs, directors of customs, heads of customs delegations
  | chefeServicoLocal          -- head of the local tax office of the area of the infraction
  | directorFinancas           -- of the area of the infraction
  | directorUGC                -- Unidade dos Grandes Contribuintes
  deriving DecidableEq, Repr

/-- First list of art. 52 b): arts. 114 and 116 to 126. -/
def listaLocal (a : Artigo) : Bool := a == ⟨114, false⟩ || (decide (116 ≤ a.n) && decide (a.n ≤ 126))

/-- Second list of art. 52 b): arts. 114, 118, 119 and 126 with more than 25 000 EUR of tax missing; arts. 113, 115, 127, 128, 129 always. -/
def listaDirector (a : Artigo) (impostoEmFalta : Cents) : Bool :=
  !a.aditado && ((decide (a.n ∈ [114, 118, 119, 126]) && decide (2500000 < impostoEmFalta))
    || decide (a.n ∈ [113, 115, 127, 128, 129]))

/-- Source: Lei 15/2001 [anexo] art. 52 a) e b) (vigor 2013-01-22). Authority competent to apply the coima (and the additional sanctions, when `comAcessorias`), subject
to special rules elsewhere. `none`: a fiscal article in neither list. -/
def competencia52 (t : TipoCO) (impostoEmFalta : Cents) (grandeContribuinteUGC comAcessorias : Bool) :
    Option Autoridade :=
  let director : Autoridade := if grandeContribuinteUGC then .directorUGC else .directorFinancas
  match t with
  | .aduaneira => some .autoridadesAduaneiras
  | .autonoma => some (if comAcessorias then director else .chefeServicoLocal)
  | .fiscal a =>
    if listaDirector a impostoEmFalta then some director
    else if listaLocal a then some (if comAcessorias then director else .chefeServicoLocal)
    else none

/-- The two lists of art. 52 b) overlap only on arts. 114, 118, 119 and 126 above 25 000 EUR. -/
theorem art52_sobreposicao (a : Artigo) (v : Int) :
    (listaLocal a = true ∧ listaDirector a v = true) ↔
      a.aditado = false ∧ a.n ∈ [114, 118, 119, 126] ∧ 2500000 < v := by
  rcases a with ⟨n, l⟩
  cases l <;> simp [listaLocal, listaDirector]
  unfold Cents
  omega

/-- No gap: every fiscal contra-ordenação of arts. 113 to 129 has a competent authority, whatever the tax missing. -/
theorem art52_sem_lacuna (n : Nat) (v : Cents) (g s : Bool) (h : 113 ≤ n ∧ n ≤ 129) :
    (competencia52 (.fiscal ⟨n, false⟩) v g s).isSome = true := by
  have hl : listaDirector ⟨n, false⟩ v = true ∨ listaLocal ⟨n, false⟩ = true := by
    simp [listaLocal, listaDirector]; omega
  unfold competencia52; dsimp only
  split
  · rfl
  · rcases hl with h' | h'
    · contradiction
    · simp [h']

/-- What the head of the local office does once the evidence is complete. -/
inductive Passo76 | aplicaACoima | remeteAOutraEntidade
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 76 n.ºs 1 e 2 (vigor 1900-01-01). After the evidence the head of the tax office applies the coima if it is within
his competence and no additional sanctions are to be applied; if another tax authority is competent he sends it the case. -/
def passo76 (coimaDaSuaCompetencia haSancoesAcessorias : Bool) : Passo76 :=
  if coimaDaSuaCompetencia && !haSancoesAcessorias then .aplicaACoima else .remeteAOutraEntidade

/-- Arts. 52 and 76 agree for fiscal and autonomous contra-ordenações: the local head applies the coima exactly when art. 52 names him. -/
theorem art76_coerente_com_52 (t : TipoCO) (v : Cents) (g s : Bool) :
    competencia52 t v g s = some .chefeServicoLocal ↔
      passo76 (decide (competencia52 t v g false = some .chefeServicoLocal)) s = .aplicaACoima := by
  cases t with
  | aduaneira => simp [competencia52, passo76]
  | autonoma => cases g <;> cases s <;> simp [competencia52, passo76]
  | fiscal a =>
    simp only [competencia52, passo76]
    by_cases h1 : listaDirector a v = true <;> by_cases h2 : listaLocal a = true <;> cases g <;> cases s <;>
      simp [h1, h2]

/-- Source: Lei 15/2001 [anexo] art. 76 n.º 3 (vigor 1900-01-01). The competent authority may delegate to qualified staff the power to apply the coima or to
close the case. -/
def podeDecidirPorDelegacao (funcionarioQualificado delegacaoDaEntidadeCompetente : Bool) : Bool :=
  funcionarioQualificado && delegacaoDaEntidadeCompetente

/-- Source: Lei 15/2001 [anexo] art. 76 n.º 4 (vigor 1900-01-01). In a concurrence of contra-ordenações, some for the local head and some for other tax
authorities, the other authority applies the coima. With several other authorities the paragraph ("cabe a esta") does not choose, so all are returned. -/
def competenciaConcurso (as : List Autoridade) : List Autoridade :=
  let outras := (as.filter (· != .chefeServicoLocal)).eraseDups
  if outras.isEmpty then as.eraseDups else outras

/-! ## RGIT arts. 63, 70, 72 and 73: the administrative phase -/

/-- Defects of the contra-ordenação case that art. 63 deals with. -/
inductive Vicio
  | autoPorFuncionarioSemCompetencia            -- n.º 1 a)
  | faltaAssinaturaOuElementoEssencial          -- n.º 1 b)
  | faltaNotificacaoParaDefesa                  -- n.º 1 c)
  | faltaRequisitosDaDecisao                    -- n.º 1 d), including its notification
  | autoContraUmSoHavendoOutrosParticipantes    -- n.º 2
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 63 n.ºs 1 e 2 (vigor 1900-01-01). The nullities that cannot be cured. A record drawn up against one agent
when others turn out to have taken part, or to answer for it, is not one. -/
def nulidadeInsuprivel : Vicio → Bool
  | .autoContraUmSoHavendoOutrosParticipantes => false
  | _ => true

/-- An act that follows the void one. -/
structure ActoSubsequente where
  dependeAbsolutamente : Bool
  pecaUtilAoApuramento : Bool

/-- Source: Lei 15/2001 [anexo] art. 63 n.º 3 (vigor 1900-01-01). The nullity annuls the later acts that depend absolutely on the void one, but
papers useful for establishing the facts are kept. -/
def subsiste (v : Vicio) (a : ActoSubsequente) : Bool :=
  !nulidadeInsuprivel v || !a.dependeAbsolutamente || a.pecaUtilAoApuramento

/-- Source: Lei 15/2001 [anexo] art. 63 n.º 4 (vigor 1900-01-01). With the nullities of a) and b) the record still counts as a report (participação). -/
def autoValeComoParticipacao : Vicio → Bool
  | .autoPorFuncionarioSemCompetencia | .faltaAssinaturaOuElementoEssencial => true
  | _ => false

/-- Source: Lei 15/2001 [anexo] art. 63 n.º 5 (vigor 1900-01-01). The nullities are known ex officio and may be raised until the decision becomes definitive
(`none`: not yet definitive). -/
def podeArguirNulidade (v : Vicio) (decisaoDefinitiva : Option Dia) (hoje : Dia) : Bool :=
  nulidadeInsuprivel v && match decisaoDefinitiva with
    | none => true
    | some d => decide (hoje ≤ d)

/-- What the accused may do after the notice of art. 70. -/
inductive Faculdade70
  | defesaEProva | pagamentoAntecipado75 | atenuacaoEspecial32 | dispensa29n2 | pagamentoVoluntario78
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 70 n.º 1 (vigor 2021-02-27). Defence and evidence, early payment, special mitigation and (if its requirements are met)
dispensation within 30 days of the notice; voluntary payment until the decision of the case (`none`: not yet decided). The substantive requirements
of artigos 29, 32, 75 and 78 are the `requisitos` input. -/
def faculdadeDisponivel (f : Faculdade70) (notificacao : Dia) (decisao : Option Dia) (requisitos : Bool) (t : Dia) : Bool :=
  match f with
  | .defesaEProva => noPrazo notificacao 30 t
  | .pagamentoVoluntario78 => requisitos && decide (notificacao ≤ t) && match decisao with
      | none => true
      | some d => decide (t ≤ d)
  | _ => requisitos && noPrazo notificacao 30 t

/-- The notice of art. 70 n.º 1. -/
structure Notificacao70 where
  descreveFactosApurados : Bool
  indicaPunicao : Bool
  comunicaFaculdades : Bool
  baseadoEmAutoDeNoticia : Bool
  juntaCopiaDoAuto : Bool

/-- Source: Lei 15/2001 [anexo] art. 70 n.ºs 1 e 3 (vigor 2021-02-27). Content of the notice; when the case rests on an auto de notícia, a copy of it may replace the
description of the facts. -/
def notificacao70Completa (n : Notificacao70) : Bool :=
  (n.descreveFactosApurados || (n.baseadoEmAutoDeNoticia && n.juntaCopiaDoAuto))
    && n.indicaPunicao && n.comunicaFaculdades

/-- Source: Lei 15/2001 [anexo] art. 72 n.º 1 (vigor 1900-01-01). The head of the office always adds the official material he has or can request to clarify the facts. -/
def deveJuntarElementoOficial (dispoeOuPodeSolicitar esclareceOsFactos : Bool) : Bool :=
  dispoeOuPodeSolicitar && esclareceOsFactos

/-- Source: Lei 15/2001 [anexo] art. 72 n.º 2 (vigor 1900-01-01). At most three witnesses for each infraction. -/
def numeroTestemunhasAdmissivel (infraccoes testemunhas : Nat) : Bool := decide (testemunhas ≤ 3 * infraccoes)

/-- Source: Lei 15/2001 [anexo] art. 72 n.º 2 (vigor 1900-01-01). Witnesses are not sworn; the record is signed by them or states why a signature is missing. -/
def actaInquiricaoRegular (ajuramentada assinadaPelasTestemunhas indicaRazoesDaFalta : Bool) : Bool :=
  !ajuramentada && (assinadaPelasTestemunhas || indicaRazoesDaFalta)

/-- Source: Lei 15/2001 [anexo] art. 72 n.º 3 (vigor 1900-01-01). Witnesses and experts must appear at the tax office of their area of residence and give
evidence; an unjustified absence or refusal costs between one fifth and twice the highest monthly national minimum wage in force on that day (`rmmg`). Bounds are
exact: `5 * s` against `rmmg` and `10 * rmmg`. -/
def sancaoFaltaTestemunhaAdmissivel (rmmg : Cents) (convocadaParaServicoDaResidencia faltaOuRecusa justificada : Bool)
    (s : Cents) : Prop :=
  if convocadaParaServicoDaResidencia = true ∧ faltaOuRecusa = true ∧ justificada = false then rmmg ≤ 5 * s ∧ 5 * s ≤ 10 * rmmg else s = 0

/-- Source: Lei 15/2001 [anexo] art. 73 n.º 1 (vigor 2007-07-01). Goods that were the object of the contra-ordenação may be seized, with the record or
during the case, by the authority competent to apply the coima, when needed as evidence or to secure the tax, coima or costs. -/
def podeApreenderBens (objectoDaContraordenacao noLevantamentoDoAutoOuNoDecursoDoProcesso pelaEntidadeCompetente
    necessariaParaProva necessariaParaGarantia : Bool) : Bool :=
  objectoDaContraordenacao && noLevantamentoDoAutoOuNoDecursoDoProcesso && pelaEntidadeCompetente && (necessariaParaProva || necessariaParaGarantia)

/-- Vehicle used in an infraction of art. 108 or 109, with the goods carried. Values in cents. -/
structure Transporte where
  /-- used in a contra-ordenação of art. 108 or 109 -/
  usadoEm108ou109 : Bool
  valorMercadoriaInfractora : Cents          -- as in art. 108 n.º 2, "esse valor"
  valorMercadoriaInfractoraLiquido : Cents   -- net of tax
  valorRestanteMercadoria : Cents
  /-- proved: used without the knowledge and without the negligence of the owners -/
  donosSemConhecimentoNemNegligencia : Bool

/-- Source: Lei 15/2001 [anexo] art. 73 n.º 2 (vigor 2007-07-01). The vehicle may be seized too, when the goods of the infraction are the part of greater value and
that value net of tax exceeds 3 750 EUR, unless the owners are proved to have had neither knowledge nor negligence. The requirements of n.º 1 are the
`necessaria` input. -/
def podeApreenderTransporte (necessaria : Bool) (t : Transporte) : Bool :=
  necessaria && t.usadoEm108ou109 && decide (t.valorRestanteMercadoria < t.valorMercadoriaInfractora)
    && decide (375000 < t.valorMercadoriaInfractoraLiquido) && !t.donosSemConhecimentoNemNegligencia

/-- The value test for loss of the vehicle in art. 108 n.º 2, which says "esse valor exceda 3750" without "líquido de imposto". -/
def valorPermitePerda108 (t : Transporte) : Bool :=
  decide (t.valorRestanteMercadoria < t.valorMercadoriaInfractora) && decide (375000 < t.valorMercadoriaInfractora)

/-- If "esse valor" of art. 108 n.º 2 includes tax, a vehicle used in descaminho meets the value test for loss but not for the seizure of art. 73 n.º 2
exactly when 3 750 EUR lies between the net and the gross value. -/
theorem apreensao_vs_perda_transporte (t : Transporte) (h : t.usadoEm108ou109 = true)
    (hd : t.donosSemConhecimentoNemNegligencia = false) :
    (valorPermitePerda108 t = true ∧ podeApreenderTransporte true t = false) ↔
      t.valorRestanteMercadoria < t.valorMercadoriaInfractora ∧
      t.valorMercadoriaInfractoraLiquido ≤ 375000 ∧ 375000 < t.valorMercadoriaInfractora := by
  rcases t with ⟨a, g, l, r, b⟩
  simp only at h hd
  subst h; subst hd
  simp [valorPermitePerda108, podeApreenderTransporte]
  unfold Cents at *
  omega

/-- Source: Lei 15/2001 [anexo] art. 73 n.º 3 (vigor 2007-07-01). Weapons and other instruments used, or meant to be used, in the infractions of artigos 108 and 109 are seized,
unless the owners are proved to have had neither knowledge nor negligence. -/
def devemSerApreendidosInstrumentos (usadosOuDestinadosA108ou109 donosSemConhecimentoNemNegligencia : Bool) : Bool :=
  usadosOuDestinadosA108ou109 && !donosSemConhecimentoNemNegligencia

/-- What else must be done on a seizure, by kind of thing. -/
inductive MedidaApreensao
  | depositoEmInstituicaoDeCredito   -- n.º 5, to the order of the competent authorities
  | apreensaoDosDocumentos           -- n.º 6
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 73 n.ºs 5 e 6 (vigor 2007-07-01). Seized cash is deposited in a duly authorised credit institution; with registrable movables the identification
documents are seized too. -/
def medidasComplementares (dinheiroLiquido movelSujeitoARegisto : Bool) : List MedidaApreensao :=
  (if dinheiroLiquido then [.depositoEmInstituicaoDeCredito] else [])
    ++ (if movelSujeitoARegisto then [.apreensaoDosDocumentos] else [])

/-- Source: Lei 15/2001 [anexo] art. 73 n.º 7 (vigor 2007-07-01). The interested party may ask the competent tax court to revoke the seizure, on the ground of illegality. -/
def podePedirRevogacao (interessado fundamentoIlegalidade : Bool) : Bool := interessado && fundamentoIlegalidade

/-- Source: Lei 15/2001 [anexo] art. 73 n.º 8 (vigor 2007-07-01). Once an infraction on vehicle tax or single circulation tax is recorded, the vehicle is seized or immobilised at once and
its circulation documents are seized, until the missing tax obligations are fulfilled. -/
def veiculoRetido (infraccaoISVouIUCAutuada obrigacoesCumpridas : Bool) : Bool :=
  infraccaoISVouIUCAutuada && !obrigacoesCumpridas

/-! ## RGIT arts. 75 and 78: early and voluntary payment -/

/-- The infraction, as far as art. 75 n.º 2 needs it. Values in cents. -/
structure Infraccao75 where
  aduaneira : Bool
  /-- tax missing; `none`: no tax is due -/
  prestacaoEmFalta : Option Cents
  valorAduaneiro : Cents

/-- Source: Lei 15/2001 [anexo] art. 75 n.º 2 (vigor 2021-02-27). Early payment is not available for customs contra-ordenações with more than 15 000 EUR of tax
missing or, where no tax is due, goods of a customs value above 50 000 EUR. -/
def admitePagamentoAntecipado (i : Infraccao75) : Bool :=
  !i.aduaneira || match i.prestacaoEmFalta with
    | some p => decide (p ≤ 1500000)
    | none => decide (i.valorAduaneiro ≤ 5000000)

/-- What is owed: the coima in cents and the costs in half-cents (so that halving is exact). -/
structure Devido where
  coima : Nat
  custas2 : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 75 n.ºs 1 e 3 (vigor 2021-02-27). Whoever pays within the period for the defence pays the legal minimum and half the costs. Without
regularising the tax situation in the legal or fixed period the right is lost, and the case goes on to fix the coima and collect the difference, so `fixada` is
owed in the end. Additional sanctions are unaffected (n.º 2). -/
def devidoAntecipado (i : Infraccao75) (pagouNoPrazoDaDefesa regularizouNoPrazo : Bool) (minimo fixada custas : Nat) : Devido :=
  if admitePagamentoAntecipado i && pagouNoPrazoDaDefesa && regularizouNoPrazo then ⟨minimo, custas⟩
  else ⟨fixada, 2 * custas⟩

/-- Source: Lei 15/2001 [anexo] art. 78 n.ºs 1, 2 e 4 (vigor 2007-01-01). Voluntary payment within 15 days of notification of the fixed coima reduces it to 75 %, never below
the minimum; the reduction is lost without payment in time or without regularising the tax situation before the decision. In quarters of a cent; costs are due in
full, and additional sanctions are unaffected (n.º 3). -/
def coimaVoluntaria4 (minimo fixada : Nat) (notifCoima : Dia) (pagamento : Option Dia) (regularizouAteDecisao : Bool) : Nat :=
  let aTempo : Bool := match pagamento with
    | none => false
    | some d => noPrazo notifCoima 15 d
  if aTempo && regularizouAteDecisao then max (3 * fixada) (4 * minimo) else 4 * fixada

/-- Counting the coima only, not the costs (halved by art. 75, due in full under art. 78): for every coima at or above the minimum, early payment costs at most what voluntary payment does, which costs at most the coima fixed. Waiting costs
nothing exactly when the fixed coima is at most 4/3 of the minimum, and voluntary payment gives no reduction exactly at the minimum. -/
theorem antecipado_le_voluntario (minimo fixada : Nat) (n : Dia) (h : minimo ≤ fixada) :
    let v := coimaVoluntaria4 minimo fixada n (some n) true
    4 * minimo ≤ v ∧ v ≤ 4 * fixada ∧ (v = 4 * minimo ↔ 3 * fixada ≤ 4 * minimo) ∧
      (0 < fixada → (v = 4 * fixada ↔ fixada = minimo)) := by
  simp [coimaVoluntaria4, noPrazo]; omega

/-- **Finding.** A day of voluntary payment that fits both the notice of art. 70 n.º 1 ("até à decisão") and the 15 days of art. 78 n.º 2 (from notification of the
coima fixed by that decision) exists only if the decision is notified on the day it is taken, and is that day. -/
theorem art70_art78_janelas_disjuntas (notifDefesa decisao notifCoima t : Dia) (r : Bool)
    (hd : decisao ≤ notifCoima)
    (h70 : faculdadeDisponivel .pagamentoVoluntario78 notifDefesa (some decisao) r t = true)
    (h78 : noPrazo notifCoima 15 t = true) : t = decisao ∧ notifCoima = decisao := by
  simp [faculdadeDisponivel, noPrazo] at h70 h78; omega

/-! ## RGIT arts. 79 to 84: the decision and the appeals -/

/-- What a decision applying a coima contains. -/
structure Decisao79 where
  identificaInfractorEComparticipantes : Bool
  descricaoSumariaDosFactos : Bool
  normasVioladasEPunitivas : Bool
  coimaESancoesComElementosDeFixacao : Bool
  indicaProibicaoReformatioInPejus : Bool
  ressalvaAgravamentoPorMelhoriaEconomica : Bool
  haMercadoriasApreendidas : Bool
  indicaDestinoDasMercadorias : Bool
  condenacaoEmCustas : Bool

/-- Source: Lei 15/2001 [anexo] art. 79 n.º 1 (vigor 2021-02-27). Required content of the decision; the destination of the goods only matters if goods were seized. -/
def decisaoCompleta (d : Decisao79) : Bool :=
  d.identificaInfractorEComparticipantes && d.descricaoSumariaDosFactos && d.normasVioladasEPunitivas
    && d.coimaESancoesComElementosDeFixacao && d.indicaProibicaoReformatioInPejus
    && d.ressalvaAgravamentoPorMelhoriaEconomica
    && (!d.haMercadoriasApreendidas || d.indicaDestinoDasMercadorias) && d.condenacaoEmCustas

/-- The notification of the decision. -/
structure NotificacaoDecisao where
  termosDaDecisao : Bool
  montanteDasCustas : Bool
  advertenciaPagarOuRecorrerEm30Dias : Bool
  /-- made by the tax service of art. 67 -/
  peloServicoTributarioDo67 : Bool

/-- Source: Lei 15/2001 [anexo] art. 79 n.ºs 2 e 3 (vigor 2021-02-27). Required content and author of the notification. -/
def notificacaoDecisaoRegular (n : NotificacaoDecisao) : Bool :=
  n.termosDaDecisao && n.montanteDasCustas && n.advertenciaPagarOuRecorrerEm30Dias && n.peloServicoTributarioDo67

/-- Defect of art. 63 n.º 1 d) arising from art. 79, if any. -/
def vicioDaDecisao (d : Decisao79) (n : NotificacaoDecisao) : Option Vicio :=
  if decisaoCompleta d && notificacaoDecisaoRegular n then none else some .faltaRequisitosDaDecisao

/-- Source: Lei 15/2001 [anexo] art. 79 n.º 2 (vigor 2021-02-27). The warning: coercive collection follows if within 30 days of the notification the offender neither pays nor appeals. -/
def cobrancaSegundoAdvertencia (notificacao : Dia) (pagamento recurso : Option Dia) (hoje : Dia) : Bool :=
  let feito (x : Option Dia) : Bool := match x with
    | none => false
    | some d => decide (d ≤ notificacao + 30)
  decide (notificacao + 30 < hoje) && !feito pagamento && !feito recurso

/-- How the 30 days of art. 80 run. -/
inductive Contagem
  | continua                              -- calendar days
  | suspensaEmDiasNaoUteis (feriado : Dia → Bool)   -- RGCO art. 60 n.º 1

/-- Working day: Monday to Friday and not a holiday. Same weekday convention as `Law.Date.weekday`. -/
def diaUtil (feriado : Dia → Bool) (d : Dia) : Bool := decide ((d + 2) % 7 < 5) && !feriado d

/-- Number of working days among the `k` days after `inicio`. -/
def diasUteis (feriado : Dia → Bool) (inicio : Dia) : Nat → Nat
  | 0 => 0
  | k + 1 => diasUteis feriado inicio k + (if diaUtil feriado (inicio + (k + 1)) then 1 else 0)

/-- Source: Lei 15/2001 [anexo] art. 80 n.º 1 (vigor 2021-02-27). The appeal is filed within 30 days after notification. In the suspended count day `t` is in time when fewer than 30
working days passed strictly between the notification and `t`. -/
def recursoTempestivo (c : Contagem) (notificacao t : Dia) : Bool :=
  match c with
  | .continua => noPrazo notificacao 30 t
  | .suspensaEmDiasNaoUteis f => decide (notificacao ≤ t) && decide (diasUteis f notificacao (t - notificacao - 1) < 30)

/-- The appeal of art. 80. -/
structure Recurso80 where
  dia : Dia
  /-- filed at the tax service where the case was opened -/
  apresentadoNoServicoDoProcesso : Bool
  /-- addressed to the first-instance tax court of the area of that service -/
  dirigidoAoTribunalTributarioDaArea : Bool
  contemAlegacoes : Bool
  indicaMeiosDeProva : Bool

/-- Source: Lei 15/2001 [anexo] art. 80 n.ºs 1 e 2 (vigor 2021-02-27). Period, place of filing, addressee and content of the appeal against a decision applying coimas or additional sanctions. -/
def recursoRegular (c : Contagem) (notificacao : Dia) (r : Recurso80) : Bool :=
  recursoTempestivo c notificacao r.dia && r.apresentadoNoServicoDoProcesso
    && r.dirigidoAoTribunalTributarioDaArea && r.contemAlegacoes && r.indicaMeiosDeProva

/-- Source: Lei 15/2001 [anexo] art. 80 n.º 3 (vigor 2021-02-27). Until the case is sent to the court (`none`: not yet sent) the authority may revoke its decision. -/
def podeRevogarDecisao (envioAoTribunal : Option Dia) (t : Dia) : Bool :=
  match envioAoTribunal with
  | none => true
  | some e => decide (t ≤ e)

theorem diasUteis_le (f : Dia → Bool) (n k : Nat) : diasUteis f n k ≤ k := by
  induction k with
  | zero => simp [diasUteis]
  | succ k ih => simp only [diasUteis]; split <;> omega

/-- The suspended count is never less generous than the continuous one. -/
theorem contagem_suspensa_mais_favoravel (f : Dia → Bool) (n t : Dia)
    (h : recursoTempestivo .continua n t = true) : recursoTempestivo (.suspensaEmDiasNaoUteis f) n t = true := by
  simp [recursoTempestivo, noPrazo] at *
  have := diasUteis_le f n (t - n - 1)
  omega

/-- Any seven consecutive days hold at most five working days. -/
theorem diasUteis_semana (f : Dia → Bool) (n k : Nat) : diasUteis f n (k + 7) ≤ diasUteis f n k + 5 := by
  have step : ∀ j, diasUteis f n (j + 1) ≤ diasUteis f n j + 1 ∧
      (5 ≤ (n + (j + 1) + 2) % 7 → diasUteis f n (j + 1) ≤ diasUteis f n j) := by
    intro j
    simp only [diasUteis, diaUtil]
    refine ⟨by split <;> omega, fun h => ?_⟩
    have h' : ¬ (n + (j + 1) + 2) % 7 < 5 := by omega
    simp [h']
  have h0 := step k; have h1 := step (k + 1); have h2 := step (k + 2); have h3 := step (k + 3)
  have h4 := step (k + 4); have h5 := step (k + 5); have h6 := step (k + 6)
  simp only [Nat.add_assoc, Nat.reduceAdd] at *
  have hr : (n + k) % 7 = 0 ∨ (n + k) % 7 = 1 ∨ (n + k) % 7 = 2 ∨ (n + k) % 7 = 3 ∨ (n + k) % 7 = 4 ∨
      (n + k) % 7 = 5 ∨ (n + k) % 7 = 6 := by omega
  rcases hr with h | h | h | h | h | h | h <;> omega

/-- With the count of RGCO art. 60 an appeal is in time at least until the 40th calendar day, whatever the weekday of the notification. So, if the 30 days
of the warning of art. 79 n.º 2 ran continuously, from day 31 to day 40 collection could start while the appeal is still open. -/
theorem recurso_ainda_tempestivo_ate_dia_40 (f : Dia → Bool) (n t : Dia) (h : n + 30 < t ∧ t ≤ n + 40) :
    recursoTempestivo (.suspensaEmDiasNaoUteis f) n t = true ∧
      cobrancaSegundoAdvertencia n none none t = true ∧ recursoTempestivo .continua n t = false := by
  refine ⟨?_, by simp [cobrancaSegundoAdvertencia]; omega, by simp [recursoTempestivo, noPrazo]; omega⟩
  obtain ⟨j, hj, hj1, hj2⟩ : ∃ j, t - n - 1 = j + 28 ∧ 2 ≤ j ∧ j ≤ 11 := ⟨t - n - 29, by omega, by omega, by omega⟩
  have a := diasUteis_semana f n j
  have b := diasUteis_semana f n (j + 7)
  have c := diasUteis_semana f n (j + 14)
  have d := diasUteis_semana f n (j + 21)
  have e : diasUteis f n j ≤ 9 := by
    by_cases h7 : 7 ≤ j
    · have g := diasUteis_semana f n (j - 7)
      have g' := diasUteis_le f n (j - 7)
      rw [Nat.sub_add_cancel h7] at g; omega
    · have := diasUteis_le f n j; omega
  simp only [Nat.add_assoc, Nat.reduceAdd] at b c d
  simp [recursoTempestivo, hj]; omega

/-- Source: Lei 15/2001 [anexo] art. 81 n.º 1 (vigor 1900-01-01). The head of the tax office sends the case to the competent tax court within 30 days of receiving the petition. -/
def remessaTempestiva (recepcaoDaPeticao remessa : Dia) : Bool := noPrazo recepcaoDaPeticao 30 remessa

/-- Who may appeal from the judgment. -/
inductive Recorrente | arguido | representanteFazendaPublica | ministerioPublico | outro
  deriving DecidableEq, Repr

/-- Source: Lei 15/2001 [anexo] art. 83 n.º 1 (vigor 2023-08-29). Appeal to the Tribunal Central Administrativo, except when the coima applied does not exceed a quarter of the `alcada` of the first-instance
judicial courts and no additional sanction is applied. -/
def sentencaRecorrivel (alcada coima : Nat) (haSancaoAcessoria : Bool) (r : Recorrente) : Bool :=
  decide (r ≠ .outro) && (haSancaoAcessoria || decide (alcada < 4 * coima))

/-- With the first-instance alçada of 5 000 EUR (Lei 62/2013 art. 44 n.º 1) the line is 1 250 EUR. -/
example : sentencaRecorrivel 500000 125000 false .arguido = false
    ∧ sentencaRecorrivel 500000 125001 false .arguido = true := by decide

/-- What starts the period for the appeal from the judgment. -/
structure Comunicacao83 where
  /-- decided by order, without a hearing: day the order was notified -/
  notificacaoDespacho : Option Dia
  audiencia : Dia
  arguidoCompareceu : Bool
  notificacaoSentenca : Dia

/-- Source: Lei 15/2001 [anexo] art. 83 n.º 3 (vigor 2023-08-29). Thirty days from notification of the order, from the trial hearing or, if the accused did not appear, from notification of the judgment. -/
def termoRecurso83 (c : Comunicacao83) : Dia :=
  30 + match c.notificacaoDespacho with
    | some d => d
    | none => if c.arguidoCompareceu then c.audiencia else c.notificacaoSentenca

/-- Source: Lei 15/2001 [anexo] art. 84 (vigor 2021-02-27). The appeal suspends only if within 30 days the accused gives a guarantee in any form allowed by the tax laws, or shows in the same period that he cannot,
in whole or in part, for lack of means. -/
def efeitoSuspensivo (inicio : Dia) (garantiaPrestada insuficienciaDemonstrada : Option Dia) : Bool :=
  let aTempo (x : Option Dia) : Bool := match x with
    | none => false
    | some d => decide (d ≤ inicio + 30)
  aTempo garantiaPrestada || aTempo insuficienciaDemonstrada

/-- An appeal in time avoids collection under the words of the warning of art. 79 n.º 2, yet without guarantee or proof of insufficiency it has no suspensive
effect under art. 84: the warning does not tell the offender that appealing alone is not enough. -/
theorem garantia_e_advertencia (n r hoje inicio : Dia) (h : r ≤ n + 30) :
    cobrancaSegundoAdvertencia n none (some r) hoje = false ∧ efeitoSuspensivo inicio none none = false := by
  simp [cobrancaSegundoAdvertencia, efeitoSuspensivo, h]

end Law.Acts.Lei_15_2001.P001
