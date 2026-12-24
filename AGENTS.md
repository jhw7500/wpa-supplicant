# wpa-supplicant 작업 지침

hostap 2.12에 제품 패치를 얹은 저장소. 제품(i.MX93)에는 `wpa_supplicant`와 `wpa_cli` 바이너리만 들어간다. 진행 상태는 저장소 루트의 `HANDOFF*.md`(git 제외)를 읽되 현재 코드에서 다시 확인한다.

## 업스트림과 로컬 패치
- 로밍 등의 동작은 특별한 이유가 없으면 업스트림 그대로 둔다. `defconfig`의 `CONFIG_NO_ROAMING`은 주석으로 꺼 둔 상태(로밍 포함)를 유지한다.
- 로컬 코드 패치: `connect_threshold`(`config.c`, `config.h`, `events.c`, `wpa_supplicant.c`), 설정 읽기에 필요한 `NEED_JSON`·`NEED_BASE64`(`Makefile`, `Android.mk`), `GET_NETWORK` 비밀값 반환(`ctrl_iface.c`), WNM 보완(`wnm_sta.c`), `defconfig`. 시험과 문서도 일부 고쳤다. 새로 더하면 이 목록도 고친다.
- 업스트림을 갱신할 때는 업스트림 커밋과 로컬 패치를 다시 얹는 커밋을 나누고 기준 태그를 적는다.
- `devtool`은 2.10 기반의 옛 브랜치다. 거기서 가져오지 않는다. 특히 `connect_threshold`의 옛 구현과 지금 구현을 섞지 않는다.

## 빌드
- 제품용은 `./make_for_imx93.sh`로 빌드한다. `make_for_imx8.sh`는 빌드만 하고 wlan-package에 복사하지 않는다. 그 패키지는 i.MX93용 파일만 싣는다.
- **`make_for_imx93.sh`는 성공하면 옆 폴더 `../wlan-package`의 `wpa_supplicant.imx93`과 `wpa_cli.imx93`을 확인 없이 덮어쓴다.** 빌드 전에 그 폴더의 상태를 보고, 덮어썼으면 사용자에게 알린다. 대상 폴더가 없으면 아무 말 없이 건너뛴다.
- `defconfig`를 바꾸면 `wpa_supplicant/.config`를 지우고 빌드한다.
- 종료 코드와 만들어진 파일을 함께 확인한다. 버전 문자열은 `v2.12`뿐이라 어느 커밋으로 빌드했는지 알 수 없다.

## 전달
- 깨끗한 `master`에서 빌드해 wlan-package PR로 넣고, 소스 커밋 SHA를 그쪽 `CHANGELOG`에 적는다.
- `wpa_cli get_network`의 출력에는 비밀번호가 그대로 나온다. 이슈, PR, 로그에 붙이지 않는다.

## 시험
- 장비 없이 할 수 있는 시험: `make -C tests/fuzzing/wnm check-regression`
- `tests/hwsim`은 전용 커널 모듈과 권한이 필요하다. 실행하지 않았으면 그렇게 적는다.
- CI는 빌드와 시험을 하지 않는다. 직접 확인한 것만 커밋 본문에 쓴다.
- 보드 시험은 점유를 확인하고 사용자 승인 뒤에 한다.
