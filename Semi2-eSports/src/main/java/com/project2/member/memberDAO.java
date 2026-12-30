package com.project2.member;

import java.sql.*;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import com.project2.db.Project2DB;

public class memberDAO {

    private String getOptionalColumn(ResultSet rs, String... candidates) {
        for (String col : candidates) {
            try {
                String val = rs.getString(col);
                if (val != null) {
                    return val;
                }
            } catch (SQLException ignored) {
            }
        }
        return null;
    }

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

    // 회원가입 처리 메서드 (성공 시 1 반환, USER 권한 고정)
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

    // 관리자용 회원 수정 (아이디, 이름, 선택적 새 비밀번호만 수정 / ROLE은 미변경)
    public boolean updateMemberByAdmin(int memberIdx, String userId, String userName, String newPw) {
        String trimmedId = (userId != null) ? userId.trim() : "";
        String trimmedName = (userName != null) ? userName.trim() : "";
        boolean changePw = (newPw != null && !newPw.trim().isEmpty());

        if (trimmedId.isEmpty() || trimmedName.isEmpty()) {
            return false;
        }

        String sql = changePw
                ? "UPDATE MEMBER SET USER_ID = ?, USER_NAME = ?, USER_PW = ? WHERE MEMBER_IDX = ?"
                : "UPDATE MEMBER SET USER_ID = ?, USER_NAME = ? WHERE MEMBER_IDX = ?";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, trimmedId);
            pstmt.setString(2, trimmedName);
            if (changePw) {
                pstmt.setString(3, newPw.trim());
                pstmt.setInt(4, memberIdx);
            } else {
                pstmt.setInt(3, memberIdx);
            }
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 관리자용 회원 삭제
    public boolean deleteMemberByIdx(int memberIdx) {
        String sql = "DELETE FROM MEMBER WHERE MEMBER_IDX = ?";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, memberIdx);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 마이페이지용: 로그인 아이디(member_id)로 좌석 예매 내역 조회
    @SuppressWarnings("rawtypes")
    public List getMyReservations(String member_id) throws Exception {
        if (member_id == null || member_id.trim().isEmpty()) {
            return Collections.emptyList();
        }
        Integer memberIdx = getMemberIdxByUserId(member_id.trim());
        if (memberIdx == null || memberIdx.intValue() <= 0) {
            return Collections.emptyList();
        }
        return getMyReservationsByIdx(memberIdx.intValue());
    }

    // 마이페이지용: MEMBER_IDX로 좌석 예매 내역 조회
    @SuppressWarnings({ "rawtypes", "unchecked" })
    public List getMyReservationsByIdx(int memberIdx) {
        List list = new ArrayList();
        String sql =
        	    "SELECT r.res_idx, r.match_idx, r.seat_idx, r.member_idx, r.res_at, " +
        	    "       s.seat_code, m.match_date, g.game_name, " +
        	    "       t1.team_name AS team1_name, t2.team_name AS team2_name " +
        	    "FROM reservation r " +
        	    "LEFT JOIN seat s ON r.seat_idx = s.seat_idx " +
        	    "LEFT JOIN match_schedule m ON r.match_idx = m.match_idx " +
        	    "LEFT JOIN game g ON m.game_idx = g.game_idx " +
        	    "LEFT JOIN team t1 ON m.team1_idx = t1.team_idx " +
        	    "LEFT JOIN team t2 ON m.team2_idx = t2.team_idx " +
        	    "WHERE r.member_idx = ? " +
        	    "ORDER BY r.res_idx DESC";



        try (Connection conn = Project2DB.getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, memberIdx);

            try (ResultSet rs = ps.executeQuery()) {
            	while (rs.next()) {
            	    Map row = new HashMap();
            	    String gameName = rs.getString("game_name");
            	    String team1Name = rs.getString("team1_name");
            	    String team2Name = rs.getString("team2_name");

            	    String matchTitle = "";
            	    if (gameName != null && !gameName.trim().isEmpty()) {
            	        matchTitle += gameName.trim();
            	    }
            	    if (team1Name != null && !team1Name.trim().isEmpty() && team2Name != null && !team2Name.trim().isEmpty()) {
            	        matchTitle += (matchTitle.isEmpty() ? "" : " ") + team1Name.trim() + " vs " + team2Name.trim();
            	    }

            	    row.put("RES_IDX", rs.getInt("res_idx"));
            	    row.put("MATCH_IDX", rs.getInt("match_idx"));
            	    row.put("SEAT_IDX", rs.getInt("seat_idx"));
            	    row.put("MEMBER_IDX", rs.getInt("member_idx"));
            	    row.put("RES_AT", rs.getTimestamp("res_at"));
            	    row.put("SEAT_CODE", rs.getString("seat_code"));
            	    row.put("MATCH_TITLE", matchTitle);
            	    row.put("GAME_NAME", gameName);
            	    row.put("TEAM1_NAME", team1Name);
            	    row.put("TEAM2_NAME", team2Name);
            	    row.put("MATCH_DATE", rs.getTimestamp("match_date"));
            	    row.put("STATUS", "예매완료");
            	    list.add(row);
            

            	}

                
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 마이페이지용: 로그인 아이디(member_id) -> MEMBER_IDX 변환 후 게시글 조회
    @SuppressWarnings("rawtypes")
    public List getMyPosts(String member_id) {
        if (member_id == null || member_id.trim().isEmpty()) {
            return Collections.emptyList();
        }
        try {
            Integer memberIdx = getMemberIdxByUserId(member_id.trim());
            if (memberIdx == null || memberIdx.intValue() <= 0) {
                return Collections.emptyList();
            }
            return getMyPostsByIdx(memberIdx.intValue());
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // 마이페이지용: MEMBER_IDX로 내가 작성한 게시글 조회
    @SuppressWarnings({ "rawtypes", "unchecked" })
    public List getMyPostsByIdx(int memberIdx) {
        List list = new ArrayList();
        String sql =
            "SELECT b.board_idx, b.title, b.reg_date, b.read_count " +
            "FROM board b " +
            "WHERE b.member_idx = ? " +
            "ORDER BY b.board_idx DESC";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, memberIdx);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map row = new HashMap();
                    row.put("BOARD_IDX", rs.getInt("board_idx"));
                    row.put("TITLE", rs.getString("title"));
                    row.put("REG_DATE", rs.getTimestamp("reg_date"));
                    row.put("READ_COUNT", rs.getInt("read_count"));
                    list.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 관리자용: 전체 회원 조회 (비밀번호 포함)
    @SuppressWarnings({ "rawtypes", "unchecked" })
    public List getAllMembers() {
        List list = new ArrayList();
        String sql = "SELECT * FROM MEMBER ORDER BY MEMBER_IDX DESC";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                Map row = new LinkedHashMap();
                row.put("MEMBER_IDX", rs.getInt("MEMBER_IDX"));
                row.put("USER_ID", getOptionalColumn(rs, "USER_ID", "MEMBER_ID", "ID"));
                row.put("USER_PW", getOptionalColumn(rs, "USER_PW", "PASSWORD", "PWD", "PW"));
                row.put("USER_NAME", getOptionalColumn(rs, "USER_NAME", "NAME"));
                row.put("NICKNAME", getOptionalColumn(rs, "NICKNAME"));
                row.put("ROLE", getOptionalColumn(rs, "ROLE"));
                row.put("REG_DATE", rs.getTimestamp("REG_DATE"));
                list.add(row);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}