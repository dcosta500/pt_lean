import Law.Penal.Especial

/-!
# Código Penal (DL n.º 48/95) — batch 007: arts. 329 to 354

## Formalized
* Crimes against the rule-of-law State: arts. 329, 330, 331, 332, 333, 334.
* Electoral crimes: arts. 336, 337, 338, 339, 340, 341, 342 and the aggravation of art. 343.
* Common provisions: arts. 344 (preparatory acts), 346 (accessory penalty).
* Crimes against public authority: arts. 347, 348-A, 349, 350, 351, 352, 353, 354.

## Modelling choices
* Frames come from `Law.Penal.Especial` (ticks of 1/60 month, fines in days): `rng` is "de a a b", `upTo` is "até",
  `upToF` / `upToM` add the alternative fine. "Até" starts at the 1 month of art. 41 n.º 1, and "multa" without
  limits is the 10 to 360 days of art. 47 n.º 1.
* Each article is a function from the facts to `Option Pena`; `none` means that this article does not punish them.
  Facts that need judgment ("falsas ou tendenciosas", "gravemente", "ilegitimamente", "concertando as suas forças")
  are `Bool` inputs. Intent is an explicit input only where the text asks for a special one; all these crimes need
  dolo (art. 13), except art. 351, whose "negligência grosseira" is an input.
* `Pena.subsidiaria` records "se pena mais grave lhe não couber por força de outra disposição legal", and
  `Pena.tentativaExpressa` records "a tentativa é punível". Without the latter, art. 23 n.º 1 decides.
* Fines aggravated by a third are rounded down to whole days (`Especial.agg3`): 10 days become 13 and not 13 1/3.

## Readings
* Art. 330 n.º 2 b) "pelos meios referidos na alínea anterior": passed as an input, because it can mean false news
  (alínea a)) or the public means of the opening words.
* Arts. 333 n.º 1 and 334: the "ministro da República" counts as one of the entities of n.º 1, but has no "membros".
  The office is named as in the text; art. 132 n.º 2 l) already says "Representante da República".
* Arts. 339 to 342 refer to an "eleição referida no n.º 1 do artigo 338.º", a list that ends "ou a referendos".
  Whether a referendum is such an "eleição" is the parameter `referendoConta`. Little turns on it: the
  referendum laws (Lei 15-A/1998, LO 4/2000) punish fraud, coercion and breach of secrecy themselves.
* Art. 346 "membro de assembleia legislativa ou de autarquia local" is read as "member of a legislative assembly" or
  "member of (an organ of) a local authority".
* Art. 352 n.º 2 "até à declaração de contumácia": a surrender on the day of the declaration still counts.

## Findings
* Art. 346 vs art. 338 n.º 1 (`art346_omite_so_parlamento_europeu`): the accessory penalty lists "Presidente da
  República, membro de assembleia legislativa ou de autarquia local", not the European Parliament, although art. 338
  n.º 1 protects its elections. Art. 246 uses the same formula and does list "os deputados ao Parlamento Europeu".
* Art. 333 n.º 4 vs art. 155 n.º 1 c) (`art333_4_mais_brando_que_155`): coercing a member of an organ by violence has
  a milder frame in the special crime than in the general one, and n.º 4 has no subsidiarity clause.
* Art. 333 n.º 2 vs art. 10 n.º 1 of Lei 34/1987 (`art333_2_violencia_mais_branda`): for a holder of political office,
  coercing a regional organ with violence has a milder frame than doing it without violence.

## Left out
* Art. 23 n.º 3 (impossible attempt), art. 345 (special attenuation for danger), concurrence of crimes, and the
  measure of the concrete penalty.
-/

namespace Law.Acts.DL_48_1995.P007

open Law.Penal.Especial (Frame rng upTo upToF upToM yr mo agg3 agg4 attemptFrame attemptThreshold dominates)

/-! ## Penalties, subsidiarity and attempt -/

/-- The penalty an article attaches to a fact, with its two recurrent clauses. -/
structure Pena where
  f : Frame
  /-- "se pena mais grave lhe não couber por força de outra disposição legal" -/
  subsidiaria : Bool := false
  /-- "a tentativa é punível" -/
  tentativaExpressa : Bool := false
  deriving DecidableEq, Repr

/-- The frame that applies, given whether another provision gives the fact a heavier penalty. -/
def Pena.aplicavel (p : Pena) (haPenaMaisGrave : Bool) : Option Frame :=
  if p.subsidiaria && haPenaMaisGrave then none else some p.f

/-- The frame of the attempt, if punishable: by express clause, or because the maximum exceeds 3 years (art. 23
n.ºs 1 and 2). -/
def Pena.tentativa (p : Pena) : Option Frame :=
  if p.tentativaExpressa || decide (attemptThreshold < p.f.hi) then some (attemptFrame p.f) else none

/-! ## Arts. 329 to 332 -/

/-- "destruir, impossibilitar o funcionamento ou desviar dos seus fins normais", "definitiva ou temporariamente,
total ou parcialmente" (so neither duration nor extent matters). -/
inductive AccaoSabotagem
  | destruir | impossibilitarFuncionamento | desviarDosFinsNormais | outra
  deriving DecidableEq, Repr

inductive AlvoSabotagem
  | meiosOuViasDeComunicacao
  | instalacoesDeServicosPublicos
  | instalacoesDeAbastecimentoVital
  | infraEstrutura (relevanteValorEconomiaSegurancaOuDefesa : Bool)
  | outro
  deriving DecidableEq, Repr

def AlvoSabotagem.protegido : AlvoSabotagem → Bool
  | .meiosOuViasDeComunicacao | .instalacoesDeServicosPublicos | .instalacoesDeAbastecimentoVital => true
  | .infraEstrutura v => v
  | .outro => false

/-- Source: DL 48/1995 [corpo] art. 329 (vigor 2007-09-15). Sabotage: 3 to 10 years, only with the intention to destroy, alter or subvert the State. -/
def sabotagem (a : AccaoSabotagem) (alvo : AlvoSabotagem) (intencaoContraEstadoDeDireito : Bool) : Option Pena :=
  if a != .outra && alvo.protegido && intencaoContraEstadoDeDireito then some { f := rng (yr 3) (yr 10) } else none

/-- How the message of art. 330 is spread. -/
inductive Difusao
  | reuniaoPublica
  | meioDeComunicacaoComOPublico
  /-- public, but neither in a public meeting nor through a means of communication with the public -/
  | outraFormaPublica
  | privada
  deriving DecidableEq, Repr

inductive Facto330
  /-- n.º 1 -/
  | incitarDesobedienciaColectiva (aLeisDeOrdemPublica : Bool)
  /-- n.º 2 a) -/
  | divulgarNoticias (falsasOuTendenciosas susceptiveisDeAlarme : Bool)
  /-- n.º 2 b): provoking, or only trying to provoke, divisions within the armed forces, between them and the
  militarised or security forces, or between any of these and the organs of sovereignty -/
  | provocarOuTentarProvocarDivisoes (pelosMeiosDaAlineaAnterior : Bool)
  /-- n.º 2 c) -/
  | incitarLutaPolitica (pelaViolencia : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 330 n.º 1 e 2 (vigor 1900-01-01). Up to 2 years or fine up to 240 days, with intention to subvert the State "pela violência".
N.º 1 asks for a public meeting or a means of communication; n.º 2 for any public act or such a means. -/
def incitamento (intencaoDeSubverterPelaViolencia : Bool) (d : Difusao) (x : Facto330) : Option Pena :=
  let facto : Bool := match x with
    | .incitarDesobedienciaColectiva op => op && (d == .reuniaoPublica || d == .meioDeComunicacaoComOPublico)
    | .divulgarNoticias f s => f && s && d != .privada
    | .provocarOuTentarProvocarDivisoes m => m && d != .privada
    | .incitarLutaPolitica v => v && d != .privada
  if intencaoDeSubverterPelaViolencia && facto then some { f := upToF (yr 2) 240 } else none

/-- The purpose of the contact with a foreign government, party, association, institution, group or agent. -/
inductive Fim331
  /-- a) instructions, directives, money or valuables -/
  | receberInstrucoesOuValores
  /-- b) I) collecting, preparing or publicly spreading news that is false or grossly distorted -/
  | colaborarEmNoticias (falsasOuGrosseiramenteDeformadas : Bool)
  /-- b) II) recruiting agents, or helping with premises, subsidies or propaganda -/
  | colaborarNoAliciamentoOuFacilitacao
  /-- b) III) -/
  | colaborarEmPromessasOuDadivas
  /-- b) IV) -/
  | colaborarEmAmeacaOuFraude
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 331 (vigor 1900-01-01). Contacts with foreign bodies: up to 5 years, unless another provision gives a heavier penalty. -/
def ligacoesComEstrangeiro (intencaoDeSubverterPelaViolencia ligacaoComEntidadeEstrangeira : Bool) (fim : Fim331) :
    Option Pena :=
  let fimPunivel : Bool := match fim with
    | .receberInstrucoesOuValores | .colaborarNoAliciamentoOuFacilitacao | .colaborarEmPromessasOuDadivas
    | .colaborarEmAmeacaOuFraude => true
    | .colaborarEmNoticias f => f
    | .outro => false
  if intencaoDeSubverterPelaViolencia && ligacaoComEntidadeEstrangeira && fimPunivel then
    some { f := upTo (yr 5), subsidiaria := true }
  else none

inductive Simbolo
  /-- n.º 1: the Republic, the national flag or anthem, the arms or emblems of Portuguese sovereignty -/
  | republica | bandeiraNacional | hinoNacional | armasOuEmblemasDaSoberania
  /-- n.º 2: the Autonomous Regions, regional flags or anthems, the emblems of their autonomy -/
  | regiaoAutonoma | bandeiraRegional | hinoRegional | emblemasDaAutonomia
  deriving DecidableEq, Repr

def Simbolo.regional : Simbolo → Bool
  | .regiaoAutonoma | .bandeiraRegional | .hinoRegional | .emblemasDaAutonomia => true
  | _ => false

/-- Source: DL 48/1995 [corpo] art. 332 n.º 1 e 2 (vigor 1900-01-01). Public insult or disrespect to national symbols (2 years or 240 days) or regional ones (half of each). -/
def ultrajeDeSimbolos (publicamente ultrajaOuFaltaAoRespeitoDevido : Bool) (s : Simbolo) : Option Pena :=
  if publicamente && ultrajaOuFaltaAoRespeitoDevido then
    some { f := if s.regional then upToF (yr 1) 120 else upToF (yr 2) 240 }
  else none

/-! ## Arts. 333 and 334: coercion and disturbance of constitutional organs -/

inductive Orgao
  | soberania | governoProprioRegional | autarquiaLocal
  deriving DecidableEq, Repr

/-- Against whom the fact is committed. -/
inductive Alvo333
  | orgao (o : Orgao)
  | ministroDaRepublica
  | membro (o : Orgao)
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 333 n.º 1, 2, 3 e 4 (vigor 1900-01-01). Preventing or constraining, by violence or threat of violence, the free exercise of functions.
Only n.ºs 1 and 2 give way to a heavier penalty in another provision. -/
def coaccaoContraOrgao (violenciaOuAmeacaDeViolencia impedeOuConstrangeLivreExercicio : Bool) (a : Alvo333) :
    Option Pena :=
  if violenciaOuAmeacaDeViolencia && impedeOuConstrangeLivreExercicio then
    some (match a with
      | .orgao .soberania | .ministroDaRepublica => { f := rng (yr 1) (yr 8), subsidiaria := true }
      | .orgao .governoProprioRegional => { f := rng (yr 1) (yr 5), subsidiaria := true }
      | .orgao .autarquiaLocal => { f := upTo (yr 3) }
      | .membro .soberania => { f := upTo (yr 5) }
      | .membro .governoProprioRegional => { f := upTo (yr 3) }
      | .membro .autarquiaLocal => { f := upTo (yr 2) })
  else none

/-- Source: DL 48/1995 [corpo] art. 334 (vigor 1900-01-01). Illegitimate disturbance with tumult, disorder or shouting.
a) covers the functioning of the bodies of art. 333 n.ºs 1 and 2, only if the agent is not a member; b) the functions of
the persons of art. 333 n.º 4 a) and b), whoever the agent is. Local authorities are in neither. -/
def perturbacaoDeOrgao (comTumultoDesordemOuVozearia ilegitimamente agenteEMembroDoOrgao : Bool) (a : Alvo333) :
    Option Pena :=
  if comTumultoDesordemOuVozearia && ilegitimamente then
    match a with
    | .orgao .soberania | .ministroDaRepublica => if agenteEMembroDoOrgao then none else some { f := upTo (yr 3) }
    | .orgao .governoProprioRegional => if agenteEMembroDoOrgao then none else some { f := upTo (yr 1) }
    | .membro .soberania => some { f := upTo (yr 2) }
    | .membro .governoProprioRegional => some { f := upTo (mo 6) }
    | .orgao .autarquiaLocal | .membro .autarquiaLocal => none
  else none

/-- For an outsider, the targets that art. 333 protects from coercion but art. 334 does not protect from disturbance
are exactly the organs of local authorities and their members. -/
theorem art334_lacuna_autarquias (a : Alvo333) :
    ((coaccaoContraOrgao true true a).isSome = true ∧ perturbacaoDeOrgao true true false a = none) ↔
      (a = .orgao .autarquiaLocal ∨ a = .membro .autarquiaLocal) := by
  cases a with
  | orgao o => cases o <;> decide
  | ministroDaRepublica => decide
  | membro o => cases o <;> decide

/-- Comparison value, not a formalization of the article: art. 155 n.º 1 c), coercion (art. 154 n.º 1) "por meio de
violência ou de ameaça com mal importante" against one of the persons of art. 132 n.º 2 l), "no exercício das suas
funções ou por causa delas", has 1 to 5 years. That list includes the "membro de órgão de soberania", the "membro de
órgão do governo próprio das regiões autónomas" and the "membro de órgão das autarquias locais". -/
def coaccaoAgravada155 : Frame := rng (yr 1) (yr 5)

/-- **Finding.** For every kind of organ, coercing one of its members by violence has a milder frame in the special
crime of art. 333 n.º 4 than in the general crime of arts. 154 n.º 1 and 155 n.º 1 c): the minimum is lower in all
three cases and the maximum is lower for regional and local members (3 and 2 years against 5). N.º 4 has no
"se pena mais grave lhe não couber" clause, unlike n.ºs 1 and 2, so a heavier provision does not displace it.
Depends on reading art. 333 n.º 4 as the special rule that prevails over art. 155; if art. 155 prevails instead,
n.º 4 is never applied to coercion that fits both. -/
theorem art333_4_mais_brando_que_155 (o : Orgao) :
    ∃ p, coaccaoContraOrgao true true (.membro o) = some p ∧ p.subsidiaria = false ∧
      p.f.lo < coaccaoAgravada155.lo ∧ dominates coaccaoAgravada155 p.f = true ∧
      (p.f.hi < coaccaoAgravada155.hi ↔ o ≠ .soberania) := by
  cases o
  · exact ⟨{ f := upTo (yr 5) }, by decide⟩
  · exact ⟨{ f := upTo (yr 3) }, by decide⟩
  · exact ⟨{ f := upTo (yr 2) }, by decide⟩

/-- Comparison value, not a formalization of the article: art. 10 n.º 1 of Lei 34/1987 (vigor 2015-04-27). A holder
of political office who prevents or constrains the free exercise of the functions of an organ of sovereignty or of a
regional organ "por meio não violento nem de ameaça de violência" has 2 to 8 years. With violence it does not apply. -/
def coaccaoPorTitular (violenciaOuAmeacaDeViolencia : Bool) : Option Frame :=
  if violenciaOuAmeacaDeViolencia then none else some (rng (yr 2) (yr 8))

/-- **Finding.** A holder of political office who coerces an organ of a Region without violence faces 2 to 8 years; with
violence the special law no longer applies and art. 333 n.º 2 gives 1 to 5 years. The violent form stays milder in
both limits even after the general aggravation of a quarter for holders of political office (art. 5 of Lei 34/1987).
The subsidiarity clause of n.º 2 does not help on a literal reading, because art. 10 n.º 1 excludes violence
in terms; reading it to include violence "por maioria de razão" meets art. 1 n.º 3 of the Código Penal. -/
theorem art333_2_violencia_mais_branda :
    ∃ naoViolenta violenta,
      coaccaoPorTitular false = some naoViolenta ∧ coaccaoPorTitular true = none ∧
      coaccaoContraOrgao false true (.orgao .governoProprioRegional) = none ∧
      coaccaoContraOrgao true true (.orgao .governoProprioRegional) = some violenta ∧
      (agg4 violenta.f).lo < naoViolenta.lo ∧ (agg4 violenta.f).hi < naoViolenta.hi :=
  ⟨rng (yr 2) (yr 8), { f := rng (yr 1) (yr 5), subsidiaria := true }, by decide⟩

/-! ## Arts. 336 to 343: electoral crimes -/

inductive Facto336
  /-- n.º 1 a) -/
  | provocarPropriaInscricao (fornecendoElementosFalsos : Bool)
  /-- n.º 1 b) -/
  | inscreverOutraPessoa (sabendoQueNaoTemDireito : Bool)
  /-- n.º 1 c) -/
  | impedirInscricaoDeOutraPessoa (sabendoQueTemDireito : Bool)
  /-- n.º 1 d) -/
  | falsificarRecenseamentoDeOutroModo
  /-- n.º 2: not drawing up, or not correcting, the electoral registers -/
  | naoElaborarOuCorrigirCadernos (membroDeComissaoDeRecenseamento intuitoFraudulento : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 336 n.º 1, 2 e 3 (vigor 1900-01-01). Falsifying the electoral register; attempt punishable in both numbers. -/
def falsificacaoDoRecenseamento : Facto336 → Option Pena
  | .provocarPropriaInscricao c | .inscreverOutraPessoa c | .impedirInscricaoDeOutraPessoa c =>
      if c then some { f := upToF (yr 1) 120, tentativaExpressa := true } else none
  | .falsificarRecenseamentoDeOutroModo => some { f := upToF (yr 1) 120, tentativaExpressa := true }
  | .naoElaborarOuCorrigirCadernos m i =>
      if m && i then some { f := upToM (yr 3), tentativaExpressa := true } else none

inductive Meio337
  | violencia | ameacaDeViolencia | artificioFraudulento | outro
  deriving DecidableEq, Repr

/-- What the voter is led to do. -/
inductive Resultado337
  | naoSeInscrever | inscreverSeForaDaUnidadeOuLocalProprio | inscreverSeParaAlemDoPrazo | outro
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 337 n.º 1 e 2 (vigor 1900-01-01). Leading a voter not to register, or to register in the wrong place or late. -/
def obstrucaoAInscricao (m : Meio337) (r : Resultado337) : Option Pena :=
  if m != .outro && r != .outro then
    some { f := upToF (yr 1) 120, subsidiaria := true, tentativaExpressa := true }
  else none

/-- What the assembly or electoral college is for. -/
inductive Escrutinio
  | orgaoDeSoberania | parlamentoEuropeu | orgaoDeRegiaoAutonoma | orgaoDeAutarquiaLocal | referendo
  | outro
  deriving DecidableEq, Repr

/-- The list of art. 338 n.º 1. -/
def Escrutinio.doArt338 : Escrutinio → Bool
  | .outro => false
  | _ => true

/-- "eleição referida no n.º 1 do artigo 338.º" (arts. 339 to 342). `referendoConta`: whether a referendum, which n.º 1
names next to the elections, is such an "eleição". -/
def Escrutinio.eleicaoReferida (referendoConta : Bool) : Escrutinio → Bool
  | .referendo => referendoConta
  | e => e.doArt338

inductive Meio338
  | violencia | ameacaDeViolencia | participandoEmTumultoDesordemOuVozearia | outro
  deriving DecidableEq, Repr

inductive Facto338
  /-- n.º 1: preventing, or seriously disturbing, the holding, functioning or counting -/
  | impedir (m : Meio338) (e : Escrutinio)
  | perturbar (gravemente : Bool) (m : Meio338) (e : Escrutinio)
  /-- n.º 2 -/
  | entrarArmado (pertenceAForcaPublicaAutorizada : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 338 n.º 1, 2 e 3 (vigor 2007-09-15). Disturbing an electoral assembly (3 years or fine) and entering one armed (1 year or 120 days); attempt punishable. -/
def perturbacaoDeAssembleia : Facto338 → Option Pena
  | .impedir m e => if m != .outro && e.doArt338 then some { f := upToM (yr 3), tentativaExpressa := true } else none
  | .perturbar g m e =>
      if g && m != .outro && e.doArt338 then some { f := upToM (yr 3), tentativaExpressa := true } else none
  | .entrarArmado autorizada => if autorizada then none else some { f := upToF (yr 1) 120, tentativaExpressa := true }

inductive Facto339
  /-- a) voting in more than one section or assembly, more than once, or with several lists -/
  | votoMultiplo
  /-- a) "actuar por qualquer forma que conduza a um falso apuramento do escrutínio" -/
  | outraFormaQueConduzAFalsoApuramento
  /-- b) falsifying the count, the publication or the official record of the result -/
  | falsearApuramentoPublicacaoOuActa
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 339 n.º 1 e 2 (vigor 1900-01-01). Electoral fraud: up to 2 years or fine up to 240 days in all its forms; attempt punishable. -/
def fraudeEmEleicao (referendoConta : Bool) (e : Escrutinio) (_x : Facto339) : Option Pena :=
  if e.eleicaoReferida referendoConta then some { f := upToF (yr 2) 240, tentativaExpressa := true } else none

inductive Meio340
  | violencia | ameacaDeViolencia | ameacaDeGraveMal | outro
  deriving DecidableEq, Repr

inductive EfeitoNoEleitor
  | votar | naoVotar | votarEmCertoSentido
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 340 (vigor 1900-01-01). Coercing a voter to vote, not to vote, or to vote a certain way: up to 5 years, subsidiary. -/
def coaccaoDeEleitor (referendoConta : Bool) (e : Escrutinio) (m : Meio340) (_r : EfeitoNoEleitor) : Option Pena :=
  if e.eleicaoReferida referendoConta && m != .outro then some { f := upTo (yr 5), subsidiaria := true } else none

inductive Facto341
  /-- a) leading a voter to vote, not to vote, or to vote a certain way -/
  | influenciarEleitor (medianteArtificioFraudulento : Bool) (r : EfeitoNoEleitor)
  /-- b) -/
  | comprarVoto | venderVoto
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 341 n.º 1 e 2 (vigor 1900-01-01). Deceiving a voter, or buying or selling a vote: up to 1 year or 120 days; attempt punishable. -/
def fraudeECorrupcaoDeEleitor (referendoConta : Bool) (e : Escrutinio) (x : Facto341) : Option Pena :=
  let facto : Bool := match x with
    | .influenciarEleitor a _ => a
    | .comprarVoto | .venderVoto => true
  if e.eleicaoReferida referendoConta && facto then some { f := upToF (yr 1) 120, tentativaExpressa := true } else none

/-- Source: DL 48/1995 [corpo] art. 342 (vigor 1900-01-01). Learning, or telling another person, how a voter voted, in breach of a rule that protects the secrecy of a secret ballot. -/
def violacaoDoSegredo (referendoConta : Bool) (e : Escrutinio)
    (escrutinioSecreto violaDisposicaoQueAsseguraOSegredo tomaOuDaConhecimentoDoVoto : Bool) : Option Pena :=
  if e.eleicaoReferida referendoConta && escrutinioSecreto && violaDisposicaoQueAsseguraOSegredo &&
      tomaOuDaConhecimentoDoVoto then
    some { f := upToF (yr 1) 120 }
  else none

/-- A fact under one of the articles of the electoral section. -/
inductive CrimeEleitoral
  | art336 (x : Facto336)
  | art337 (m : Meio337) (r : Resultado337)
  | art338 (x : Facto338)
  | art339 (e : Escrutinio) (x : Facto339)
  | art340 (e : Escrutinio) (m : Meio340) (r : EfeitoNoEleitor)
  | art341 (e : Escrutinio) (x : Facto341)
  | art342 (e : Escrutinio) (secreto violaDisposicao conhecimento : Bool)

def CrimeEleitoral.pena (referendoConta : Bool) : CrimeEleitoral → Option Pena
  | .art336 x => falsificacaoDoRecenseamento x
  | .art337 m r => obstrucaoAInscricao m r
  | .art338 x => perturbacaoDeAssembleia x
  | .art339 e x => fraudeEmEleicao referendoConta e x
  | .art340 e m r => coaccaoDeEleitor referendoConta e m r
  | .art341 e x => fraudeECorrupcaoDeEleitor referendoConta e x
  | .art342 e s v c => violacaoDoSegredo referendoConta e s v c

/-- "com ressalva da prevista no n.º 2 do artigo 336.º" -/
def CrimeEleitoral.ressalvado : CrimeEleitoral → Bool
  | .art336 (.naoElaborarOuCorrigirCadernos _ _) => true
  | _ => false

inductive Agente343
  | membroDeComissaoRecenseadora
  | membroDeSeccaoOuAssembleiaDeVoto
  /-- delegate of a political party to the commission, section or assembly -/
  | delegadoDePartido
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 343 (vigor 1900-01-01). The penalties of the section, except art. 336 n.º 2, rise by a third in both limits for the listed agents. -/
def penaEleitoral (referendoConta : Bool) (c : CrimeEleitoral) (a : Agente343) : Option Pena :=
  (c.pena referendoConta).map fun p =>
    if a != .outro && !c.ressalvado then { p with f := agg3 p.f } else p

/-- Before the aggravation of art. 343: either the crime is art. 342, with its fixed penalty, or the
attempt is punishable, by the express clause or because the maximum is 5 years. -/
theorem tentativa_sem_agravacao (rc : Bool) (c : CrimeEleitoral) (q : Pena)
    (hq : c.pena rc = some q) :
    ((∃ e s v k, c = .art342 e s v k) ∧ q = { f := upToF (yr 1) 120 }) ∨
    ((¬ ∃ e s v k, c = .art342 e s v k) ∧
      (q.tentativaExpressa = true ∨ q = { f := upTo (yr 5), subsidiaria := true })) := by
  cases c with
  | art336 x =>
    right; refine ⟨by simp, Or.inl ?_⟩
    cases x <;> simp only [CrimeEleitoral.pena, falsificacaoDoRecenseamento] at hq <;>
      (try split at hq) <;> simp_all <;> subst hq <;> rfl
  | art337 m r =>
    right; refine ⟨by simp, Or.inl ?_⟩
    simp only [CrimeEleitoral.pena, obstrucaoAInscricao] at hq
    split at hq <;> simp at hq; subst hq; rfl
  | art338 x =>
    right; refine ⟨by simp, Or.inl ?_⟩
    cases x <;> simp only [CrimeEleitoral.pena, perturbacaoDeAssembleia] at hq <;>
      split at hq <;> simp at hq <;> subst hq <;> rfl
  | art339 e x =>
    right; refine ⟨by simp, Or.inl ?_⟩
    simp only [CrimeEleitoral.pena, fraudeEmEleicao] at hq
    split at hq <;> simp at hq; subst hq; rfl
  | art340 e m r =>
    right; refine ⟨by simp, Or.inr ?_⟩
    simp only [CrimeEleitoral.pena, coaccaoDeEleitor] at hq
    split at hq <;> simp at hq; exact hq.symm
  | art341 e x =>
    right; refine ⟨by simp, Or.inl ?_⟩
    simp only [CrimeEleitoral.pena, fraudeECorrupcaoDeEleitor] at hq
    split at hq <;> simp at hq <;> first | (obtain ⟨_, rfl⟩ := hq; rfl) | (subst hq; rfl)
  | art342 e s v k =>
    left; refine ⟨⟨e, s, v, k, rfl⟩, ?_⟩
    simp only [CrimeEleitoral.pena, violacaoDoSegredo] at hq
    split at hq <;> simp at hq; exact hq.symm

/-- In the electoral section, the attempt is always punishable (with or without the aggravation of art. 343) except for
breach of ballot secrecy, art. 342, whose attempt never is: the only article with neither the express clause nor a
maximum above 3 years. -/
theorem tentativa_eleitoral (rc : Bool) (c : CrimeEleitoral) (a : Agente343) (p : Pena)
    (h : penaEleitoral rc c a = some p) :
    p.tentativa = none ↔ ∃ e s v k, c = .art342 e s v k := by
  simp only [penaEleitoral, Option.map_eq_some_iff] at h
  obtain ⟨q, hq, rfl⟩ := h
  rcases tentativa_sem_agravacao rc c q hq with ⟨h1, rfl⟩ | ⟨h1, h2⟩
  · refine ⟨fun _ => h1, fun _ => ?_⟩
    split <;> decide
  · refine ⟨fun ht => ?_, fun h => absurd h h1⟩
    exfalso
    rcases h2 with h2 | rfl
    · split at ht <;> simp [Pena.tentativa, h2] at ht
    · split at ht <;> revert ht <;> decide

/-! ## Arts. 344 and 346: common provisions -/

/-- Arts. 309 to 315 are revoked in the DRE text (vigor 2004-09-14), but art. 344 still spans them. -/
def revogado (artigo : Nat) : Bool := decide (309 ≤ artigo ∧ artigo ≤ 315)

/-- Source: DL 48/1995 [corpo] art. 344 (vigor 1998-09-07). Preparatory acts, unpunished as a rule, have up to 3 years for the crimes of articles 308 to 317 and 325 to 327.
A revoked article defines no crime to prepare. -/
def actosPreparatorios (artigoDoCrimePreparado : Nat) : Option Pena :=
  let n := artigoDoCrimePreparado
  if ((308 ≤ n ∧ n ≤ 317) ∨ (325 ≤ n ∧ n ≤ 327)) ∧ revogado n = false then some { f := upTo (yr 3) } else none

/-- Of the 13 articles in the two ranges of art. 344, only six still define a crime. -/
theorem art344_alcance_actual (n : Nat) :
    (actosPreparatorios n).isSome = true ↔ n = 308 ∨ n = 316 ∨ n = 317 ∨ n = 325 ∨ n = 326 ∨ n = 327 := by
  simp only [actosPreparatorios, revogado, decide_eq_false_iff_not]
  split <;> simp <;> omega

/-- Elective offices that an incapacity to vote or to be elected may reach. -/
inductive CargoEletivo
  | presidenteDaRepublica | deputadoAssembleiaRepublica | deputadoAssembleiaLegislativaRegional
  | membroDeAutarquiaLocal | deputadoParlamentoEuropeu
  deriving DecidableEq, Repr

/-- The offices named in art. 346: "Presidente da República, membro de assembleia legislativa ou de autarquia local".
`parlamentoEuropeuEAssembleiaLegislativa` is the wider reading that takes the European Parliament for an "assembleia
legislativa". -/
def cargoDoArt346 (parlamentoEuropeuEAssembleiaLegislativa : Bool) : CargoEletivo → Bool
  | .presidenteDaRepublica | .deputadoAssembleiaRepublica | .deputadoAssembleiaLegislativaRegional
  | .membroDeAutarquiaLocal => true
  | .deputadoParlamentoEuropeu => parlamentoEuropeuEAssembleiaLegislativa

/-- What the convict may be barred from. -/
inductive Incapacidade
  | eleger (c : CargoEletivo)
  | serEleito (c : CargoEletivo)
  | serJurado
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 346 (vigor 1900-01-01). Whether the court may impose an incapacity for `periodo` (ticks, see `yr`): 2 to 10 years, for a crime of Título V, Capítulo I (articles 308 to 344).
"Pode": the court decides in view of the gravity of the fact and what it shows of the agent's civic fitness. -/
def incapacidadeAdmissivel (peEAssembleiaLegislativa : Bool) (artigoDaCondenacao : Nat)
    (gravidadeEIdoneidadeCivicaJustificam : Bool) (i : Incapacidade) (periodo : Nat) : Bool :=
  decide (308 ≤ artigoDaCondenacao ∧ artigoDaCondenacao ≤ 344) && gravidadeEIdoneidadeCivicaJustificam &&
  decide (yr 2 ≤ periodo ∧ periodo ≤ yr 10) &&
  match i with
  | .eleger c | .serEleito c => cargoDoArt346 peEAssembleiaLegislativa c
  | .serJurado => true

/-- Comparison value, not a formalization of the article: the offices of art. 246 (vigor 2007-09-15), which lists "o
Presidente da República, os deputados à Assembleia da República, os deputados ao Parlamento Europeu, os deputados às
Assembleias Legislativas das Regiões Autónomas e os titulares dos órgãos das autarquias locais". -/
def cargoDoArt246 : CargoEletivo → Bool
  | .presidenteDaRepublica | .deputadoAssembleiaRepublica | .deputadoParlamentoEuropeu
  | .deputadoAssembleiaLegislativaRegional | .membroDeAutarquiaLocal => true

/-- **Finding.** On the literal reading of art. 346, a person convicted under art. 338 for disturbing a European
Parliament election can be barred, for any lawful period, from every elective office of art. 246 except that of member of
the European Parliament, both as voter and as candidate. Arts. 246 and 338 n.º 1 name the European Parliament; art. 346
does not. Depends on not reading "assembleia legislativa" as including the European Parliament. -/
theorem art346_omite_so_parlamento_europeu (periodo : Nat) (h : yr 2 ≤ periodo ∧ periodo ≤ yr 10) (c : CargoEletivo) :
    (perturbacaoDeAssembleia (.impedir .violencia .parlamentoEuropeu)).isSome = true ∧ cargoDoArt246 c = true ∧
    (incapacidadeAdmissivel false 338 true (.eleger c) periodo = false ↔ c = .deputadoParlamentoEuropeu) ∧
    (incapacidadeAdmissivel false 338 true (.serEleito c) periodo = false ↔ c = .deputadoParlamentoEuropeu) := by
  refine ⟨by decide, by cases c <;> rfl, ?_, ?_⟩ <;>
    cases c <;> simp [incapacidadeAdmissivel, cargoDoArt346, h]

/-! ## Arts. 347 and 348-A -/

inductive Vitima347
  | funcionario
  | membroDasForcasArmadasMilitarizadasOuDeSeguranca
  | agenteDasForcasOuServicosDeSeguranca
  | guardaPrisional
  | bombeiroOuAgenteDeProtecaoCivil
  | outra
  deriving DecidableEq, Repr

inductive Fim347
  /-- to oppose an act relating to the exercise of the functions -/
  | oporSeAActoDasFuncoes
  /-- to force an act relating to the exercise of the functions -/
  | constrangerAActoDasFuncoes (contrarioAosDeveres : Bool)
  | outro
  deriving DecidableEq, Repr

def Fim347.punivel : Fim347 → Bool
  | .oporSeAActoDasFuncoes => true
  | .constrangerAActoDasFuncoes c => c
  | .outro => false

inductive Meio347
  /-- n.º 1: violence, "incluindo ameaça grave ou ofensa à integridade física" -/
  | violencia
  /-- n.º 2: directing at the victim a vehicle (with or without motor) driven on a public or equivalent road -/
  | dirigirVeiculo (emViaPublicaOuEquiparada desobedeceAoSinalDeParagem : Bool)
  /-- n.º 2: directing at the victim a vessel piloted in inland river or sea waters -/
  | dirigirEmbarcacao (emAguasInteriores desobedeceAoSinalDeParagem : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 347 n.º 1 e 2 (vigor 2025-04-18). Resisting or coercing an official: 1 to 8 years; only the vehicle or vessel form of n.º 2 is subsidiary. -/
def resistenciaECoaccao (v : Vitima347) (m : Meio347) (fim : Fim347) : Option Pena :=
  if v != .outra && fim.punivel then
    match m with
    | .violencia => some { f := rng (yr 1) (yr 8) }
    | .dirigirVeiculo via paragem | .dirigirEmbarcacao via paragem =>
        if via && paragem then some { f := rng (yr 1) (yr 8), subsidiaria := true } else none
    | .outro => none
  else none

/-- Violence to force an official to act against his duties is punished more heavily, in both limits, than violence to
constrain a member of any organ of art. 333, organs of sovereignty included: from 1 month and up to 5 years at most,
against 1 to 8 years. -/
theorem funcionario_mais_protegido_que_membro_de_orgao (v : Vitima347) (hv : v ≠ .outra) (o : Orgao) :
    ∃ p q, resistenciaECoaccao v .violencia (.constrangerAActoDasFuncoes true) = some p ∧
      coaccaoContraOrgao true true (.membro o) = some q ∧ q.f.lo < p.f.lo ∧ q.f.hi < p.f.hi := by
  have hp : resistenciaECoaccao v .violencia (.constrangerAActoDasFuncoes true) = some { f := rng (yr 1) (yr 8) } := by
    cases v <;> first | rfl | exact absurd rfl hv
  cases o
  · exact ⟨_, _, hp, rfl, by decide, by decide⟩
  · exact ⟨_, _, hp, rfl, by decide, by decide⟩
  · exact ⟨_, _, hp, rfl, by decide, by decide⟩

inductive Destinatario348A
  | autoridadePublica
  | funcionario (noExercicioDasFuncoes : Bool)
  | outro
  deriving DecidableEq, Repr

/-- The subject of the false statement, one's own or another person's. -/
inductive Objecto348A
  | identidade | estado
  | outraQualidade (aLeiAtribuiEfeitosJuridicos : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 348-A n.º 1 e 2 (vigor 2013-03-23). False statements to an authority: 1 year or fine (subsidiary), 2 years or fine (not subsidiary) if meant for an authentic document.
"a que a lei atribua efeitos jurídicos" is attached to "outra qualidade" only. -/
def falsasDeclaracoes (declaraOuAtestaFalsamente : Bool) (d : Destinatario348A) (o : Objecto348A)
    (destinadasADocumentoAutentico : Bool) : Option Pena :=
  let destinatarioOk : Bool := match d with
    | .autoridadePublica => true
    | .funcionario ex => ex
    | .outro => false
  let objectoOk : Bool := match o with
    | .identidade | .estado => true
    | .outraQualidade ef => ef
    | .outro => false
  if declaraOuAtestaFalsamente && destinatarioOk && objectoOk then
    some (if destinadasADocumentoAutentico then { f := upToM (yr 2) } else { f := upToM (yr 1), subsidiaria := true })
  else none

/-! ## Arts. 349 to 354: prisoners and breach of criminal judgments -/

inductive Facto349
  /-- a) -/
  | libertar (porViolenciaAmeacaOuArtificio : Bool)
  /-- b) -/
  | instigarPromoverOuAuxiliarEvasao
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 349 (vigor 1900-01-01). Freeing a person lawfully deprived of liberty, or instigating, promoting or helping the escape: up to 5 years. -/
def tiradaDePresos (pessoaLegalmentePrivadaDaLiberdade : Bool) (x : Facto349) : Option Pena :=
  let facto : Bool := match x with
    | .libertar m => m
    | .instigarPromoverOuAuxiliarEvasao => true
  if pessoaLegalmentePrivadaDaLiberdade && facto then some { f := upTo (yr 5) } else none

/-- The duty of the official towards the person deprived of liberty. -/
inductive DeverDoFuncionario
  | encarregadoDaGuarda
  /-- not in charge of custody, but bound by the function to watch the person or to prevent the escape -/
  | obrigadoAVigiarOuImpedir
  | nenhum
  deriving DecidableEq, Repr

inductive Facto350
  | libertar | deixarEvadir | facilitarPromoverOuAuxiliarEvasao | outro
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 350 n.º 1 e 2 (vigor 1900-01-01). Official who frees, lets escape or helps the escape: 1 to 8 years if in charge of custody, up to 5 years if only bound to watch. -/
def auxilioDeFuncionario (pessoaLegalmentePrivadaDaLiberdade : Bool) (d : DeverDoFuncionario) (x : Facto350) :
    Option Pena :=
  if pessoaLegalmentePrivadaDaLiberdade && x != .outro then
    match d with
    | .encarregadoDaGuarda => some { f := rng (yr 1) (yr 8) }
    | .obrigadoAVigiarOuImpedir => some { f := upTo (yr 5) }
    | .nenhum => none
  else none

/-- Source: DL 48/1995 [corpo] art. 351 (vigor 1900-01-01). Official in charge of custody who allows the escape by gross negligence: up to 2 years or fine up to 240 days. -/
def negligenciaNaGuarda (pessoaLegalmentePrivadaDaLiberdade : Bool) (d : DeverDoFuncionario)
    (negligenciaGrosseira permiteEvasao : Bool) : Option Pena :=
  if pessoaLegalmentePrivadaDaLiberdade && d == .encarregadoDaGuarda && negligenciaGrosseira && permiteEvasao then
    some { f := upToF (yr 2) 240 }
  else none

/-- Source: DL 48/1995 [corpo] art. 352 n.º 1 (vigor 1900-01-01). Escape by a person lawfully deprived of liberty: up to 2 years. -/
def evasao (legalmentePrivadoDaLiberdade evadiuSe : Bool) : Option Pena :=
  if legalmentePrivadoDaLiberdade && evadiuSe then some { f := upTo (yr 2) } else none

/-- Source: DL 48/1995 [corpo] art. 352 n.º 2 (vigor 1900-01-01). Whether the court may specially attenuate the penalty: spontaneous surrender to the authorities up to the declaration of contumácia, if there was one. -/
def atenuacaoPorEntrega (entregaEspontanea contumacia : Option Date) : Bool :=
  match entregaEspontanea, contumacia with
  | none, _ => false
  | some _, none => true
  | some e, some c => decide (e ≤ c)

/-- The frame for the escapee; `tribunalAtenua` is the court's choice ("pode ser especialmente atenuada"). -/
def molduraDaEvasao (legalmentePrivadoDaLiberdade evadiuSe : Bool) (entregaEspontanea contumacia : Option Date)
    (tribunalAtenua : Bool) : Option Frame :=
  (evasao legalmentePrivadoDaLiberdade evadiuSe).map fun p =>
    if atenuacaoPorEntrega entregaEspontanea contumacia && tribunalAtenua then Law.Penal.Especial.att p.f else p.f

/-- What the criminal judgment imposed the obligation, prohibition or interdiction as. -/
inductive Titulo353
  | penaEmProcessoSumarissimo
  | penaAcessoria
  | medidaDeSeguranca (privativaDaLiberdade : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 353 (vigor 2007-09-15). Breach of obligations, prohibitions or interdictions set by a criminal judgment: up to 2 years or fine up to 240 days. -/
def violacaoDeImposicoes (determinadaPorSentencaCriminal viola : Bool) (t : Titulo353) : Option Pena :=
  let tituloOk : Bool := match t with
    | .penaEmProcessoSumarissimo | .penaAcessoria => true
    | .medidaDeSeguranca priv => !priv
    | .outro => false
  if determinadaPorSentencaCriminal && viola && tituloOk then some { f := upToF (yr 2) 240 } else none

inductive Facto354
  /-- a) attacking the official lawfully in charge of their custody, treatment or supervision -/
  | atacarFuncionario
  /-- a) constraining that official to do or not to do an act -/
  | constrangerFuncionario (porViolenciaOuAmeacaDeViolencia : Bool)
  /-- b) promoting their own escape or that of a third person -/
  | promoverEvasaoPropriaOuDeTerceiro
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 354 (vigor 1900-01-01). Mutiny of prisoners, detainees or inmates who join forces: 1 to 8 years. -/
def motimDePresos (presoDetidoOuInternado amotinamSe concertandoAsSuasForcas : Bool) (x : Facto354) : Option Pena :=
  let facto : Bool := match x with
    | .atacarFuncionario | .promoverEvasaoPropriaOuDeTerceiro => true
    | .constrangerFuncionario v => v
    | .outro => false
  if presoDetidoOuInternado && amotinamSe && concertandoAsSuasForcas && facto then
    some { f := rng (yr 1) (yr 8) }
  else none

/-- A failed escape is not punishable for the prisoner who acts alone (art. 352: 2 years, no express clause), but it is
for whoever helps (art. 349) and for prisoners who mutiny to escape (art. 354). -/
theorem tentativa_de_evasao :
    ((evasao true true).bind Pena.tentativa) = none ∧
    ((tiradaDePresos true .instigarPromoverOuAuxiliarEvasao).bind Pena.tentativa).isSome = true ∧
    ((motimDePresos true true true .promoverEvasaoPropriaOuDeTerceiro).bind Pena.tentativa).isSome = true := by
  decide

end Law.Acts.DL_48_1995.P007
