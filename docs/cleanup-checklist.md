# 실습 리소스 정리 체크리스트

최종 상태: **EC2·EBS·사용자 지정 SG·Subnet·사용자 지정 Route Table·키페어·IGW 삭제 완료. VPC와 그 기본 자원은 미삭제.**

VPC 삭제의 종속성 검사에서 `ec2:DescribeVpnGateways` 조회가 거부됐습니다. 사용자가 **“추가하지 말고 현재 상태로 마무리”**를 선택하여 추가 권한 변경과 삭제 작업을 중단했습니다. 따라서 과제의 **VPC 정리 완료 요건은 아직 충족하지 못했습니다.**

서울 `ap-northeast-2`, 실습 태그 `Project=hello-cloud`. 기존 기본 VPC `vpc-0b6b80bd4c8712a8b`와 그 자원은 삭제하지 않았습니다.

## 정리 전 증빙

- [x] 실제 URL, 리소스 ID와 외부 검증 시각 기록
- [x] 외부 `200 OK` [스크린샷](screenshots/external-health.jpg)과 [원본 로그](verification-external.txt) 저장
- [x] 실제 한글 인코딩 문제와 복구 결과 저장
- [x] 이번 실습의 삭제 대상 ID와 연결 관계 확인

## 실제 정리 결과

| 완료 | 항목 | 실제 대상 | 확인 근거 |
| --- | --- | --- | --- |
| [x] | EC2 | `i-0c5a3fe07c741e80a` | 목록 `종료됨`, 퍼블릭 IPv4 `–` 확인 |
| [x] | EBS | `vol-032d391d788ba9af3` | 종료 시 삭제 예. 종료 후 서울 볼륨 목록 “현재 이 리전에 볼륨이 없습니다.” 확인 |
| [x] | Elastic IP | 실습에서 미생성 | 서울 목록 “이 리전에서 탄력적 IP 주소를 찾을 수 없음” 확인 |
| [x] | 사용자 지정 SG | `sg-06128b92b4509a4ff` | 콘솔의 해당 ID 삭제 성공 알림 확인 |
| [x] | Route Table 연결 | `rtb-04c442da77c0975bf` → 실습 Subnet | Subnet 삭제 후 명시적 연결 `–` 확인 |
| [x] | Subnet | `subnet-0094e45e98f10164a` | 삭제 후 목록에서 제거. 기존 기본 VPC의 서브넷 4개는 유지 |
| [x] | 사용자 지정 Route Table | `rtb-04c442da77c0975bf` | 삭제 후 목록에 Main RT 2개만 남음 |
| [x] | Internet Gateway | `igw-025864089e173387f` | Detached 확인 후 “인터넷 게이트웨이가 삭제됨” 알림 확인 |
| [ ] | VPC | `vpc-09abc77d7372f4d05` | **미삭제**. `DescribeVpnGateways` 거부 후 사용자 지시로 중단 |
| [ ] | VPC 기본 자원 | Main RT `rtb-0febd5905f986b874`, ACL `acl-0c188b540afa50b29`, SG `sg-057202383f6b0d3e4` | VPC와 함께 남아 있음 |
| [x] | 키페어 | `hello-cloud-key`, `hello-cloud-key2` | “2개의 키 페어 삭제 완료”, “표시할 키 페어 없음” 확인 |
| 해당 없음 | NAT / ELB / RDS | 이번 작업에서 생성하지 않음 | 계정 전체에 해당 자원이 없다는 의미는 아님 |
| 유지 | IAM | `cloud-student` / `HelloCloudLab` / `IAMUserChangePassword` | 사용자 선택으로 유지. 관리자 정책 미부여 |
| 미확인 | Billing | 실제 청구·사용량 | 실습 사용자에게 조회 권한 없음. 선택 절차로 남김 |

증빙: [콘솔 관찰 기록](cleanup-evidence.json), [EC2 종료 화면](screenshots/cleanup-instance.jpg). 완료 관찰 시각은 JSON의 UTC `at` 필드에 기록했습니다. 마지막 중단 상태는 관찰 후 기록한 `recorded_at_utc`로 구분했습니다.

## 남은 작업

추후 권한이 준비되면 실습 VPC `vpc-09abc77d7372f4d05`를 삭제하고, Main RT·기본 ACL·기본 SG도 목록에서 제거됐는지 확인해야 합니다. 다른 VPC의 자원은 정리 대상이 아닙니다. 실제 삭제를 확인하기 전에는 위 미완료 항목을 체크하지 않습니다.

EC2 종료 후 자동 할당 퍼블릭 IPv4도 해제됐으므로 검증 당시 URL은 더 이상 이 서비스 주소가 아닙니다. 로컬 Downloads의 개인키는 AWS 키페어 메타데이터와 별개이며 그대로 남겼고, 제출물에는 포함하지 않았습니다.

이미 발생한 요금과 자원 잔존 여부는 구분합니다. Billing 반영은 지연될 수 있으며, 현재 금액이 0이라고 확인한 기록은 없습니다.
