package com.project2.member;

import java.sql.*;
import com.project2.db.Project2DB;

public class memberDAO {
    // 로그인 처리 메서드 (성공 시 MemberDTO 반환, 실패 시 null 반환)
    public memberDTO login(String inputId, String inputPw) throws Exception {
        memberDTO dto = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT MEMBER_IDX, USER_ID, USER_NAME, ROLE FROM MEMBER WHERE USER_ID = ? AND USER_PW = ?";

        try {
            conn = Project2DB.getConn();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, inputId);
            pstmt.setString(2, inputPw);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                dto = new memberDTO();
                dto.setMemberIdx(rs.getInt("MEMBER_IDX"));
                dto.setUserId(rs.getString("USER_ID"));
                dto.setUserName(rs.getString("USER_NAME"));
                dto.setRole(rs.getString("ROLE"));
            }
        } finally {
            if (rs != null) try { rs.close(); } catch (Exception e) {}
            if (pstmt != null) try { pstmt.close(); } catch (Exception e) {}
            if (conn != null) try { conn.close(); } catch (Exception e) {}
        }

        return dto;
    }

    // 회원가입 처리 메서드 (성공 시 1 반환)
    public int join(memberDTO dto) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        String sql = "INSERT INTO MEMBER (MEMBER_IDX, USER_ID, USER_PW, USER_NAME, ROLE) "
                + "VALUES (seq_member.NEXTVAL, ?, ?, ?, 'USER')";

        try {
            conn = Project2DB.getConn();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, dto.getUserId());
            pstmt.setString(2, dto.getUserPw());
            pstmt.setString(3, dto.getUserName());
            result = pstmt.executeUpdate();
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch (Exception e) {}
            if (conn != null) try { conn.close(); } catch (Exception e) {}
        }

        return result;
    }

    // 아이디 중복 확인 메서드 (중복이면 true, 사용 가능하면 false)
    public boolean isDuplicateId(String userId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean isDup = false;

        String sql = "SELECT COUNT(*) FROM MEMBER WHERE USER_ID = ?";

        try {
            conn = Project2DB.getConn();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                isDup = (rs.getInt(1) > 0);
            }
        } finally {
            if (rs != null) try { rs.close(); } catch (Exception e) {}
            if (pstmt != null) try { pstmt.close(); } catch (Exception e) {}
            if (conn != null) try { conn.close(); } catch (Exception e) {}
        }

        return isDup;
    }

    // 아이디로 MEMBER_IDX 조회 (없으면 null 반환)
    public Integer getMemberIdxByUserId(String userId) throws Exception {
        Integer memberIdx = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT MEMBER_IDX FROM MEMBER WHERE USER_ID = ?";

        try {
            conn = Project2DB.getConn();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                memberIdx = rs.getInt("MEMBER_IDX");
            }
        } finally {
            if (rs != null) try { rs.close(); } catch (Exception e) {}
            if (pstmt != null) try { pstmt.close(); } catch (Exception e) {}
            if (conn != null) try { conn.close(); } catch (Exception e) {}
        }

        return memberIdx;
    }

    // idCheck.jsp 응답용 상태 반환 (EMPTY, DUP, OK, ERROR)
    public String checkIdStatus(String userId) {
        if (userId == null || userId.trim().isEmpty()) {
            return "EMPTY";
        }
        try {
            return isDuplicateId(userId.trim()) ? "DUP" : "OK";
        } catch (Exception e) {
            e.printStackTrace();
            return "ERROR";
        }
    }

    // 회원가입 처리 메서드 (성공 시 null, 실패/검증오류 시 안내 메시지 반환)
    public String registerMember(String userId, String userPw, String userPwConfirm, String userName) {
        if (userId == null || userId.trim().isEmpty()) {
            return "아이디를 입력해주세요.";
        }
        if (userPw == null || userPw.isEmpty()) {
            return "비밀번호를 입력해주세요.";
        }
        if (!userPw.equals(userPwConfirm)) {
            return "비밀번호와 비밀번호 확인이 일치하지 않습니다.";
        }
        if (userName == null || userName.trim().isEmpty()) {
            return "이름을 입력해주세요.";
        }

        String trimmedId = userId.trim();
        String trimmedName = userName.trim();

        try {
            if (isDuplicateId(trimmedId)) {
                return "이미 사용 중인 아이디입니다.";
            }

            memberDTO dto = new memberDTO();
            dto.setUserId(trimmedId);
            dto.setUserPw(userPw);
            dto.setUserName(trimmedName);

            int result = join(dto);
            return result > 0 ? null : "회원가입 처리에 실패했습니다.";
        } catch (Exception e) {
            e.printStackTrace();
            return "회원가입 중 오류가 발생했습니다.";
        }
    }

    // 이름 수정 및(선택) 현재 비밀번호 검증 후 새 비밀번호 변경
    public boolean updateMember(memberDTO dto, String currentPw, boolean changePw) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = Project2DB.getConn();

            if (changePw) {
                String checkSql = "SELECT COUNT(*) FROM MEMBER WHERE USER_ID = ? AND USER_PW = ?";
                try (PreparedStatement checkPs = conn.prepareStatement(checkSql)) {
                    checkPs.setString(1, dto.getUserId());
                    checkPs.setString(2, currentPw);
                    try (ResultSet rs = checkPs.executeQuery()) {
                        if (!rs.next() || rs.getInt(1) == 0) {
                            return false;
                        }
                    }
                }

                String sql = "UPDATE MEMBER SET USER_NAME = ?, USER_PW = ? WHERE USER_ID = ?";
                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, dto.getUserName());
                pstmt.setString(2, dto.getUserPw());
                pstmt.setString(3, dto.getUserId());
            } else {
                String sql = "UPDATE MEMBER SET USER_NAME = ? WHERE USER_ID = ?";
                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, dto.getUserName());
                pstmt.setString(2, dto.getUserId());
            }

            return pstmt.executeUpdate() > 0;
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch (Exception e) {}
            if (conn != null) try { conn.close(); } catch (Exception e) {}
        }
    }
}