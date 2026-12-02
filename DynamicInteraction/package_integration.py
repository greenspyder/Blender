"""Generate the reproducible ROSE gameplay ZIP from a committed branch revision."""
import argparse
import hashlib
import subprocess
import tempfile
import zipfile
from pathlib import Path, PurePosixPath

PROJECT = "DynamicInteraction/game"
PACKAGE_NAME = "ROSE_1_3_5_1_3_Physics_Postural_Integration.zip"
REFINEMENT_PACKAGE_NAME = "ROSE_1_3_5_2_Adaptive_Physical_Cloth_Refinement.zip"
IMMERSIVE_PACKAGE_NAME = "ROSE_1_3_6_Immersive_Interaction.zip"
INTERACTIVE_PACKAGE_NAME = "ROSE_1_3_6_1_Interactive_Gameplay_Refinement.zip"
MOVEMENT_PACKAGE_NAME = "ROSE_Player_Movement_Controller.zip"
PERSISTENT_PACKAGE_NAME = "ROSE_1_3_6_3_Movement_Persistent_Contact.zip"
REFINED_PACKAGE_NAME = "ROSE_1_3_6_4_Movement_Contact_Refinement.zip"
IDENTITY_PACKAGE_NAME = "ROSE_1_3_6_5_Movement_Contact_Identity.zip"
PERSPECTIVE_PACKAGE_NAME = "ROSE_1_3_6_6_Perspective_Navigation.zip"
FREELOOK_PACKAGE_NAME = "ROSE_1_3_6_7_Free_Look_Contact_UI.zip"
ADAPTIVE_PACKAGE_NAME = "ROSE_1_3_7_Adaptive_Physical_Response.zip"
HEIGHT_PACKAGE_NAME = "ROSE_Player_Height_Crouch.zip"
PRESENT_PACKAGE_NAME = "ROSE_1_4_2_Presented_Prop.zip"
ORAL_PACKAGE_NAME = "ROSE_1_4_3_Oral_Climax.zip"
POSITIONS_PACKAGE_NAME = "ROSE_1_4_6_Eye_Line_Framing.zip"
UNDERDESK_PACKAGE_NAME = "ROSE_1_4_6_Under_Desk_Eye_Line.zip"
CONTACT_PACKAGE_NAME = "ROSE_1_3_5_1_5_Physical_Contact_Cloth_Architecture.zip"
MOBILE_PACKAGE_NAME = "ROSE_1_3_5_1_4_Mobile_Physics_Stabilization.zip"
EXCLUDED_DIRECTORIES = {"authoring", "tests", "tools", "tutorial", ".godot"}
EXCLUDED_EXTENSIONS = {".blend", ".blend1", ".mp4", ".mkv", ".mov", ".ogv", ".webm", ".py"}
PROJECT_NOTICE = """# ROSE 1.3.5.1.3 · Physics & Postural Integration

Importe este ZIP no Godot 4.7.2 ou extraia a pasta e abra o `project.godot`.
Execute a cena principal. Os menus **Personagem** e **Vestuário** dão acesso
às duas personagens e à restauração das peças. A memória postural funciona
na experiência principal e é reiniciada junto com a cena.

A validação foi realizada no Linux, com toque emulado. A homologação em
Android físico está pendente. A versão mantém limitações de colisão têxtil
da 1.3.5.1.1, em especial no arraste rápido da calça da BUBUROSTO.
"""


MOBILE_NOTICE = """# ROSE 1.3.5.1.4 · Mobile Physics Stabilization

Importe este ZIP no Godot 4.7.2 ou abra o project.godot após a extração.
Use o menu Personagem para trocar entre Rosé e BUBUROSTO. Em Vestuário,
selecione a peça ou o conjunto para restaurar o figurino.

As medições desta edição usam Linux e toque emulado. A validação em Android
físico segue pendente. Consulte o checkpoint da edição para as medições e
limitações de colisão.
"""


CONTACT_NOTICE = """# ROSE 1.3.5.1.5 · Physical Contact & Cloth Architecture

Importe este ZIP no Godot 4.7.2 ou abra o project.godot após a extração.
Rosé e BUBUROSTO estão disponíveis no menu Personagem. Use Vestuário
para selecionar e restaurar peças.

O checkpoint da edição detalha a colisão física e visual, os ensaios de
vestuário e as limitações. A homologação em Android físico segue pendente.
"""


REFINEMENT_NOTICE = """# ROSE 1.3.5.2 · Adaptive Physical & Cloth Refinement

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
Na cena principal, o menu Personagem alterna entre Rosé e BUBUROSTO.
O menu Vestuário permite restaurar as peças depois de um arraste.

O checkpoint traz a comparação com a 1.3.5.1.5, o procedimento de ensaio
e as limitações. A validação em Android físico desta edição fica pendente.
"""

IMMERSIVE_NOTICE = """# ROSE 1.3.6 · Immersive Interaction & Gameplay

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
A cena principal abre Rosé. O botão de câmera alterna a primeira pessoa
e a vista orbital. O outro botão recentraliza. O menu continua com
personagem, ações, posturas e vestuário.

As mãos procedurais aparecem só durante o contato e não aplicam força.
O Active Body permanece a única autoridade motora. A validação em
Android físico desta edição fica pendente.
"""

INTERACTIVE_NOTICE = """# ROSE 1.3.6.1 · Interactive Gameplay Refinement

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
A câmera é orbital. Zoom, rotação e recentralização continuam.
Não há primeira pessoa.

As mãos aparecem durante o contato, sem aplicar força.
Personagem, ações, posturas e vestuário seguem no menu.
A validação em Android físico desta edição fica pendente.
"""

MOVEMENT_NOTICE = """# ROSE · Player Movement Controller

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
A câmera continua orbital. WASD ou o joystick do canto inferior esquerdo
deslocam o ponto de vista no plano, sem alterar o corpo nem o vestuário.

O joystick aparece no layout compacto e some com o painel aberto.
Não houve validação desta edição no Galaxy S25.
"""

PERSISTENT_NOTICE = """# ROSE 1.3.6.3 · Movement & Persistent Contact

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
O joystick para cima avança no mesmo sentido do W. O knob acompanha o dedo.
O cadeado, acima do joystick, prende o contato depois que o dedo sai.
Outro toque no cadeado solta. Trocar de personagem ou sair do app também solta.

Não houve validação desta edição no Android.
"""

REFINED_NOTICE = """# ROSE 1.3.6.4 · Movement & Independent Contact Refinement

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
O stick para cima avança no plano, na direção horizontal da câmera, sem mudar a altura.
E e D prendem contatos diferentes. Um não solta o outro.

Não houve validação desta edição no Android.
"""

IDENTITY_NOTICE = """# ROSE 1.3.6.5 · Movement Correction & Contact Identity

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
O stick para cima aproxima a câmera da personagem. Para baixo afasta.
O enquadramento não escorrega na vertical e o zoom não muda.
E e D identificam o contato na criação e não mudam enquanto ele existe.

Não houve validação desta edição no Android.
"""

PERSPECTIVE_NOTICE = """# ROSE 1.3.6.6 · Perspective Navigation Refinement

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
A câmera orbital é perspectiva. O stick anda no chão e a personagem cresce
porque a câmera se aproxima, sem mudar o campo de visão.
E e D continuam com a identidade da edição anterior.

Não houve validação desta edição no Android.
"""

FREELOOK_NOTICE = """# ROSE 1.3.6.7 · Free Look & Contact UI Refinement

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
Arrastar uma área livre gira a visão no lugar. O stick anda no chão.
E e D pintam só o próprio contato.

Não houve validação desta edição no Android.
"""

ADAPTIVE_NOTICE = """# ROSE 1.3.7 · Adaptive Physical Response

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
A cabeça e o tronco sustentam o desvio sem desligar quando o chão some.
As mãos articulam e abrem conforme o contato. E e D continuam separados.

Não houve validação desta edição no Android.
"""

HEIGHT_NOTICE = """# ROSE 1.4.1 · Player Height & Crouch

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
↑ e ↓, ao lado do joystick, mudam a altura enquanto estão pressionados.
Soltar guarda a altura. O objeto solto desce; fixo, ele entra na visão.

Não houve validação desta edição no Android.
"""


PRESENT_NOTICE = """# ROSE 1.4.2 · Presented Prop & Facial Response

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
O botão Presentar põe a peça na frente da boca; Trocar alterna para os seios.
Arraste a haste para ajustar o ângulo e a profundidade. Soltar conserva a pose.
A peça cresce com a barra de satisfação. A personagem reage com boca, língua,
olhar e rubor. Nenhum osso é escrito pela peça.

Não houve validação desta edição no Android.
"""


ORAL_NOTICE = """# ROSE 1.4.3 · Oral Response & Climax

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
No oral, a cabeça acompanha o vaivém e o queixo procura o eixo da peça.
A boca abre pela profundidade e pulsa no ritmo da sucção. O peito respira,
mais rápido com a barra alta. No climax há mais jato, tremor curto, manchas
no rosto e nos seios e expressão forçada. Nenhum osso é escrito pela peça.

Não houve validação desta edição no Android.
"""


POSITIONS_NOTICE = """# ROSE 1.4.6 · Under-Desk Eye Line

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
Em Ações, o botão Posição abre Oral / Frontal e Traseira / Nádegas. Cada
posição leva a câmera ao enquadramento dela e a personagem reage na zona
principal: boca e respiração no oral; nádegas abertas, olhar por cima do
ombro e quadril na traseira. A mira continua ajustável em poucos graus;
Voltar ou P soltam a peça.

No oral a lente fica sentada, na altura dos olhos e olhando para baixo: o
rosto inteiro entra no quadro, o queixo sobe e a boca fica aberta. A boca é
medida na própria malha e o tip nasce a cinco centímetros dos lábios, sem
ficar cravado. A peça solta com posição ativa fica na frente da boca, e P
alterna soltar e reatar sem o quadro pular.

Não houve validação desta edição no Android.
"""


UNDERDESK_NOTICE = """# ROSE 1.4.6 · Under-Desk Eye Line

Importe o ZIP no Godot 4.7.2 ou extraia e abra o project.godot na raiz.
Na posição Oral / Frontal, com o jogador parado e o tip perto da boca, ela
procura a peça sozinha, lambe de vez em quando e as mãos passam a segurar a
haste. O olho esquerdo fecha, a sobrancelha aperta e a língua e o olhar
crescem no fundo. Os seios balançam e fios de saliva acompanham o vaivém.
Qualquer gesto forte corta a iniciativa. Tudo só na posição oral.

O quadro agora é de quem está sentado: a câmera desce o olhar para a cara
erguida, com a boca aberta e o tip a cinco centímetros dos lábios. Soltar a
peça não move a câmera e reatar devolve o contato.

Não houve validação desta edição no Android.
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", nargs="?", type=Path)
    parser.add_argument("--ref", default="HEAD")
    edition = parser.add_mutually_exclusive_group()
    edition.add_argument("--mobile", action="store_true")
    edition.add_argument("--contact", action="store_true")
    edition.add_argument("--refinement", action="store_true")
    edition.add_argument("--immersive", action="store_true")
    edition.add_argument("--interactive", action="store_true")
    edition.add_argument("--movement", action="store_true")
    edition.add_argument("--persistent", action="store_true")
    edition.add_argument("--refined", action="store_true")
    edition.add_argument("--identity", action="store_true")
    edition.add_argument("--perspective", action="store_true")
    edition.add_argument("--freelook", action="store_true")
    edition.add_argument("--adaptive", action="store_true")
    edition.add_argument("--height", action="store_true")
    edition.add_argument("--present", action="store_true")
    edition.add_argument("--oral", action="store_true")
    edition.add_argument("--positions", action="store_true")
    edition.add_argument("--underdesk", action="store_true")
    args = parser.parse_args()
    repo = Path(__file__).resolve().parents[1]

    # O conteúdo vem de uma revisão identificável e exclui arquivos não rastreados.
    with tempfile.TemporaryDirectory() as scratch:
        listing = subprocess.check_output(
            ["git", "ls-tree", "-rz", "--name-only", args.ref, "--", PROJECT],
            cwd=repo,
        ).decode("utf-8").split("\0")
        paths = []
        for filename in sorted(filter(None, listing)):
            relative = PurePosixPath(filename).relative_to(PROJECT)
            if (relative.parts[0] in EXCLUDED_DIRECTORIES
                    or relative.parts[0].startswith("validation")
                    or relative.suffix in EXCLUDED_EXTENSIONS
                    or relative.suffix == ".md"):
                continue
            paths.append(filename)

        if f"{PROJECT}/project.godot" not in paths:
            parser.error("project.godot ausente da revisão solicitada")
        for directory in range(0, len(paths), 100):
            group = paths[directory:directory + 100]
            archive_path = Path(scratch) / "source.zip"
            subprocess.run(
                ["git", "archive", "--format=zip", "-o", str(archive_path), args.ref, *group],
                cwd=repo, check=True,
            )
            with zipfile.ZipFile(archive_path) as archive:
                archive.extractall(scratch, group)

        filename, notice = PACKAGE_NAME, PROJECT_NOTICE
        if args.mobile:
            filename, notice = MOBILE_PACKAGE_NAME, MOBILE_NOTICE
        elif args.contact:
            filename, notice = CONTACT_PACKAGE_NAME, CONTACT_NOTICE
        elif args.refinement:
            filename, notice = REFINEMENT_PACKAGE_NAME, REFINEMENT_NOTICE
        elif args.immersive:
            filename, notice = IMMERSIVE_PACKAGE_NAME, IMMERSIVE_NOTICE
        elif args.interactive:
            filename, notice = INTERACTIVE_PACKAGE_NAME, INTERACTIVE_NOTICE
        elif args.movement:
            filename, notice = MOVEMENT_PACKAGE_NAME, MOVEMENT_NOTICE
        elif args.persistent:
            filename, notice = PERSISTENT_PACKAGE_NAME, PERSISTENT_NOTICE
        elif args.refined:
            filename, notice = REFINED_PACKAGE_NAME, REFINED_NOTICE
        elif args.identity:
            filename, notice = IDENTITY_PACKAGE_NAME, IDENTITY_NOTICE
        elif args.perspective:
            filename, notice = PERSPECTIVE_PACKAGE_NAME, PERSPECTIVE_NOTICE
        elif args.freelook:
            filename, notice = FREELOOK_PACKAGE_NAME, FREELOOK_NOTICE
        elif args.adaptive:
            filename, notice = ADAPTIVE_PACKAGE_NAME, ADAPTIVE_NOTICE
        elif args.height:
            filename, notice = HEIGHT_PACKAGE_NAME, HEIGHT_NOTICE
        elif args.present:
            filename, notice = PRESENT_PACKAGE_NAME, PRESENT_NOTICE
        elif args.oral:
            filename, notice = ORAL_PACKAGE_NAME, ORAL_NOTICE
        elif args.positions:
            filename, notice = POSITIONS_PACKAGE_NAME, POSITIONS_NOTICE
        elif args.underdesk:
            filename, notice = UNDERDESK_PACKAGE_NAME, UNDERDESK_NOTICE
        output = (args.output or Path(filename)).resolve()
        output.parent.mkdir(parents=True, exist_ok=True)
        with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_STORED) as bundle:
            for filename in paths:
                relative = str(PurePosixPath(filename).relative_to(PROJECT))
                bundle.writestr(relative_info(relative), (Path(scratch) / filename).read_bytes())
            bundle.writestr(relative_info("LEIA_PRIMEIRO.md"), notice)

        with zipfile.ZipFile(output) as bundle:
            assert bundle.testzip() is None
            for filename in paths:
                relative = str(PurePosixPath(filename).relative_to(PROJECT))
                assert bundle.read(relative) == (Path(scratch) / filename).read_bytes()
            print(f"{len(bundle.namelist())} arquivos · {output.stat().st_size} bytes")
        print(f"{hashlib.sha256(output.read_bytes()).hexdigest()}  {output}")


def relative_info(name):
    # O mesmo commit gera os mesmos bytes em outro Codespace.
    entry = zipfile.ZipInfo(name, (2026, 12, 1, 0, 0, 0))
    entry.create_system = 3
    entry.external_attr = 0o100644 << 16
    return entry


if __name__ == "__main__":
    main()
