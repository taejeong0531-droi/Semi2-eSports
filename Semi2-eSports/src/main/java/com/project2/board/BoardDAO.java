package com.project2.board;

import java.sql.*;
import java.util.*;

import com.project2.db.Project2DB;

public class BoardDAO {

	// 게시글 총 개수 (카테고리 + 검색)
	public int getBoardCount(String category, String searchType, String keyword) {
		int count = 0;
		StringBuilder sql = new StringBuilder(
				"select count(*) from board b where 1=1 ");

		if (category != null && !category.trim().isEmpty() && !"all".equalsIgnoreCase(category)) {
			sql.append("and lower(b.category) = lower(?) ");
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			if ("content".equals(searchType)) {
				sql.append("and dbms_lob.instr(b.content, ?) > 0 ");
			} else if ("writer".equals(searchType)) {
				sql.append("and ('익명' || b.member_idx) like ? ");
			} else {
				sql.append("and b.title like ? ");
			}
		}

		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

			int idx = 1;
			if (category != null && !category.trim().isEmpty() && !"all".equalsIgnoreCase(category)) {
				pstmt.setString(idx++, category.trim());
			}
			if (keyword != null && !keyword.trim().isEmpty()) {
				String kw = keyword.trim();
				pstmt.setString(idx++, "content".equals(searchType) ? kw : "%" + kw + "%");
			}

			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					count = rs.getInt(1);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return count;
	}

	// 게시글 목록 조회 (공지 우선 + 최신순 + 페이징)
	public List<BoardDTO> getBoardList(String category, String searchType, String keyword, int startRow, int endRow) {
		List<BoardDTO> list = new ArrayList<>();
		StringBuilder whereSql = new StringBuilder("where 1=1 ");

		if (category != null && !category.trim().isEmpty() && !"all".equalsIgnoreCase(category)) {
			whereSql.append("and lower(b.category) = lower(?) ");
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			if ("content".equals(searchType)) {
				whereSql.append("and dbms_lob.instr(b.content, ?) > 0 ");
			} else if ("writer".equals(searchType)) {
				whereSql.append("and ('익명' || b.member_idx) like ? ");
			} else {
				whereSql.append("and b.title like ? ");
			}
		}

		String sql =
				"select * from ( " +
				"  select rownum as rnum, a.* from ( " +
				"    select b.board_idx, b.member_idx, b.match_idx, b.category, b.title, " +
				"           b.hit_cnt, b.reg_date, mt.match_title, " +
				"           ('익명' || b.member_idx) as anon_name, " +
				"           (select count(*) from board_comment c where c.board_idx = b.board_idx) as comment_cnt, " +
				"           (select count(*) from board_like l where l.board_idx = b.board_idx) as like_cnt " +
				"    from board b " +
				"    left join match mt on b.match_idx = mt.match_idx " +
				whereSql.toString() +
				"    order by case when upper(b.category) = 'NOTICE' then 0 else 1 end, b.board_idx desc " +
				"  ) a where rownum <= ? " +
				") where rnum >= ?";

		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {

			int idx = 1;
			if (category != null && !category.trim().isEmpty() && !"all".equalsIgnoreCase(category)) {
				pstmt.setString(idx++, category.trim());
			}
			if (keyword != null && !keyword.trim().isEmpty()) {
				String kw = keyword.trim();
				pstmt.setString(idx++, "content".equals(searchType) ? kw : "%" + kw + "%");
			}
			pstmt.setInt(idx++, endRow);
			pstmt.setInt(idx++, startRow);

			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					BoardDTO dto = new BoardDTO();
					dto.setBoardIdx(rs.getInt("board_idx"));
					dto.setMemberIdx(rs.getInt("member_idx"));

					int mIdx = rs.getInt("match_idx");
					dto.setMatchIdx(rs.wasNull() ? null : mIdx);

					dto.setCategory(rs.getString("category"));
					dto.setTitle(rs.getString("title"));
					dto.setHitCnt(rs.getInt("hit_cnt"));
					dto.setRegDate(rs.getTimestamp("reg_date"));
					dto.setWriterName(rs.getString("anon_name"));
					dto.setMatchTitle(rs.getString("match_title"));
					dto.setCommentCount(rs.getInt("comment_cnt"));
					dto.setLikeCount(rs.getInt("like_cnt"));
					list.add(dto);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return list;
	}

	// 조회수 증가
	public int updateHitCount(int boardIdx) {
		String sql = "update board set hit_cnt = hit_cnt + 1 where board_idx = ?";
		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setInt(1, boardIdx);
			return pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return 0;
	}

	// 게시글 상세 조회
	public BoardDTO getBoard(int boardIdx, int loginMemberIdx) {
		BoardDTO dto = null;
		String sql =
				"select b.board_idx, b.member_idx, b.match_idx, b.category, b.title, b.content, " +
				"       b.hit_cnt, b.reg_date, mt.match_title, " +
				"       ('익명' || b.member_idx) as anon_name, " +
				"       (select count(*) from board_comment c where c.board_idx = b.board_idx) as comment_cnt, " +
				"       (select count(*) from board_like l where l.board_idx = b.board_idx) as like_cnt, " +
				"       (select count(*) from board_like l2 where l2.board_idx = b.board_idx and l2.member_idx = ?) as liked_yn " +
				"from board b " +
				"left join match mt on b.match_idx = mt.match_idx " +
				"where b.board_idx = ?";

		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setInt(1, loginMemberIdx);
			pstmt.setInt(2, boardIdx);

			try (ResultSet rs = pstmt.executeQuery()) {
				if (rs.next()) {
					dto = new BoardDTO();
					dto.setBoardIdx(rs.getInt("board_idx"));
					dto.setMemberIdx(rs.getInt("member_idx"));

					int mIdx = rs.getInt("match_idx");
					dto.setMatchIdx(rs.wasNull() ? null : mIdx);

					dto.setCategory(rs.getString("category"));
					dto.setTitle(rs.getString("title"));
					dto.setContent(rs.getString("content"));
					dto.setHitCnt(rs.getInt("hit_cnt"));
					dto.setRegDate(rs.getTimestamp("reg_date"));
					dto.setWriterName(rs.getString("anon_name"));
					dto.setMatchTitle(rs.getString("match_title"));
					dto.setCommentCount(rs.getInt("comment_cnt"));
					dto.setLikeCount(rs.getInt("like_cnt"));
					dto.setLikedByMe(rs.getInt("liked_yn") > 0);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return dto;
	}

	// 게시글 등록
	public int insertBoard(BoardDTO dto) {
		String sql =
				"insert into board (board_idx, member_idx, match_idx, category, title, content, hit_cnt, reg_date) " +
				"values (seq_board.nextval, ?, ?, ?, ?, ?, 0, sysdate)";

		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setInt(1, dto.getMemberIdx());
			if (dto.getMatchIdx() != null && dto.getMatchIdx() > 0) {
				pstmt.setInt(2, dto.getMatchIdx());
			} else {
				pstmt.setNull(2, Types.NUMERIC);
			}
			pstmt.setString(3, dto.getCategory());
			pstmt.setString(4, dto.getTitle());
			pstmt.setString(5, dto.getContent());
			return pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return 0;
	}

	// 게시글 수정
	public int updateBoard(BoardDTO dto) {
		String sql =
				"update board set match_idx = ?, category = ?, title = ?, content = ? " +
				"where board_idx = ?";

		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {
			if (dto.getMatchIdx() != null && dto.getMatchIdx() > 0) {
				pstmt.setInt(1, dto.getMatchIdx());
			} else {
				pstmt.setNull(1, Types.NUMERIC);
			}
			pstmt.setString(2, dto.getCategory());
			pstmt.setString(3, dto.getTitle());
			pstmt.setString(4, dto.getContent());
			pstmt.setInt(5, dto.getBoardIdx());
			return pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return 0;
	}

	// 게시글 삭제
	public int deleteBoard(int boardIdx) {
		String sql = "delete from board where board_idx = ?";
		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {
			pstmt.setInt(1, boardIdx);
			return pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return 0;
	}

	// 좋아요 토글 (이미 눌렀으면 취소, 안 눌렀으면 등록)
	public boolean toggleLike(int boardIdx, int memberIdx) {
		String checkSql = "select like_idx from board_like where board_idx = ? and member_idx = ?";
		String insertSql = "insert into board_like (like_idx, board_idx, member_idx, reg_date) values (seq_board_like.nextval, ?, ?, sysdate)";
		String deleteSql = "delete from board_like where board_idx = ? and member_idx = ?";

		try (Connection conn = Project2DB.getConn();
			 PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
			checkStmt.setInt(1, boardIdx);
			checkStmt.setInt(2, memberIdx);

			try (ResultSet rs = checkStmt.executeQuery()) {
				if (rs.next()) {
					try (PreparedStatement delStmt = conn.prepareStatement(deleteSql)) {
						delStmt.setInt(1, boardIdx);
						delStmt.setInt(2, memberIdx);
						return delStmt.executeUpdate() > 0;
					}
				} else {
					try (PreparedStatement insStmt = conn.prepareStatement(insertSql)) {
						insStmt.setInt(1, boardIdx);
						insStmt.setInt(2, memberIdx);
						return insStmt.executeUpdate() > 0;
					}
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return false;
	}
}