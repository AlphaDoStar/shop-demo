# 쇼핑몰 DB

데이터베이스 기말 프로젝트입니다.

## 요구 환경

- PostgreSQL 16 (사용자 `postgres`, 비밀번호 `postgres`, `localhost`)
- Elixir 1.19 이상, Erlang/OTP 25 이상

## 실행

```sh
mix setup                                   # 의존성 설치, shop_dev DB 생성
psql -d shop_dev -f priv/sql/init.sql       # 스키마와 예시 데이터
mix phx.server                              # http://localhost:4000
```
