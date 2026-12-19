package com.project2.member;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class memberDAO {
    private final String URL = "jdbc:oracle:thin:@192.168.0.20:1521:xe";
    private final String DB_USER = "project01"; // 안 되면 "project01"
    private final String DB_PASS = "project01"; // 안 되면 "project01"

    // DB 연결 메서드
    private Connection getConnection() throws Exception {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        return DriverManager.getConnection(URL, DB_USER, DB_PASS);
    }

    // 로그인 처리 메서드 (성공 시 MemberDTO 반환, 실패 시 null 반환)
    public memberDTO login(String inputId, String inputPw) throws Exception {
        memberDTO dto = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT USER_ID, USER_NAME, ROLE FROM MEMBER WHERE USER_ID = ? AND USER_PW = ?";

        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, inputId);
            pstmt.setString(2, inputPw);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                dto = new memberDTO();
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
            conn = getConnection();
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
    } // 아이디 중복 확인 메서드 (중복이면 true, 사용 가능하면 false)
    public boolean isDuplicateId(String userId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean isDup = false;

        String sql = "SELECT COUNT(*) FROM MEMBER WHERE USER_ID = ?";

        try {
            conn = getConnection();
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
            conn = getConnection();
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
}
