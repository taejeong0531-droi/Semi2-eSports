package com.project2.seat;

public class seatDTO {

	private long seat_idx;
	private String seat_code;
	private String is_useable;
	
	public seatDTO(long seat_idx, String seat_code, String is_useable) {
		super();
		this.seat_idx = seat_idx;
		this.seat_code = seat_code;
		this.is_useable = is_useable;
	}

	public long getSeat_idx() {
		return seat_idx;
	}

	public void setSeat_idx(long seat_idx) {
		this.seat_idx = seat_idx;
	}

	public String getSeat_code() {
		return seat_code;
	}

	public void setSeat_code(String seat_code) {
		this.seat_code = seat_code;
	}

	public String getIs_useable() {
		return is_useable;
	}

	public void setIs_useable(String is_useable) {
		this.is_useable = is_useable;
	}
	
	
	
}
