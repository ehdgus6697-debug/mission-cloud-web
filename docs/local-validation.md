# 로컬 사전 검증

검증일: 2026-12-24 / 환경: macOS, 공식 소스로 빌드한 Nginx 1.30.9.

`setup.sh`에서 HTML과 Nginx 설정을 추출하여 실제 Nginx로 실행했습니다. 로컬 실행을 위해 사용자 지정(`user nginx`)을 생략하고, 파일·로그·PID 경로를 임시 폴더로 바꿨으며, 리스닝 주소를 `127.0.0.1:50767`로 바꿨습니다. 웹페이지와 `/health` 응답 로직은 그대로 사용했습니다.

| 검사 | 실제 결과 |
| --- | --- |
| `bash -n setup.sh` | 통과 |
| IAM 정책 JSON 구문 검사 | 통과 (AWS IAM 의미·실효 권한 검증은 아님) |
| AWS IAM 확인 | 2026-12-24 사전 검증 당시 정책 편집기 오류 0, 경고 0, 정책 생성·사용자 연결 확인. 이후 실제 실습 계정의 생성·배포·정리 결과는 README와 정리 체크리스트에 별도 기록 |
| `nginx -t` | syntax is ok / test is successful |
| Nginx 시작 전 `/health` | Connection refused |
| `GET /` | HTTP 200, HTML에 Hello Cloud 포함 |
| `GET /health` | HTTP 200, `text/plain; charset=utf-8`, 정확히 `OK\n` |
| 없는 경로 | HTTP 404 |
| access 로그 | 요청 경로 및 실제 상태 코드 기록 확인 |
| 테스트 서버 | 검증 후 quit 전송, 프로세스·포트 종료 확인 |

실제 출력:

```text
nginx: the configuration file /private/tmp/codyssey-nginx-test/runtime/nginx.conf syntax is ok
nginx: configuration file /private/tmp/codyssey-nginx-test/runtime/nginx.conf test is successful
Local port: 50767
Before start: [Errno 61] Connection refused
/: HTTP 200; Content-Type: text/html; charset=utf-8; body check passed
/health: HTTP 200; Content-Type: text/plain; charset=utf-8; body check passed
/not-found: HTTP 404

127.0.0.1 - - [24/Dec/2026:23:20:20 +0900] "GET / HTTP/1.1" 200 895 "-" "Python-urllib/3.15"
127.0.0.1 - - [24/Dec/2026:23:20:20 +0900] "GET /health HTTP/1.1" 200 3 "-" "Python-urllib/3.15"
127.0.0.1 - - [24/Dec/2026:23:20:20 +0900] "GET /not-found HTTP/1.1" 404 153 "-" "Python-urllib/3.15"

Temporary Nginx stopped after test.
```

AWS 계정, VPC/SG, SSH, Amazon Linux의 DNF·systemd·cloud-init 설치, AWS 외부 IP 접속, IAM 실효 권한, 비용 및 리소스 삭제는 이 로컬 검사로 검증하지 않았습니다. **이 기록은 미션의 외부 접속 증빙을 대신하지 않습니다.**

이후 수행한 실제 AWS 검증은 [README](../README.md)와 [외부 접속 로그](verification-external.txt)에서 확인할 수 있습니다.
