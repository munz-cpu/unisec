# UniSec

UniSec은 Unity 프로젝트의 C# 식별자를 난독화하고 비밀번호로 원래 철자를 복원하는 Windows CLI입니다. 프로젝트 루트나 하위 폴더에서 실행하거나 `--path`로 다른 프로젝트를 지정할 수 있습니다.

## 설치

Windows x64 배포본을 풀고 PowerShell에서 `.\install.ps1`을 실행합니다. 스크립트는 `%LOCALAPPDATA%\UniSec`에 실행 파일을 복사하고 사용자 PATH에 등록합니다. CMD나 PowerShell을 새로 열고 `unisec version`으로 확인합니다. 제거할 때는 `.\uninstall.ps1`을 실행합니다.

소스에서 빌드하려면 .NET 10 SDK가 필요합니다. 아래 명령은 .NET 런타임이 포함된 Windows x64 단일 실행 파일을 생성합니다.

```powershell
dotnet publish .\src\UniSec\UniSec.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:EnableCompressionInSingleFile=true -p:DebugType=None -o .\dist\win-x64
.\scripts\install.ps1
```

## 업데이트

`unisec update --dry-run`으로 새 버전이 있는지 확인하고, `unisec update`로 현재 실행한 Windows x64 실행 파일을 갱신합니다. 이 명령은 [munz-cpu/unisec_dev의 공개 GitHub 릴리스](https://github.com/munz-cpu/unisec_dev/releases)를 사용합니다. 업데이트가 포함된 버전을 처음 설치할 때는 배포 ZIP에서 설치 스크립트를 한 번 실행합니다.

GitHub 릴리스에는 `v1.1.0`처럼 `vMAJOR.MINOR.PATCH` 형식의 정식 태그를 지정하고, 대응하는 이름의 ZIP(예를 들어 `UniSec-1.1.0-win-x64.zip`)을 Assets에 첨부합니다. ZIP 최상단의 `unisec.exe` 버전은 태그와 일치해야 합니다. UniSec은 GitHub가 제공하는 SHA-256을 검증한 다음 실행 파일을 교체하고, 직전 실행 파일을 `unisec.exe.previous`로 보관합니다.

공개 정식 릴리스가 없으면 `unisec update`는 같은 저장소의 공개 `main`을 확인합니다. `src/UniSec/UniSec.csproj`의 `<Version>`이 설치된 버전보다 높을 때만 해당 커밋의 소스를 임시 폴더에 내려받아 Windows 실행 파일을 빌드합니다. 이 경로에는 .NET 10 SDK와 NuGet 접근이 필요합니다. 빌드에 성공하고 실행 파일 버전이 일치하면 교체합니다. `--dry-run`에서는 버전만 비교합니다. [GitHub 저장소 아카이브 문서](https://docs.github.com/en/rest/repos/contents) · [.NET 단일 실행 파일 배포 문서](https://learn.microsoft.com/en-us/dotnet/core/deploying/single-file)

## 사용

`unisec language korean`으로 오류 메시지와 `unisec help`의 언어를 한국어로 바꾸고, `unisec language english`로 영어로 바꿀 수 있습니다. 기본값은 영어입니다. `unisec language`로 현재 설정을 확인할 수 있으며, 설정은 사용자별로 저장되어 모든 프로젝트에 적용됩니다. `MANUAL.txt`에서는 한국어와 영어 설명을 모두 볼 수 있습니다.

1. Unity Editor에서 대상 플랫폼의 스크립트 컴파일이 완료됐는지 확인합니다. 코드와 설정을 변경하기 전에 Unity Editor와 외부 편집기를 닫습니다.
2. 프로젝트 루트나 하위 폴더에서 `unisec init`을 실행합니다. 3자 이상의 비밀번호와 선택 사항인 힌트를 입력하고, 한 번 표시되는 복구 키를 별도로 보관합니다.
3. `unisec backup`으로 ZIP 백업을 만들고 안전한 별도 위치에 복사합니다.
4. `unisec preview`에서 대상 파일과 제외 사유를 확인한 뒤 `unisec encode`를 실행합니다.
5. `unisec verify`로 컴파일 입력과 변환된 식별자를 검사합니다. 필요한 Unity 플랫폼에서 스크립트 컴파일 및 동작을 검증합니다. 원래 이름이 필요하면 `unisec decode`를 실행합니다.

```powershell
unisec preview --path "C:\Unity Projects\My Game"
unisec decode --path "C:\Unity Projects\My Game" --dry-run
unisec restore --from ".unisec\backups\saved.zip" --dry-run
```

| 명령 | 동작 |
| --- | --- |
| `init` | 프로젝트 키와 비밀번호를 설정하고 복구 키를 한 번 표시합니다. |
| `encode` | 변경 전 자동 백업을 만들고 대상 식별자를 난독화합니다. |
| `decode` | 변경 전 자동 백업을 만들고 식별자를 원래 철자로 복원합니다. |
| `hint` | 비밀번호 입력 없이 힌트를 확인합니다. |
| `recover` | 복구 키로 비밀번호를 재설정합니다. |
| `passwd` | 기존 비밀번호로 인증하고 비밀번호를 변경합니다. |
| `preview` | `encode --dry-run`과 같은 분석을 실행합니다. |
| `status` | 설정과 예약 접두사 사용 현황을 보여 줍니다. |
| `verify` | 현재 코드와 복원 계획을 Roslyn으로 검사하고 난독화된 이름을 인증합니다. |
| `backup` | C# 소스와 프로젝트 설정을 `.unisec/backups` 아래 ZIP 파일에 저장합니다. |
| `restore --from <zip>` | 직전 상태를 별도로 백업하고 지정한 ZIP의 소스와 설정을 복원합니다. |
| `update` | 공개 GitHub 릴리스에서 새 Windows x64 실행 파일을 받아 설치합니다. |
| `help`, `version` | 도움말과 버전을 출력합니다. |

`--dry-run`을 지정하면 프로젝트 파일과 백업 ZIP을 생성하거나 수정하지 않습니다. 비밀번호와 복구 키는 실제 터미널에서만 입력할 수 있습니다. 소스 변경 시 Git 작업 트리에 미커밋 변경이 있으면 경고합니다.

## 배포 빌드용 난독화

Unity Editor에서 프로젝트의 스크립트 컴파일을 완료한 뒤 Editor를 닫고, 프로젝트 루트 바깥의 새 폴더를 지정합니다.

```powershell
unisec prepare-release --out "..\MyGame-Release" --dry-run
unisec prepare-release --out "..\MyGame-Release"
```

`--member`를 생략하면 참조를 확인할 수 있는 비공개 메서드와 필드를 자동으로 선택합니다. 텍스트 Unity 에셋의 MonoBehaviour·ScriptableObject 직렬화 필드도 조건이 맞으면 빌드용 복사본에서 이름을 바꾸고 값과 프리팹 오버라이드를 검증합니다. Unity Editor에서 복사본을 열어 게임을 빌드하세요. 실행할 Editor를 선택하려면 `--editor <exe>`, 특정 멤버만 선택하려면 `--member Type.Member`를 한 번 이상 지정할 수 있습니다.

Unity 생명주기 메서드, 이름으로 호출되는 UnityEvent·Animation Event 메서드, 검증할 수 없는 동적 참조나 애니메이션 바인딩은 보호합니다. 바이너리 에셋으로 직렬화 참조를 확인할 수 없으면 해당 범위를 건너뜁니다. 마이그레이션 후 값의 일치 여부를 확인할 수 없으면 빌드용 복사본을 확정하기 전에 중단합니다. [Unity 필드 이름 이전 문서](https://docs.unity3d.com/kr/6000.0/ScriptReference/Serialization.FormerlySerializedAsAttribute.html)

## 난독화 범위와 제외 설정

`unisec preview --world`로 소스 전용 확대 모드를 미리 확인하고, Unity Editor를 닫은 뒤 `unisec encode --world`를 실행합니다. 참조를 확인할 수 있는 지역 변수, 매개변수, 비공개 필드와 메서드의 선언 및 사용처를 C# 파일에서 바꿉니다. Unity 콜백, 직렬화 필드, 에셋이나 문자열로 참조된 이름은 보호합니다. 복원에는 `unisec decode`를 사용합니다.

기본 대상은 Roslyn으로 분석 가능한 지역 변수, 지역 함수와 그 매개변수입니다. 필드, 클래스명, Unity 수명주기 함수, Inspector·애니메이션에서 호출될 수 있는 인스턴스 메서드, 외부 API, 인터페이스 구현, 재정의를 보존합니다. `nameof`, 추론되는 익명 객체 및 튜플 멤버 이름, 확인 가능한 문자열 참조, 호출 인수 표현식처럼 이름 변경이 동작에 영향을 줄 수 있는 위치도 제외합니다.

`.unisec.json`의 `targets` 값을 편집해 파일과 심볼을 제외할 수 있습니다.

```json
{
  "includeFiles": ["Assets/*.cs"],
  "excludeFiles": ["Assets/ThirdParty/*", "Assets/Editor/EntryPoint.cs"],
  "excludeSymbols": ["Game.Player", "Callback"],
  "responseDirectory": "Library/Bee/artifacts/1900b0aE.dag",
  "renamePrivateMethods": false,
  "renamePrivateMembers": ["Game.Combat.CalculateScore"]
}
```

`*`는 경로 구분자까지 포함한 임의 문자열, `?`는 임의 문자 하나에 대응합니다. 파일 패턴은 프로젝트 상대 경로와 대소문자 구분 없이 비교합니다. 심볼 패턴은 대소문자를 구분하며 단순 이름이나 Roslyn 표시 이름을 사용합니다. 같은 철자가 제외 영역 또는 분석할 수 없는 위치에 나타나면 해당 이름을 함께 보존합니다. `decode`는 제외 설정을 바꾼 뒤에도 원래 이름을 복원합니다.

`renamePrivateMethods: true`는 일부 비공개 정적 메서드와 매개변수를 대상에 추가합니다. 텍스트 형식 Unity 에셋의 UnityEvent와 Animation Event 콜백 이름도 제외 판정에 사용합니다. 이 옵션을 쓸 때는 리플렉션, 조합된 문자열, 네이티브 플러그인, 바이너리 및 커스텀 직렬화가 참조하는 이름을 `excludeSymbols`에 추가합니다. [UnityEvent 소스](https://github.com/Unity-Technologies/UnityCsReference/blob/master/Runtime/Export/UnityEvent/UnityEvent.cs) · [Animation Event 소스](https://github.com/Unity-Technologies/UnityCsReference/blob/master/Editor/Mono/ImportSettings/AnimationClipInfoProperties.cs)

`renamePrivateMembers`에는 코드에서 직접 참조하는 것으로 확인한 비공개 메서드와 대상 필드를 `네임스페이스.타입.멤버` 형식의 정확한 이름으로 적습니다. 네임스페이스가 없으면 `test.fibo`처럼 적습니다. 이 옵션으로 MonoBehaviour의 비공개 메서드와 그 매개변수도 지정할 수 있습니다. 필드는 비공개 정적 필드 또는 `[System.NonSerialized]`가 지정된 비공개 필드만 대상에 포함됩니다. Unity 콜백, 문자열 참조, 직렬화 필드 및 기존 제외 규칙은 계속 적용됩니다. [Unity 스크립트 직렬화](https://docs.unity3d.com/Manual/script-serialization.html)

## 분석과 검증 범위

- Unity Bee의 `Library/Bee/artifacts/*.dag` 폴더에서 `.rsp`와 동반 `.rsp2`를 읽어 Unity의 어셈블리별 소스, 심볼, 메타데이터 참조를 사용합니다. 전체 소스를 포함하는 프로필이 여러 개면 `targets.responseDirectory`를 지정합니다.
- 분석 범위의 C# 파일이 컴파일 응답에 빠져 있거나, 참조가 없거나, 소스 컴파일 진단에 오류가 있으면 작업을 중단합니다. `encode`, `decode`, `preview`, `verify`는 Unity DLL의 최상위 문에 이미 존재하는 `CS8805`를 경고하고 해당 문을 건너뛴 뒤 나머지 소스를 검사합니다. Unity에서 빌드하려면 그 오류는 별도로 고쳐야 합니다. 현재 플랫폼에서 제외된 스크립트 때문에 작업을 실행할 수 없는 프로젝트도 있습니다. 조건부 컴파일 지시문이 있는 파일은 인코딩 대상에서 제외합니다.
- `encode`와 `decode`의 검증 범위는 선택한 프로필의 Roslyn 소스 진단입니다. 씬, 프리팹, 애니메이션, 메타 파일의 처리는 빌드용 복사본의 직렬화 마이그레이션에서 별도로 수행합니다. 게임 빌드와 플랫폼별 실행 동작을 별도로 검증하세요.
- UTF-8과 BOM이 있는 UTF-16 및 UTF-32를 지원합니다. 들여쓰기, 줄 끝, BOM을 유지하며 인코딩을 적용하기 전에 원본으로 바이트 단위 복원이 가능한지 확인합니다. `_obf_`는 예약 접두사입니다. 식별자를 인증할 수 없거나, 복원하려는 이름이 새로 작성한 이름과 충돌하면 중단합니다.

## 키와 백업으로 복구

- 같은 프로젝트의 동일한 식별자 철자는 프로젝트 마스터 키와 AES-SIV, Base32를 거쳐 같은 이름으로 변환됩니다. 소스 본문은 읽을 수 있으므로 비밀 값은 별도로 관리합니다.
- `.unisec.json`에는 PBKDF2-HMAC-SHA256으로 파생한 비밀번호 키와 HKDF로 파생한 별도의 복구용 키로 각각 AES-GCM 암호화한 마스터 키가 들어 있습니다. 비밀번호와 복구 키 원문, 이름 매핑은 저장하지 않습니다. 힌트는 평문입니다.
- 비밀번호를 잊으면 `unisec recover`에서 복구 키를 입력합니다. 암호를 바꾼 뒤에는 최신 설정을 백업합니다. 오래된 ZIP으로 설정을 복원하면 당시 비밀번호가 다시 필요합니다.
- 설정을 잃었거나 작업이 중단되면 동일한 프로젝트의 신뢰할 수 있는 ZIP을 선택합니다. `unisec restore --from <zip> --dry-run`으로 변경 내역을 확인한 뒤 실제 복원을 실행합니다. 설정 파일과 그 백업을 모두 잃으면 비밀번호와 복구 키가 있어도 기존 이름을 복원할 수 없습니다.
- ZIP은 소스와 설정을 평문으로 담고 SHA-256 체크섬으로 손상을 검사합니다. 복원은 ZIP에 들어 있는 파일만 덮어쓰고 이후 추가된 파일은 유지합니다. Unity 에셋과 메타 파일은 별도로 백업합니다.
- 일반 오류는 자동으로 롤백합니다. 강제 종료 등으로 작업 기록이 남으면 `unisec encode -a` 또는 `unisec decode -a`를 중단된 명령에 맞춰 실행하세요. `--abort`도 사용할 수 있고 `--dry-run`을 추가해 복구 대상만 확인할 수 있습니다. 작업 이후 따로 수정한 대상 파일이 있으면 그 내용을 보호하기 위해 복구를 중단합니다. 같은 백업은 `restore --from`으로 직접 지정할 수 있습니다.

## 프로젝트 구조 및 테스트

| 경로 | 역할 |
| --- | --- |
| `src/UniSec/Program.cs` | CLI, 터미널 입력, 진행 상태 |
| `src/UniSec/Compilation.cs` | Unity 컴파일 응답 로드, Roslyn 검증 |
| `src/UniSec/Obfuscation.cs` | 의미 분석, 제외 판정, 이름 변환 |
| `src/UniSec/Security.cs` | 설정, 마스터 키 보호, 식별자 암호화 |
| `src/UniSec/ProjectFiles.cs` | 프로젝트 탐색, 변경 반영, 롤백, ZIP 백업 |
| `src/UniSec/ReleaseUpdater.cs` | 공개 GitHub 릴리스 조회, 다운로드 검증, 실행 파일 교체 |
| `scripts/` | Windows 설치 및 제거 |
| `tests/UniSec.Tests/` | 자동화 통합 및 회귀 테스트 |

```powershell
dotnet run --project .\tests\UniSec.Tests\UniSec.Tests.csproj
```

임시 Unity 형식 프로젝트와 컴파일 응답으로 왕복 변환, 자격 증명, 제외 정책, 컴파일 오류, 백업과 롤백을 확인합니다.

참고 자료는 [Unity 어셈블리 정의 문서](https://docs.unity3d.com/Manual/assembly-definition-files.html)와 [AES-SIV 라이브러리](https://github.com/dorssel/dotnet-aes-extra)에서 확인할 수 있습니다.
