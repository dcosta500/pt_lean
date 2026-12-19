import Law.Common

/-!
# Lei 110/1991 (Estatuto da Ordem dos Médicos Dentistas): appeals, registration, elections, organs, discipline

## Articles formalized (source: `Lei 110/1991 [anexo]`, consolidated text in `data/dre.sqlite3`)
* art. 6 (hierarchical appeal: 8 days, written and reasoned, to the deciding organ; contentious appeal of definitive
  and executory acts);
* art. 9 (compulsory registration; refusal ground for 5 years after a final conviction for illegal practice;
  provisional registration; conversion; re-application);
* art. 10 (stage regulation: at most 12 months, test within 2 months; impediments to registration);
* art. 13 o) (exemption from dues: total incapacity over 60 days, retirement, provided the dentist does not practise);
* art. 15 (eligibility; president, secretário-geral, CDD: Portuguese nationality and 5 years of practice in Portugal);
* art. 16 (mandate of three civil years; no accumulation);
* art. 17 (lists: substitutes up to 50 %, filing by 1 October of the election year, 50 subscribers "(ou 10%)");
* art. 22 (loss of office: competent organ, two thirds of the members);
* art. 26 (vacancy of a collegial organ: majority of voting members; how each vacancy is filled; 90 days; term until
  the end of the current triennium);
* art. 31 (who convenes; compulsory convocation on request of the CD or one fifth of members; 20 days' notice);
* art. 32 (simple majority, two thirds for statute amendments, three quarters for extinction; validity);
* art. 37 (quorum: one third of the registered dentists, any number one hour later);
* art. 43, 48, 52 (quorum, majority and casting vote of the conselho directivo, conselho fiscal and CDD);
* art. 44 n.º 1 g) (60 days to decide registration requests) and n.º 2 (delegation);
* art. 62 (disciplinary prescription: 3 years, or the longer criminal period; continuation at the defendant's request);
* art. 73, 80, 84, 85 (response 8 days, defence 15 days, alegações 15 days; windows for notification abroad / by
  edital; late filing on justo impedimento);
* art. 76 (instruction: 4 months; suspension at most one year; no appeal);
* art. 78 (preventive suspension: grounds, unanimity, at most 3 months, deducted from suspension penalties);
* art. 86 (examination of the file for at most 5 days during the defence / alegações periods).

## Modelling choices and readings
* Short periods are whole days elapsed from the trigger (in time iff `elapsed ≤ period`); the statute does not say how
  days are counted. Longer periods (art. 62, 76, 78) are whole months.
* Judgment facts ("motivo justificado", "idoneidade", "justo impedimento", "indícios julgados suficientes", the grounds
  of art. 78 n.º 1 a)) are `Bool` inputs.
* "Simples maioria" of votes: more votes for than against; "dois terços / três quartos dos votos" (art. 32): of the
  votes cast for or against (abstentions not counted). Art. 22 n.º 4 "dois terços dos votos dos respectivos membros":
  two thirds of the organ's members.
* Art. 9 n.º 4: a conviction is "só por si, motivo para a recusa"; it is modelled as a ground that permits refusal
  within the five years after the trânsito em julgado (whether the CD refuses is an input).
* Art. 13 o): the proviso "desde que não exerçam a profissão" is read as applying to both cases.
* Art. 15 n.º 1 "quotas em dia, até um ano antes da data de apresentação da candidatura" is kept as one `Bool` input.
* Art. 17 n.º 4 "um mínimo de cinquenta médicos dentistas (ou 10%)": read as "either suffices"; the alternative
  (50 always) is also given and the two differ only when fewer than 500 are registered (`subscritores_leituras`).
* Art. 78 n.º 2 "unanimidade": every member present votes for.

## Notes (not findings)
* Art. 84 (headed "Alterações") and art. 85 have identical text (alegações, 15 days); both are encoded by the same
  definition. The heading of art. 84 looks like a consolidation artefact.
* Art. 31 n.º 2 says the bastonário convenes, n.º 3 the "presidente da APMD"; the statute mixes APMD and OMD names.
* Art. 31 n.º 4 cites "artigo 28.º, alínea c)" without the n.º; art. 28 (read from the DB) has its alíneas in n.º 3, and
  c) is the extinction of the APMD, consistently with art. 32 n.º 1.
* Art. 16 n.º 4 and art. 17 n.º 5 both set up an electoral commission (mesa + list representatives); they overlap.
* Art. 37 with art. 32: one hour after the scheduled time any attendance suffices, so 3 present members voting for can
  extinguish the association (`extincao_com_tres_presentes`). This is the usual second-call design, noted only.
* Art. 76: the suspension of n.º 2 c) ends the instruction, so the 4 months of n.º 1 and the year of n.º 3 can add up to
  16 months, still below the 36-month prescription of art. 62 (`instrucao_maxima_antes_prescricao`); whether the
  prescription is suspended meanwhile is not said.

## Findings
None.

## Left out
Art. 9 n.º 2 (refers to art. 3 n.º 2, not read) beyond an input; art. 10 n.º 1 c)-d) (regulation content without a
number); art. 13 other alíneas (rights without a decidable condition); art. 44 n.º 1 other alíneas (competences);
art. 22 n.º 1 and art. 43 n.º 1, art. 48 n.º 1 (place of meeting).
-/

namespace Law.Acts.Lei_110_1991.P013

open Law

/-! ## Appeals (art. 6) -/

/-- Source: Lei 110/1991 [anexo] art. 6 n.º 2 (vigor 2003-09-06). A hierarchical appeal is admissible when filed
within 8 days, by written and reasoned request, addressed to the organ competent to decide it. -/
def recursoHierarquicoAdmissivel (diasDecorridos : Nat) (escrito fundamentado dirigidoOrgaoCompetente : Bool) : Bool :=
  diasDecorridos ≤ 8 && escrito && fundamentado && dirigidoOrgaoCompetente

/-- Source: Lei 110/1991 [anexo] art. 6 n.º 3 (vigor 2003-09-06). Contentious appeal to the administrative courts
lies from definitive and executory acts of the organs. -/
def recursoContenciosoCabe (definitivo executorio : Bool) : Bool := definitivo && executorio

/-! ## Registration (art. 9, art. 10, art. 44 g)) -/

/-- Status of the applicant as regards illegal practice of the profession (art. 9 n.ºs 4-6). -/
inductive ExercicioIlegal
  | nenhum
  | indiciosSemDecisao            -- indications judged sufficient by the CD, no judicial decision yet
  | absolvido
  | condenado (transito : Date)   -- date of the trânsito em julgado of the conviction
  deriving DecidableEq, Repr

inductive DecisaoInscricao
  | definitiva | provisoria | recusada
  deriving DecidableEq, Repr

/-- Source: Lei 110/1991 [anexo] art. 9 n.º 4 (vigor 2003-09-06). A conviction for illegal practice is a ground of
refusal during the five years after the trânsito em julgado. -/
def dentroCincoAnos (transito pedido : Date) : Bool :=
  decide (pedido < ⟨transito.y + 5, transito.m, transito.d⟩)

/-- Source: Lei 110/1991 [anexo] art. 10 n.º 2 (vigor 2003-09-06). Cannot be registered: who lacks idoneidade
(declared by the CDD after hearing, n.º 3), is not in full enjoyment of civil rights, or is declared incapable by a
final judgment. -/
def impedido (semIdoneidade semDireitosCivis incapaz : Bool) : Bool :=
  semIdoneidade || semDireitosCivis || incapaz

/-- Source: Lei 110/1991 [anexo] art. 9 n.ºs 4-7 (vigor 2003-09-06). Decision on a registration request
(including a renewed request under n.º 7): refusal within five years of a conviction if the CD uses that ground;
provisional registration while indications of illegal practice await a judicial decision; definitive otherwise
(including after acquittal, n.º 6). Art. 10 n.ºs 1-2: no registration without the stage or with an impediment. -/
def decisaoInscricao (estagioCumprido semImpedimento : Bool) (ex : ExercicioIlegal) (pedido : Date)
    (cdUsaFundamentoRecusa : Bool) : DecisaoInscricao :=
  if !(estagioCumprido && semImpedimento) then .recusada else
  match ex with
  | .condenado t => if dentroCincoAnos t pedido && cdUsaFundamentoRecusa then .recusada else .definitiva
  | .indiciosSemDecisao => .provisoria
  | .nenhum | .absolvido => .definitiva

/-- Source: Lei 110/1991 [anexo] art. 9 n.º 6 (vigor 2003-09-06). When the judicial decision is handed down, a
provisional registration becomes definitive on acquittal, and on conviction n.º 4 applies (refusal ground). -/
def conversaoProvisoria (absolutoria : Bool) (cdUsaFundamentoRecusa : Bool) : DecisaoInscricao :=
  if absolutoria then .definitiva else if cdUsaFundamentoRecusa then .recusada else .definitiva

/-- Source: Lei 110/1991 [anexo] art. 9 n.º 8 (vigor 2003-09-06). Refusal and provisional registration must be
reasoned and notified. -/
def exigeFundamentacao : DecisaoInscricao → Bool
  | .definitiva => false
  | _ => true

/-- After the five-year window a conviction is no longer a refusal ground (art. 9 n.º 7). -/
theorem condenacao_caduca (t p : Date) (h : ¬ p < ⟨t.y + 5, t.m, t.d⟩) (b : Bool) :
    decisaoInscricao true true (.condenado t) p b = .definitiva := by
  simp [decisaoInscricao, dentroCincoAnos, h]

/-- Source: Lei 110/1991 [anexo] art. 10 n.º 1 a)-b) (vigor 2003-09-06). The stage regulation must cap the stage at
12 months and set the test within at most two months of the end of training. -/
def regulamentoEstagioConforme (duracaoMaxMeses prazoTesteMeses : Nat) : Bool :=
  duracaoMaxMeses ≤ 12 && prazoTesteMeses ≤ 2

/-- Source: Lei 110/1991 [anexo] art. 10 n.º 1 a)-b) (vigor 2003-09-06). Under any conforming regulation the test
takes place at most 14 months after the stage begins. -/
theorem teste_ate_14_meses (d t : Nat) (h : regulamentoEstagioConforme d t = true) : d + t ≤ 14 := by
  simp [regulamentoEstagioConforme] at h; omega

/-- Source: Lei 110/1991 [anexo] art. 44 n.º 1 g) (vigor 2003-09-06). The CD decides registration requests within
60 days. -/
def inscricaoDecididaEmPrazo (diasDesdePedido : Nat) : Bool := diasDesdePedido ≤ 60

/-- Source: Lei 110/1991 [anexo] art. 44 n.º 2 (vigor 2003-09-06). The CD may entrust one of its members with any of
its powers that is not, by its nature, incompatible with individual exercise. -/
def delegavel (compativelExercicioIndividual : Bool) : Bool := compativelExercicioIndividual

/-! ## Exemption from dues (art. 13 o)) -/

/-- Source: Lei 110/1991 [anexo] art. 13 o) (vigor 2003-09-06). Exemption from dues during total incapacity for
work exceeding 60 days and after retirement, provided the dentist does not practise. -/
def isentoQuotas (diasIncapacidadeTotal : Nat) (reformado exerce : Bool) : Bool :=
  (decide (diasIncapacidadeTotal > 60) || reformado) && !exerce

/-! ## Elections (art. 15, 16, 17) -/

/-- Source: Lei 110/1991 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Eligibility for the organs: registration in
force, no disciplinary sanction graver than advertência, dues paid up to one year before the candidacy. -/
def elegivel (inscricaoEmVigor sancaoMaisGraveQueAdvertencia quotasEmDia : Bool) : Bool :=
  inscricaoEmVigor && !sancaoMaisGraveQueAdvertencia && quotasEmDia

inductive Cargo
  | presidente | secretarioGeral | membroCDD | outro
  deriving DecidableEq, Repr

/-- Source: Lei 110/1991 [anexo] art. 15 n.º 2 (vigor 1900-01-01). President, secretário-geral and members of the
CDD must also be Portuguese with at least five years of practice in Portugal. -/
def elegivelCargo (c : Cargo) (base portugues : Bool) (anosExercicioPortugal : Nat) : Bool :=
  match c with
  | .outro => base
  | _ => base && portugues && decide (anosExercicioPortugal ≥ 5)

/-- Source: Lei 110/1991 [anexo] art. 16 n.º 2 (vigor 1999-01-09). The mandate lasts three civil years: an organ
whose triennium starts in year `y` serves until 31 December of `y + 2`. Art. 26 n.º 6 (vigor 2003-09-06): organs
elected after a vacancy serve only until the end of the current triennium. -/
def fimMandato (anoInicioTrienio : Nat) : Date := ⟨anoInicioTrienio + 2, 12, 31⟩

/-- An organ elected after a vacancy in any year of the triennium never serves past the ordinary end. -/
theorem intercalar_nao_excede (y e : Nat) (h1 : y ≤ e) (h2 : e ≤ y + 2) :
    (fimMandato y).y + 1 - e ≤ 3 := by simp [fimMandato]; omega

/-- Source: Lei 110/1991 [anexo] art. 17 n.º 2 (vigor 1999-01-09). Substitutes up to 50 % of the effective
candidates. -/
def suplentesConformes (efetivos suplentes : Nat) : Bool := 2 * suplentes ≤ efetivos

/-- Source: Lei 110/1991 [anexo] art. 17 n.º 3 (vigor 1999-01-09). Lists are filed by 1 October of the election
year. -/
def listaTempestiva (anoEleicao : Nat) (entrega : Date) : Bool :=
  entrega.y == anoEleicao && decide (entrega ≤ ⟨anoEleicao, 10, 1⟩)

/-- Source: Lei 110/1991 [anexo] art. 17 n.º 4 (vigor 1999-01-09). Each list is subscribed by at least fifty dentists
"(ou 10%)" in full enjoyment of their rights: reading "either suffices". -/
def subscritoresSuficientes (inscritos subscritores : Nat) : Bool :=
  decide (subscritores ≥ 50) || decide (10 * subscritores ≥ inscritos)

/-- Source: Lei 110/1991 [anexo] art. 17 n.º 4 (vigor 1999-01-09). Alternative reading: fifty always required. -/
def subscritoresCinquenta (subscritores : Nat) : Bool := decide (subscritores ≥ 50)

/-- The readings differ exactly when the 10 % is below fifty, i.e. fewer than 500 registered dentists. -/
theorem subscritores_leituras (n s : Nat) :
    subscritoresSuficientes n s ≠ subscritoresCinquenta s ↔ (s < 50 ∧ n ≤ 10 * s) := by
  unfold subscritoresSuficientes subscritoresCinquenta
  by_cases h1 : s ≥ 50 <;> by_cases h2 : 10 * s ≥ n <;> simp [h1, h2] <;> omega

/-! ## Loss of office and vacancy (art. 22, art. 26) -/

inductive Orgao
  | conselhoDirectivo | conselhoFiscal | cdd | mesaAG | outro
  deriving DecidableEq, Repr

inductive Titular
  | presidenteAPMD | secretarioGeral | membro (o : Orgao) | orgaoInteiro (o : Orgao)
  deriving DecidableEq, Repr

/-- Source: Lei 110/1991 [anexo] art. 22 n.ºs 4-5 (vigor 1900-01-01). Organ competent to declare the loss of office:
the CD for the president and the secretário-geral, the organ itself for its members, the CDD when a whole organ
fails. -/
def competentePerda : Titular → Orgao
  | .presidenteAPMD | .secretarioGeral => .conselhoDirectivo
  | .membro o => o
  | .orgaoInteiro _ => .cdd

/-- Source: Lei 110/1991 [anexo] art. 22 n.ºs 2 e 4 (vigor 1900-01-01). Loss of office: failure of assiduity or
diligence, or obstruction, without justified reason, declared by two thirds of the votes of the members of the
competent organ. -/
def perdeCargo (incumpreOuDificulta motivoJustificado : Bool) (membros votosFavor : Nat) : Bool :=
  incumpreOuDificulta && !motivoJustificado && decide (3 * votosFavor ≥ 2 * membros)

/-- Source: Lei 110/1991 [anexo] art. 26 n.º 1 (vigor 2003-09-06). A collegial organ is vacant when the majority of
its voting members are simultaneously affected by the circumstances of arts. 21-23 or death. -/
def vacatura (membrosComVoto afetados : Nat) : Bool := decide (2 * afetados > membrosComVoto)

inductive Provimento
  | cooptacaoCD                 -- n.º 2: remaining CD members elect replacements
  | acumulacaoMesaAG            -- n.º 3: members of the mesa of the AG accumulate
  | eleicaoCDD (prazoDias : Nat)  -- n.º 4
  | eleicaoGeral (prazoDias : Nat) -- n.º 5
  deriving DecidableEq, Repr

/-- Source: Lei 110/1991 [anexo] art. 26 n.ºs 2-5 (vigor 2003-09-06). How a vacancy is filled. `cdVago`/`cfVago`/
`cddVago` say which collegial organs are vacant (other collegial organs are folded into `outroVago`);
`cooptacaoPossivel` says whether the remaining CD members suffice for n.º 2. Returns `none` when no rule applies.
CF and CDD vacant together (CD in office) are filled separately; only the CDD election is returned. -/
def provimento (cdVago cfVago cddVago outroVago cooptacaoPossivel : Bool) : Option Provimento :=
  if cdVago && (cfVago || cddVago || outroVago) then some (.eleicaoGeral 90)
  else if cdVago then (if cooptacaoPossivel then some .cooptacaoCD else some (.eleicaoGeral 90))
  else if cddVago then some (.eleicaoCDD 90)
  else if cfVago then some .acumulacaoMesaAG
  else none

/-! ## General assembly (art. 31, 32, 37) -/

inductive Convocante
  | presidenteMesa | bastonario
  deriving DecidableEq, Repr

/-- Source: Lei 110/1991 [anexo] art. 31 n.ºs 1-2 (vigor 2003-09-06). Ordinary assemblies and extraordinary ones for
elections on vacancy are convened by the president of the mesa (or the vice-president); the others by the
bastonário. -/
def convocante (ordinaria eleicaoVacatura : Bool) : Convocante :=
  if ordinaria || eleicaoVacatura then .presidenteMesa else .bastonario

/-- Source: Lei 110/1991 [anexo] art. 31 n.º 3 (vigor 2003-09-06). The president must convene an extraordinary
assembly when requested by the CD or by one fifth of the registered dentists, if the object is lawful and in the
interest of the profession. -/
def convocacaoObrigatoria (pedidoCD : Bool) (inscritos requerentes : Nat) (objetoLegal interesseProfissao : Bool) : Bool :=
  (pedidoCD || decide (5 * requerentes ≥ inscritos)) && objetoLegal && interesseProfissao

/-- Source: Lei 110/1991 [anexo] art. 31 n.ºs 4-7 (vigor 2003-09-06). Convocation formalities: letters (with
documents or ballots where required) sent at least 20 days before the meeting; an assembly on extinction
(art. 28 n.º 3 c)) needs a prior favourable opinion of the CD. -/
def convocatoriaRegular (diasAntecedencia : Nat) (cartasComOrdemDataLocal documentosEnviados : Bool)
    (extincao parecerFavoravelCD : Bool) : Bool :=
  decide (diasAntecedencia ≥ 20) && cartasComOrdemDataLocal && documentosEnviados && (!extincao || parecerFavoravelCD)

inductive ObjetoAG
  | comum | alteracaoEstatuto | extincao
  deriving DecidableEq, Repr

/-- Source: Lei 110/1991 [anexo] art. 32 n.º 1 (vigor 1900-01-01). Majority: simple; two thirds for statute
amendments (art. 28 n.º 3 b)); three quarters for extinction (art. 28 n.º 3 c)), counted on votes cast. -/
def maioriaAG : ObjetoAG → (favor contra : Nat) → Bool
  | .comum, f, c => decide (f > c)
  | .alteracaoEstatuto, f, c => decide (3 * f ≥ 2 * (f + c)) && decide (f > 0)
  | .extincao, f, c => decide (4 * f ≥ 3 * (f + c)) && decide (f > 0)

/-- Source: Lei 110/1991 [anexo] art. 37 (vigor 1900-01-01). The assembly works with one third of the registered
dentists, or with any attendance one hour later. -/
def quorumAG (inscritos presentes minutosAposHora : Nat) : Bool :=
  decide (3 * presentes ≥ inscritos) || decide (minutosAposHora ≥ 60)

/-- Source: Lei 110/1991 [anexo] art. 32 n.ºs 1-2 (vigor 1900-01-01). A resolution is valid if the convocation
formalities of art. 31 were met, the matter is within the assembly's competence, the quorum of art. 37 holds and the
required majority is reached. -/
def deliberacaoAGValida (o : ObjetoAG) (convocatoriaOk competencia : Bool)
    (inscritos presentes minutos favor contra : Nat) : Bool :=
  convocatoriaOk && competencia && quorumAG inscritos presentes minutos && maioriaAG o favor contra

/-- The three majorities are nested: three quarters implies two thirds implies simple majority. -/
theorem maiorias_encadeadas (f c : Nat) :
    (maioriaAG .extincao f c = true → maioriaAG .alteracaoEstatuto f c = true) ∧
    (maioriaAG .alteracaoEstatuto f c = true → maioriaAG .comum f c = true) := by
  simp only [maioriaAG, Bool.and_eq_true, decide_eq_true_eq]
  constructor <;> intro h <;> omega

/-- Second call (art. 37) with art. 32: three members present, all voting for, suffice for extinction. -/
theorem extincao_com_tres_presentes (inscritos : Nat) :
    deliberacaoAGValida .extincao true true inscritos 3 60 3 0 = true := by
  simp [deliberacaoAGValida, quorumAG, maioriaAG]

/-! ## Collegial organs: quorum and casting vote (art. 43, 48, 52) -/

/-- Outcome of a vote decided by majority with a casting vote on ties (`voto` = the casting voter's side). -/
def resultadoComVotoQualidade (favor contra : Nat) (votoQualidadeFavor : Bool) : Bool :=
  if favor > contra then true else if favor < contra then false else votoQualidadeFavor

/-- Source: Lei 110/1991 [anexo] art. 43 n.ºs 2-4 (vigor 1900-01-01). The CD meets at least monthly; it deliberates
with at least three members with deliberative power, including the president or vice-president; simple majority of
those present, casting vote of the president (or vice-president) on a tie. -/
def deliberacaoCD (presentesDeliberativos : Nat) (presidenteOuVicePresente : Bool) (favor contra : Nat)
    (votoQualidadeFavor : Bool) : Bool :=
  decide (presentesDeliberativos ≥ 3) && presidenteOuVicePresente &&
    resultadoComVotoQualidade favor contra votoQualidadeFavor

/-- Source: Lei 110/1991 [anexo] art. 43 n.º 2 (vigor 1900-01-01). At least one CD meeting per month. -/
def reunioesCDConformes (reunioesNoMes : Nat) : Bool := reunioesNoMes ≥ 1

/-- Source: Lei 110/1991 [anexo] art. 48 n.ºs 2-4 (vigor 1900-01-01). The CF meets at least twice a year; it
deliberates only with all members present; majority, casting vote of the president. -/
def deliberacaoCF (membros presentes : Nat) (favor contra : Nat) (votoPresidenteFavor : Bool) : Bool :=
  decide (presentes = membros) && resultadoComVotoQualidade favor contra votoPresidenteFavor

/-- Source: Lei 110/1991 [anexo] art. 48 n.º 2 (vigor 1900-01-01). At least two CF meetings per year. -/
def reunioesCFConformes (reunioesNoAno : Nat) : Bool := reunioesNoAno ≥ 2

/-- Source: Lei 110/1991 [anexo] art. 52 n.ºs 1-3 (vigor 1999-01-09). The CDD is convened by the president or by
two vogais jointly; it deliberates with at least three members present; majority, casting vote of the president or,
in his absence, of the member with the oldest registration. -/
def deliberacaoCDD (convocadoPresidente : Bool) (vogaisConvocantes presentes favor contra : Nat)
    (votoQualidadeFavor : Bool) : Bool :=
  (convocadoPresidente || decide (vogaisConvocantes ≥ 2)) && decide (presentes ≥ 3) &&
    resultadoComVotoQualidade favor contra votoQualidadeFavor

/-- With a casting vote there is never a deadlock: on a tie the casting voter decides, both ways. -/
theorem empate_decide (n : Nat) (b : Bool) : resultadoComVotoQualidade n n b = b := by
  simp [resultadoComVotoQualidade]

/-! ## Disciplinary procedure (art. 62, 73, 76, 78, 80, 84-86) -/

/-- Source: Lei 110/1991 [anexo] art. 62 n.ºs 1-2 (vigor 1900-01-01). Prescription period of the disciplinary
procedure in months: 36, or the criminal prescription period when the infraction is also a crime and that period is
longer. -/
def prazoPrescricaoMeses (tambemCrime : Bool) (prazoCriminalMeses : Nat) : Nat :=
  if tambemCrime && decide (prazoCriminalMeses > 36) then prazoCriminalMeses else 36

/-- Source: Lei 110/1991 [anexo] art. 62 n.º 3 (vigor 1900-01-01). Prescription is known ex officio, but the
defendant may ask for the procedure to continue. -/
def processoProssegue (tambemCrime : Bool) (prazoCriminalMeses mesesDecorridos : Nat) (arguidoRequer : Bool) : Bool :=
  decide (mesesDecorridos < prazoPrescricaoMeses tambemCrime prazoCriminalMeses) || arguidoRequer

theorem prescricao_minima (c : Bool) (p : Nat) : 36 ≤ prazoPrescricaoMeses c p := by
  unfold prazoPrescricaoMeses
  split
  · next h => simp only [Bool.and_eq_true, decide_eq_true_eq] at h; omega
  · omega

/-- A filing period with a special window for notification abroad or by edital (the relator fixes the period). -/
structure PrazoProcessual where
  normal : Nat
  minEstrangeiro : Nat
  maxEstrangeiro : Nat

/-- Source: Lei 110/1991 [anexo] art. 73 n.ºs 1-2 (vigor 1900-01-01). Response to the notification: 8 days from
receipt; 15 to 30 days when notified abroad or by edital. -/
def prazoResposta : PrazoProcessual := ⟨8, 15, 30⟩

/-- Source: Lei 110/1991 [anexo] art. 80 n.ºs 1-2 (vigor 2003-09-06). Defence: 15 days; 30 to 60 days when notified
abroad or by edital. -/
def prazoDefesa : PrazoProcessual := ⟨15, 30, 60⟩

/-- Source: Lei 110/1991 [anexo] art. 84 n.º 1 (vigor 2003-09-06). Source: Lei 110/1991 [anexo] art. 85 n.º 1
(vigor 2003-09-06). Alegações: 15 days (no special window). -/
def prazoAlegacoes : PrazoProcessual := ⟨15, 15, 15⟩

/-- The period that applies: the normal one, or the one fixed by the relator inside the window. `none` when the
fixed period lies outside the window. -/
def prazoAplicavel (p : PrazoProcessual) (estrangeiroOuEdital : Bool) (fixadoRelator : Nat) : Option Nat :=
  if estrangeiroOuEdital then
    (if p.minEstrangeiro ≤ fixadoRelator && fixadoRelator ≤ p.maxEstrangeiro then some fixadoRelator else none)
  else some p.normal

/-- Source: Lei 110/1991 [anexo] art. 73 n.º 3 (vigor 1900-01-01). Source: Lei 110/1991 [anexo] art. 80 n.º 3
(vigor 2003-09-06). Source: Lei 110/1991 [anexo] art. 84 n.º 2 (vigor 2003-09-06). Source: Lei 110/1991 [anexo]
art. 85 n.º 2 (vigor 2003-09-06). A filing is admitted when in time, or late on justo impedimento (invoked with
evidence) if the relator accepts it. -/
def pecaAdmitida (prazo diasDecorridos : Nat) (justoImpedimento relatorAceita : Bool) : Bool :=
  decide (diasDecorridos ≤ prazo) || (justoImpedimento && relatorAceita)

/-- Notification abroad / by edital never shortens a period (art. 73, 80). -/
theorem estrangeiro_nunca_encurta (k : Nat) :
    (∀ v, prazoAplicavel prazoResposta true k = some v → prazoResposta.normal < v) ∧
    (∀ v, prazoAplicavel prazoDefesa true k = some v → prazoDefesa.normal < v) := by
  simp only [prazoAplicavel, prazoResposta, prazoDefesa, if_true]
  constructor <;> intro v h <;> split at h <;> simp_all <;> omega

/-- Source: Lei 110/1991 [anexo] art. 86 (vigor 1900-01-01). During the defence and alegações periods the file may
be lent for examination for at most five days. -/
def exameConforme (diasExame : Nat) : Bool := diasExame ≤ 5

/-- The five-day examination always fits inside the normal defence and alegações periods. -/
theorem exame_cabe_no_prazo : 5 ≤ prazoDefesa.normal ∧ 5 ≤ prazoAlegacoes.normal := by decide

inductive DespachoInstrucao
  | acusacao | arquivamento | suspensao
  deriving DecidableEq, Repr

/-- Source: Lei 110/1991 [anexo] art. 76 n.ºs 1 e 3 (vigor 2003-09-06). Instruction ends within four months; a
suspension awaiting better evidence lasts at most one year, after which the relator accuses or archives. -/
def instrucaoNoPrazo (mesesInstrucao : Nat) : Bool := mesesInstrucao ≤ 4

def suspensaoInstrucaoConforme (mesesSuspensao : Nat) : Bool := mesesSuspensao ≤ 12

/-- Source: Lei 110/1991 [anexo] art. 76 n.º 4 (vigor 2003-09-06). The despachos ending the instruction are not
appealable. -/
def despachoRecorrivel (_ : DespachoInstrucao) : Bool := false

/-- Instruction plus maximal suspension (16 months) stays below the 36-month prescription (art. 62). -/
theorem instrucao_maxima_antes_prescricao (i s : Nat) (c : Bool) (p : Nat)
    (hi : instrucaoNoPrazo i = true) (hs : suspensaoInstrucaoConforme s = true) :
    i + s < prazoPrescricaoMeses c p := by
  have := prescricao_minima c p
  simp [instrucaoNoPrazo, suspensaoInstrucaoConforme] at hi hs; omega

/-- Source: Lei 110/1991 [anexo] art. 78 n.ºs 1-3 (vigor 1999-01-09). Preventive suspension: only after the
accusation, on risk of new serious infractions / disturbance of the process, or criminal pronúncia for a
professional crime or a crime with pena maior; unanimous resolution; at most three months. -/
def suspensaoPreventivaValida (aposAcusacao riscoOuPerturbacao pronunciaCriminal : Bool)
    (presentes favor mesesSuspensao : Nat) : Bool :=
  aposAcusacao && (riscoOuPerturbacao || pronunciaCriminal) && decide (favor = presentes) && decide (presentes > 0) &&
    decide (mesesSuspensao ≤ 3)

/-- Source: Lei 110/1991 [anexo] art. 78 n.º 4 (vigor 1999-01-09). Preventive suspension is always deducted from a
suspension penalty (days still to serve). -/
def suspensaoAcumprir (diasPena diasPreventiva : Nat) : Nat := diasPena - diasPreventiva

theorem desconto_nunca_agrava (p q : Nat) : suspensaoAcumprir p q ≤ p := by
  unfold suspensaoAcumprir; omega

/-- One dissenting vote defeats a preventive suspension. -/
theorem um_voto_contra_basta (a r c : Bool) (p f k : Nat) (h : f < p) :
    suspensaoPreventivaValida a r c p f k = false := by
  have : f ≠ p := by omega
  simp [suspensaoPreventivaValida, this]

end Law.Acts.Lei_110_1991.P013
