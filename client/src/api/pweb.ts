import type { PwebTraffic } from "../data/pweb";
import apiClient from "./client";

export const getPwebTraffic = async () => {
    const response = await apiClient.get<PwebTraffic>("/overview/pweb-traffic");
    return response.data;
};
